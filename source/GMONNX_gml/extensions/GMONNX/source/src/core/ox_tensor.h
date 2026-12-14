// GMONNX: tensors. The game holds a number; the memory behind it is shared with the runs that use it, so a run keeps what
// a tensor held when it was started, even when the game writes to the tensor or frees it right after
#pragma once

#include "ox_base.h"

#include <memory>

namespace gox
{
    // Memory that starts at a multiple of 64 bytes and isn't cleared first. Never throws: data() is null when there is none
    class Block
    {
    public:
        Block() = default;
        explicit Block(std::size_t size);
        ~Block();
        Block(const Block&) = delete;
        Block& operator=(const Block&) = delete;
        Block& operator=(Block&& b) noexcept;
        std::uint8_t* data() { return data_; }
        const std::uint8_t* data() const { return data_; }
        std::size_t size() const { return size_; }

    private:
        void* raw_ = nullptr;
        std::uint8_t* data_ = nullptr;
        std::size_t size_ = 0;
    };

    struct Tensor
    {
        std::int32_t type = F32;
        Shape shape;
        std::int64_t count = 0;
        Block bytes;

        template <class T> T* as() { return reinterpret_cast<T*>(bytes.data()); }
        template <class T> const T* as() const { return reinterpret_cast<const T*>(bytes.data()); }
        std::uint8_t* at(std::int64_t i) { return bytes.data() + static_cast<std::size_t>(i) * type_size(type); }
        const std::uint8_t* at(std::int64_t i) const { return bytes.data() + static_cast<std::size_t>(i) * type_size(type); }
    };
    using TensorPtr = std::shared_ptr<Tensor>;

    struct Outcome // of a function that makes a tensor
    {
        std::int32_t status = Ok;
        std::string why;
        TensorPtr operator()(std::int32_t s, std::string w)
        {
            status = s;
            why = std::move(w);
            return nullptr;
        }
    };

    // null: not a type or a shape, or no memory. The numbers are not cleared
    TensorPtr make_tensor(std::int32_t type, const Shape& shape, Outcome& o);
    void clear(Tensor& t);
    TensorPtr copy_tensor(const Tensor& t);                     // null: no memory
    TensorPtr to_type(const Tensor& t, std::int32_t type, Outcome& o);

    // Numbers of one type to another: whole numbers are rounded and held inside their range. The memory may start anywhere
    void convert(const void* from, std::int32_t from_type, void* to, std::int32_t to_type, std::int64_t count);
    double get_number(const Tensor& t, std::int64_t i);
    void set_number(Tensor& t, std::int64_t i, double v);

    // ---- the game's tensors. Safe from every thread ------------------------------------------------------------------------
    namespace tensors
    {
        std::int32_t add(TensorPtr t);
        TensorPtr get(std::int32_t id);             // null: there is none
        TensorPtr change(std::int32_t id);          // to write to: a copy of its own when a run holds it
        bool replace(std::int32_t id, TensorPtr t); // false: it was freed
        bool remove(std::int32_t id);
        void clear();
        std::int32_t count();
        double byte_size();
    }
    std::int32_t give(TensorPtr t, const Outcome& o); // a new tensor for the game: its number, or the status
}
