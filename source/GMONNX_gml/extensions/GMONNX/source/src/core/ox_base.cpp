#include "ox_base.h"

#include <cstring>

namespace gox
{
    std::size_t type_size(std::int32_t t)
    {
        switch (t)
        {
        case U8: case I8: case Bool: return 1;
        case U16: case I16: case F16: return 2;
        case F32: case I32: case U32: return 4;
        case I64: case U64: case F64: return 8;
        default: return 0;
        }
    }

    const char* type_name(std::int32_t t)
    {
        static const char* const names[] = {"Unknown", "Float32", "Uint8", "Int8", "Uint16", "Int16", "Int32", "Int64", "text", "Bool", "Float16", "Float64", "Uint32", "Uint64"};
        return t >= 0 && t <= 13 ? names[t] : "Unknown";
    }

    float half_to_float(std::uint16_t h)
    {
        const std::uint32_t sign = static_cast<std::uint32_t>(h & 0x8000) << 16;
        std::uint32_t e = (h >> 10) & 31, m = h & 1023, v;
        if (e == 31) v = sign | 0x7F800000u | (m << 13);
        else if (e) v = sign | ((e + 112) << 23) | (m << 13);
        else if (!m) v = sign;
        else
        {
            e = 113;
            while (!(m & 1024))
            {
                m <<= 1;
                --e;
            }
            v = sign | (e << 23) | ((m & 1023) << 13);
        }
        float f;
        std::memcpy(&f, &v, 4);
        return f;
    }

    std::uint16_t float_to_half(float f)
    {
        std::uint32_t v;
        std::memcpy(&v, &f, 4);
        const std::uint32_t sign = (v >> 16) & 0x8000, a = v & 0x7FFFFFFF;
        if (a > 0x7F800000) return static_cast<std::uint16_t>(sign | 0x7E00);  // not a number
        if (a >= 0x477FF000) return static_cast<std::uint16_t>(sign | 0x7C00); // too large (also after rounding)
        if (a < 0x33000001) return static_cast<std::uint16_t>(sign);           // too small
        const std::uint32_t e = a >> 23;
        std::uint32_t m = a & 0x7FFFFF, shift = 13, base = 0;
        if (e < 113) // a half without a full exponent
        {
            m |= 0x800000;
            shift = 126 - e;
        }
        else base = (e - 112) << 10;
        std::uint32_t r = base + (m >> shift);
        const std::uint32_t rest = m & ((1u << shift) - 1), middle = 1u << (shift - 1);
        if (rest > middle || (rest == middle && (r & 1))) ++r; // to the nearest, a tie to the even one
        return static_cast<std::uint16_t>(sign | r);
    }

    std::string shape_text(const Shape& s)
    {
        std::string t = "[";
        for (std::size_t i = 0; i < s.size(); ++i)
        {
            if (i) t += ", ";
            t += s[i] < 0 ? std::string("?") : std::to_string(s[i]);
        }
        return t + "]";
    }

    std::int64_t shape_count(const Shape& s)
    {
        std::int64_t n = 1;
        bool none = false;
        for (std::int64_t d : s)
        {
            if (d < 0 || d > kMaxBytes) return -1;
            if (d == 0) none = true;
            else n *= d;
            if (n > kMaxBytes) return -1;
        }
        return none ? 0 : n;
    }

    namespace
    {
        std::string& error()
        {
            static std::string* e = new std::string;
            return *e;
        }
    }
    std::int32_t fail(std::int32_t status, std::string why)
    {
        error() = std::move(why);
        return status;
    }
    const std::string& last_error() { return error(); }
}
