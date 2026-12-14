// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMONNXInternal_native.h"
#include "GMONNXInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMONNX_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMONNX_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__onnx_get_version()
{
    static std::string __result;
    __result = onnx_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__onnx_get_runtime_version()
{
    static std::string __result;
    __result = onnx_get_runtime_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__onnx_get_availability()
{
    auto&& __result = onnx_get_availability();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_has_accelerator(double accelerator)
{
    auto&& __result = onnx_has_accelerator(static_cast<std::int32_t>(accelerator));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__onnx_get_accelerator_name(double accelerator)
{
    static std::string __result;
    __result = onnx_get_accelerator_name(static_cast<std::int32_t>(accelerator));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__onnx_shutdown()
{
    auto&& __result = onnx_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__onnx_last_error()
{
    static std::string __result;
    __result = onnx_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__onnx_get_stats(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_get_stats();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxStats
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_session_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct OnnxSessionOptions>
    std::optional<gm_structs::OnnxSessionOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxSessionOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = onnx_session_load(path, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_session_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Buffer
    gm::wire::GMBuffer model = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxSessionOptions>
    std::optional<gm_structs::OnnxSessionOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxSessionOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = onnx_session_load_buffer(model, offset, size, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_session_free(double session)
{
    auto&& __result = onnx_session_free(static_cast<std::int32_t>(session));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_session_is_ready(double session)
{
    auto&& __result = onnx_session_is_ready(static_cast<std::int32_t>(session));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_session_get_info(double session, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_session_get_info(static_cast<std::int32_t>(session));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxSessionInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_session_get_input(double session, double index, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_session_get_input(static_cast<std::int32_t>(session), static_cast<std::int32_t>(index));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxValueInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_session_get_output(double session, double index, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_session_get_output(static_cast<std::int32_t>(session), static_cast<std::int32_t>(index));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxValueInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__onnx_session_get_metadata(double session, char* key)
{
    static std::string __result;
    __result = onnx_session_get_metadata(static_cast<std::int32_t>(session), key);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__onnx_session_get_stats(double session, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_session_get_stats(static_cast<std::int32_t>(session));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxSessionStats
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_run(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: session, type: Int32
    std::int32_t session = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: inputs, type: Int32[]
    std::vector<std::int32_t> inputs = gm::wire::codec::readVector<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxRunOptions>
    std::optional<gm_structs::OnnxRunOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxRunOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = onnx_run(session, inputs, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_run_cancel(double run)
{
    auto&& __result = onnx_run_cancel(static_cast<std::int32_t>(run));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_session_cancel(double session)
{
    auto&& __result = onnx_session_cancel(static_cast<std::int32_t>(session));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_run_is_active(double run)
{
    auto&& __result = onnx_run_is_active(static_cast<std::int32_t>(run));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor_type, type: Int32
    std::int32_t tensor_type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: shape, type: Float64[]
    std::vector<double> shape = gm::wire::codec::readVector<double>(__br);

    auto&& __result = onnx_tensor_create(tensor_type, shape);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_free(double tensor)
{
    auto&& __result = onnx_tensor_free(static_cast<std::int32_t>(tensor));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_free_all()
{
    auto&& __result = onnx_tensor_free_all();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_is_valid(double tensor)
{
    auto&& __result = onnx_tensor_is_valid(static_cast<std::int32_t>(tensor));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_get_info(double tensor, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_tensor_get_info(static_cast<std::int32_t>(tensor));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxTensorInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor, type: Int32
    std::int32_t tensor = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: first, type: Float64
    double first = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: source, type: Buffer
    gm::wire::GMBuffer source = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: source_type, type: Int32
    std::int32_t source_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = onnx_tensor_write(tensor, first, count, source, offset, source_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor, type: Int32
    std::int32_t tensor = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: first, type: Float64
    double first = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: target, type: Buffer
    gm::wire::GMBuffer target = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: target_type, type: Int32
    std::int32_t target_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = onnx_tensor_read(tensor, first, count, target, offset, target_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_get(double tensor, double index)
{
    auto&& __result = onnx_tensor_get(static_cast<std::int32_t>(tensor), static_cast<double>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_set(double tensor, double index, double value)
{
    auto&& __result = onnx_tensor_set(static_cast<std::int32_t>(tensor), static_cast<double>(index), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_fill(double tensor, double value)
{
    auto&& __result = onnx_tensor_fill(static_cast<std::int32_t>(tensor), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_reshape(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor, type: Int32
    std::int32_t tensor = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: shape, type: Float64[]
    std::vector<double> shape = gm::wire::codec::readVector<double>(__br);

    auto&& __result = onnx_tensor_reshape(tensor, shape);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_slice(double tensor, double axis, double start, double length)
{
    auto&& __result = onnx_tensor_slice(static_cast<std::int32_t>(tensor), static_cast<std::int32_t>(axis), static_cast<double>(start), static_cast<double>(length));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_transpose(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor, type: Int32
    std::int32_t tensor = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: axes, type: Int32[]
    std::vector<std::int32_t> axes = gm::wire::codec::readVector<std::int32_t>(__br);

    auto&& __result = onnx_tensor_transpose(tensor, axes);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_convert(double tensor, double tensor_type)
{
    auto&& __result = onnx_tensor_convert(static_cast<std::int32_t>(tensor), static_cast<std::int32_t>(tensor_type));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_softmax(double tensor, double axis)
{
    auto&& __result = onnx_tensor_softmax(static_cast<std::int32_t>(tensor), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_sigmoid(double tensor)
{
    auto&& __result = onnx_tensor_sigmoid(static_cast<std::int32_t>(tensor));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_scale(double tensor, double multiply, double add)
{
    auto&& __result = onnx_tensor_scale(static_cast<std::int32_t>(tensor), static_cast<double>(multiply), static_cast<double>(add));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_argmax(double tensor, double axis)
{
    auto&& __result = onnx_tensor_argmax(static_cast<std::int32_t>(tensor), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_get_range(double tensor, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_tensor_get_range(static_cast<std::int32_t>(tensor));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxRange
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_top_k(double tensor, double count, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = onnx_tensor_top_k(static_cast<std::int32_t>(tensor), static_cast<std::int32_t>(count));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxTopK
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_nms(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: boxes, type: Int32
    std::int32_t boxes = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: scores, type: Int32
    std::int32_t scores = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxBoxOptions>
    std::optional<gm_structs::OnnxBoxOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxBoxOptions>(__br);

    auto&& __result = onnx_nms(boxes, scores, options);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxBoxes
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_from_image(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: pixels, type: Buffer
    gm::wire::GMBuffer pixels = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxImageOptions>
    std::optional<gm_structs::OnnxImageOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxImageOptions>(__br);

    auto&& __result = onnx_tensor_from_image(pixels, offset, width, height, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_to_image(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor, type: Int32
    std::int32_t tensor = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: pixels, type: Buffer
    gm::wire::GMBuffer pixels = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxPictureOptions>
    std::optional<gm_structs::OnnxPictureOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxPictureOptions>(__br);

    auto&& __result = onnx_tensor_to_image(tensor, pixels, offset, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_image_get_fit(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: model_width, type: Float64
    double model_width = gm::wire::codec::readValue<double>(__br);

    // field: model_height, type: Float64
    double model_height = gm::wire::codec::readValue<double>(__br);

    // field: fit, type: Int32
    std::int32_t fit = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = onnx_image_get_fit(width, height, model_width, model_height, fit);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OnnxImageFit
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_from_audio(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: samples, type: Buffer
    gm::wire::GMBuffer samples = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxAudioOptions>
    std::optional<gm_structs::OnnxAudioOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxAudioOptions>(__br);

    auto&& __result = onnx_tensor_from_audio(samples, offset, size, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_from_wav(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: file, type: Buffer
    gm::wire::GMBuffer file = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxAudioOptions>
    std::optional<gm_structs::OnnxAudioOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxAudioOptions>(__br);

    auto&& __result = onnx_tensor_from_wav(file, offset, size, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_to_audio(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor, type: Int32
    std::int32_t tensor = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: samples, type: Buffer
    gm::wire::GMBuffer samples = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = onnx_tensor_to_audio(tensor, samples, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__onnx_tensor_mel(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tensor, type: Int32
    std::int32_t tensor = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct OnnxMelOptions>
    std::optional<gm_structs::OnnxMelOptions> options = gm::wire::codec::readOptional<gm_structs::OnnxMelOptions>(__br);

    auto&& __result = onnx_tensor_mel(tensor, options);
    return static_cast<double>(__result);
}

