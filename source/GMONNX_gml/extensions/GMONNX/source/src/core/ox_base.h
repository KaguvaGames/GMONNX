// GMONNX: numbers and words that every part uses. No platform code in src/core
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace gox
{
    // OnnxStatus in spec.gmidl
    enum Status : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        FileNotFound = -3,
        LoadFailed = -4,
        RuntimeMissing = -5,
        NotReady = -6,
        RunFailed = -7,
        ShapeMismatch = -8,
        TypeMismatch = -9,
        BufferTooSmall = -10,
        OutOfRange = -11,
        NotSupported = -12,
        Cancelled = -13,
        OutOfMemory = -14
    };

    // OnnxType: the numbers of the ONNX format (TensorProto.DataType), which are also ONNX Runtime's
    enum Type : std::int32_t
    {
        Unknown = 0,
        F32 = 1,
        U8 = 2,
        I8 = 3,
        U16 = 4,
        I16 = 5,
        I32 = 6,
        I64 = 7,
        Text = 8,
        Bool = 9,
        F16 = 10,
        F64 = 11,
        U32 = 12,
        U64 = 13
    };
    std::size_t type_size(std::int32_t type); // 0: not a type that a tensor can have
    const char* type_name(std::int32_t type);

    float half_to_float(std::uint16_t h);
    std::uint16_t float_to_half(float f);

    using Shape = std::vector<std::int64_t>;
    std::string shape_text(const Shape& s); // "[1, 3, ?, 224]"
    // -1: a negative size, or more than a tensor may hold
    std::int64_t shape_count(const Shape& s);
    constexpr std::int64_t kMaxBytes = 0x7FFFFFFF;

    // The last error, for the game's thread
    std::int32_t fail(std::int32_t status, std::string why);
    const std::string& last_error();
}
