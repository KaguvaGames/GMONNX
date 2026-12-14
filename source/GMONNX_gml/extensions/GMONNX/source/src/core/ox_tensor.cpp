#include "ox_tensor.h"

#include <utility>
#include <atomic>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <mutex>
#include <type_traits>
#include <unordered_map>

namespace gox
{
    Block::Block(std::size_t size) : raw_(std::malloc(size + 64)), size_(raw_ ? size : 0)
    {
        if (raw_) data_ = reinterpret_cast<std::uint8_t*>((reinterpret_cast<std::uintptr_t>(raw_) + 63) & ~static_cast<std::uintptr_t>(63));
    }
    Block::~Block() { std::free(raw_); }
    Block& Block::operator=(Block&& b) noexcept
    {
        std::swap(raw_, b.raw_);
        std::swap(data_, b.data_);
        std::swap(size_, b.size_);
        return *this;
    }

    TensorPtr make_tensor(std::int32_t type, const Shape& shape, Outcome& o)
    {
        const std::size_t size = type_size(type);
        const std::int64_t n = shape_count(shape);
        if (!size) return o(InvalidArgument, "tensor_type must be an OnnxType that a tensor can have");
        if (n < 0 || n * static_cast<std::int64_t>(size) > kMaxBytes || shape.size() > 16) return o(InvalidArgument, "a tensor can't have the shape " + shape_text(shape));
        auto t = std::make_shared<Tensor>();
        t->type = type;
        t->shape = shape;
        t->count = n;
        t->bytes = Block(static_cast<std::size_t>(n) * size);
        if (!t->bytes.data()) return o(OutOfMemory, "no memory for a tensor of " + std::to_string(n * static_cast<std::int64_t>(size)) + " bytes");
        return t;
    }

    void clear(Tensor& t)
    {
        if (t.bytes.size()) std::memset(t.bytes.data(), 0, t.bytes.size());
    }

    TensorPtr copy_tensor(const Tensor& t)
    {
        Outcome o;
        TensorPtr c = make_tensor(t.type, t.shape, o);
        if (c && t.bytes.size()) std::memcpy(c->bytes.data(), t.bytes.data(), t.bytes.size());
        return c;
    }

    TensorPtr to_type(const Tensor& t, std::int32_t type, Outcome& o)
    {
        TensorPtr c = make_tensor(type, t.shape, o);
        if (c) convert(t.bytes.data(), t.type, c->bytes.data(), type, t.count);
        return c;
    }

    // ---- types ---------------------------------------------------------------------------------------------------------------
    namespace
    {
        struct Half
        {
            std::uint16_t v;
        };
        struct Yes
        {
            std::uint8_t v;
        };

        template <class T> double read(const std::uint8_t* p)
        {
            T v;
            std::memcpy(&v, p, sizeof(T));
            if constexpr (std::is_same_v<T, Half>) return half_to_float(v.v);
            else if constexpr (std::is_same_v<T, Yes>) return v.v ? 1 : 0;
            else return static_cast<double>(v);
        }
        template <class T> T cast(double v)
        {
            if constexpr (std::is_same_v<T, Half>) return Half{float_to_half(static_cast<float>(v))};
            else if constexpr (std::is_same_v<T, Yes>) return Yes{static_cast<std::uint8_t>(v != 0)};
            else if constexpr (std::is_floating_point_v<T>) return static_cast<T>(v);
            else
            {
                if (std::isnan(v)) return 0;
                v = std::nearbyint(v);
                // the largest 64-bit number is not a double: what it rounds up to is already too much
                if (v <= static_cast<double>(std::numeric_limits<T>::min())) return std::numeric_limits<T>::min();
                if (v >= static_cast<double>(std::numeric_limits<T>::max())) return std::numeric_limits<T>::max();
                return static_cast<T>(v);
            }
        }
        template <class A, class B> void convert_all(const std::uint8_t* a, std::uint8_t* b, std::int64_t n)
        {
            for (std::int64_t i = 0; i < n; ++i)
            {
                B v;
                if constexpr (std::is_integral_v<A> && std::is_integral_v<B> && sizeof(A) == 8 && sizeof(B) == 8)
                {
                    A x; // not through a double, which holds 53 bits
                    std::memcpy(&x, a + i * 8, 8);
                    if constexpr (std::is_signed_v<A> && !std::is_signed_v<B>) v = x < 0 ? B(0) : static_cast<B>(x);
                    else if constexpr (!std::is_signed_v<A> && std::is_signed_v<B>) v = x > static_cast<A>(std::numeric_limits<B>::max()) ? std::numeric_limits<B>::max() : static_cast<B>(x);
                    else v = static_cast<B>(x);
                }
                else v = cast<B>(read<A>(a + i * static_cast<std::int64_t>(sizeof(A))));
                std::memcpy(b + i * static_cast<std::int64_t>(sizeof(B)), &v, sizeof(B));
            }
        }
        template <class F> void with_type(std::int32_t t, F&& f) // calls f with a value of the C++ type
        {
            switch (t)
            {
            case F32: f(float{}); break;
            case U8: f(std::uint8_t{}); break;
            case I8: f(std::int8_t{}); break;
            case U16: f(std::uint16_t{}); break;
            case I16: f(std::int16_t{}); break;
            case I32: f(std::int32_t{}); break;
            case I64: f(std::int64_t{}); break;
            case Bool: f(Yes{}); break;
            case F16: f(Half{}); break;
            case F64: f(double{}); break;
            case U32: f(std::uint32_t{}); break;
            case U64: f(std::uint64_t{}); break;
            default: break;
            }
        }
    }

    void convert(const void* from, std::int32_t from_type, void* to, std::int32_t to_type, std::int64_t n)
    {
        if (n <= 0) return;
        const std::uint8_t* a = static_cast<const std::uint8_t*>(from);
        std::uint8_t* b = static_cast<std::uint8_t*>(to);
        if (from_type == to_type && from_type != Bool)
        {
            std::memcpy(b, a, static_cast<std::size_t>(n) * type_size(from_type));
            return;
        }
        with_type(from_type, [&](auto x) { with_type(to_type, [&](auto y) { convert_all<decltype(x), decltype(y)>(a, b, n); }); });
    }

    double get_number(const Tensor& t, std::int64_t i)
    {
        double v = 0;
        convert(t.at(i), t.type, &v, F64, 1);
        return v;
    }
    void set_number(Tensor& t, std::int64_t i, double v) { convert(&v, F64, t.at(i), t.type, 1); }

    // ---- the game's tensors --------------------------------------------------------------------------------------------------
    namespace tensors
    {
        namespace
        {
            struct Store
            {
                std::mutex lock;
                std::unordered_map<std::int32_t, TensorPtr> all;
                std::int32_t next = 1;
            };
            Store& store() // never destroyed: a thread may still work while the game ends
            {
                static Store* s = new Store;
                return *s;
            }
            using Hold = std::lock_guard<std::mutex>;
        }

        std::int32_t add(TensorPtr t)
        {
            Store& s = store();
            const Hold hold(s.lock);
            const std::int32_t id = s.next++;
            s.all.emplace(id, std::move(t));
            return id;
        }
        TensorPtr get(std::int32_t id)
        {
            Store& s = store();
            const Hold hold(s.lock);
            const auto i = s.all.find(id);
            return i == s.all.end() ? nullptr : i->second;
        }
        TensorPtr change(std::int32_t id)
        {
            Store& s = store();
            const Hold hold(s.lock);
            const auto i = s.all.find(id);
            if (i == s.all.end()) return nullptr;
            if (i->second.use_count() > 1)
            {
                TensorPtr c = copy_tensor(*i->second);
                if (!c) return nullptr;
                i->second = std::move(c);
            }
            else std::atomic_thread_fence(std::memory_order_acquire); // a run may just have let go of it
            return i->second;
        }
        bool replace(std::int32_t id, TensorPtr t)
        {
            Store& s = store();
            const Hold hold(s.lock);
            const auto i = s.all.find(id);
            if (i == s.all.end()) return false;
            i->second.swap(t);
            return true;
        }
        bool remove(std::int32_t id)
        {
            Store& s = store();
            const Hold hold(s.lock);
            return s.all.erase(id) != 0;
        }
        void clear()
        {
            Store& s = store();
            const Hold hold(s.lock);
            s.all.clear();
        }
        std::int32_t count()
        {
            Store& s = store();
            const Hold hold(s.lock);
            return static_cast<std::int32_t>(s.all.size());
        }
        double byte_size()
        {
            Store& s = store();
            const Hold hold(s.lock);
            double n = 0;
            for (const auto& i : s.all) n += static_cast<double>(i.second->bytes.size());
            return n;
        }
    }

    std::int32_t give(TensorPtr t, const Outcome& o) { return t ? tensors::add(std::move(t)) : fail(o.status, o.why); }
}
