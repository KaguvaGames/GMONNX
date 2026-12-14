// GMONNX: the GML functions of spec.gmidl on top of src/core. The same file on every platform, HTML5 included.
#include "GMONNX_native.h"

#include "core/ox_audio.h"
#include "core/ox_engine.h"
#include "core/ox_image.h"
#include "core/ox_math.h"

#include <algorithm>
#include <cmath>
#include <cstring>

using gm::wire::GMBuffer;
using gm::wire::GMFunction;
using namespace gox;

namespace
{
    constexpr const char* kVersion = "1.0.0";
    constexpr std::size_t kMostMetadataKeys = 64; // what fits into a returned struct

    // A real from GML -> a whole number. NaN and out-of-range values become -1, which every check refuses
    std::int32_t to_int(double v) { return std::isfinite(v) && std::fabs(v) < 2.0e9 ? static_cast<std::int32_t>(v) : -1; }
    std::int64_t to_long(double v) { return std::isfinite(v) && std::fabs(v) < 9.0e15 ? static_cast<std::int64_t>(v) : -2; }
    std::int32_t to_int(const std::optional<double>& v, std::int32_t none) { return v ? to_int(*v) : none; }

    Shape to_shape(const std::vector<double>& v)
    {
        Shape s;
        for (double d : v) s.push_back(to_long(d));
        return s;
    }
    std::vector<double> to_reals(const Shape& s) {
        std::vector<double> r;
        for (const auto n : s) r.push_back(double(n));
        return r;
    }

    // The bytes of a buffer from an offset on, or null and the error
    std::uint8_t* bytes_of(const GMBuffer& b, std::int64_t offset, std::int64_t size)
    {
        if (b.data() && offset >= 0 && size >= 0 && static_cast<std::uint64_t>(offset) + static_cast<std::uint64_t>(size) <= b.length())
            return reinterpret_cast<std::uint8_t*>(b.data()) + offset;
        (void)fail(BufferTooSmall, std::to_string(size) + " bytes at offset " + std::to_string(offset) + " don't fit in the buffer of " + std::to_string(b.data() ? b.length() : 0));
        return nullptr;
    }

    TensorPtr tensor_of(std::int32_t id)
    {
        TensorPtr t = tensors::get(id);
        if (!t) (void)fail(InvalidHandle, "there is no tensor " + std::to_string(id));
        return t;
    }
    TensorPtr to_change(std::int32_t id) // null: freed, or no memory
    {
        if (!tensor_of(id)) return nullptr;
        TensorPtr t = tensors::change(id);
        if (!t) (void)fail(OutOfMemory, "no memory for a copy of the tensor: a run still uses it");
        return t;
    }
    std::int32_t why_not(std::int32_t id) { return tensors::get(id) ? OutOfMemory : InvalidHandle; }

    gm_structs::OnnxSessionInfo describe(const SessionInfo& i)
    {
        const LoadReport& r = i.report;
        gm_structs::OnnxSessionInfo o{};
        o.session = i.session;
        o.ready = i.ready;
        o.status = r.status;
        o.error_message = r.error;
        o.input_count = static_cast<std::int32_t>(r.inputs.size());
        o.output_count = static_cast<std::int32_t>(r.outputs.size());
        o.accelerator = static_cast<std::int32_t>(r.accelerator);
        const char* name = accelerator_name(r.accelerator);
        o.accelerator_name = name ? name : "";
        o.fallback_reason = r.fallback.substr(0, 600);
        o.node_count = r.nodes;
        o.accelerated_nodes = r.accelerated;
        o.threads = r.threads;
        o.load_ms = r.load_ms;
        o.warm_up_ms = r.warm_up_ms;
        o.producer = r.producer.substr(0, 200);
        o.graph_name = r.graph.substr(0, 200);
        o.description = r.description.substr(0, 1000);
        o.model_version = r.model_version;
        std::size_t room = 3000;
        for (std::size_t k = 0; k < r.metadata.size() && k < kMostMetadataKeys && r.metadata[k].first.size() < room; ++k)
        {
            o.metadata_keys.push_back(r.metadata[k].first);
            room -= r.metadata[k].first.size();
        }
        return o;
    }

    bool find_session(std::int32_t session, SessionInfo& i)
    {
        if (engine::session_info(session, i)) return true;
        i.session = session;
        i.report.status = fail(InvalidHandle, "there is no session " + std::to_string(session));
        i.report.error = last_error();
        return false;
    }

    std::int32_t load(Source source, const std::optional<gm_structs::OnnxSessionOptions>& in, const GMFunction& callback)
    {
        SessionOptions o;
        if (in)
        {
            o.accelerator = static_cast<Accelerator>(to_int(in->accelerator, 0));
            o.allow_fallback = in->allow_fallback.value_or(true);
            o.threads = std::min(64, std::max(0, to_int(in->threads, 0)));
            o.warm_up = in->warm_up.value_or(false);
            if (in->dimension_names) o.dimension_names = *in->dimension_names;
            if (in->dimension_values) o.dimension_values = to_shape(*in->dimension_values);
        }
        SessionCallback done;
        if (callback) done = [callback](const SessionInfo& i) { callback.call(describe(i)); };
        return engine::session_load(std::move(source), std::move(o), std::move(done));
    }

    gm_structs::OnnxValueInfo value_info(std::int32_t session, std::int32_t index, bool input)
    {
        gm_structs::OnnxValueInfo o{};
        SessionInfo i;
        if (!find_session(session, i)) return o;
        const std::vector<ValueInfo>& list = input ? i.report.inputs : i.report.outputs;
        if (!i.ready) (void)fail(NotReady, "the model is not loaded");
        else if (index < 0 || index >= static_cast<std::int32_t>(list.size())) (void)fail(OutOfRange, "the model has " + std::to_string(list.size()) + (input ? " inputs" : " outputs"));
        else
        {
            const ValueInfo& v = list[static_cast<std::size_t>(index)];
            o.found = true;
            o.name = v.name;
            o.tensor_type = v.type;
            o.shape = to_reals(v.shape);
            o.dimension_names = v.dimension_names;
        }
        return o;
    }

    bool good_channels(std::int32_t c) { return c >= 0 && c <= static_cast<std::int32_t>(image::Channels::Alpha); }
    bool good_fit(std::int32_t f) { return f >= 0 && f <= static_cast<std::int32_t>(image::Fit::Contain); }

    // mean and deviation: one number, or one for every channel
    const char* check_norm(const std::vector<double>& mean, const std::vector<double>& deviation)
    {
        for (double d : mean)
            if (!std::isfinite(d)) return "mean_value holds something that is not a number";
        for (double d : deviation)
            if (!std::isfinite(d) || d == 0) return "deviation must not be 0";
        return mean.size() > 4 || deviation.size() > 4 ? "mean_value and deviation have one number, or one per channel" : nullptr;
    }

    bool read_audio(const std::optional<gm_structs::OnnxAudioOptions>& in, audio::Options& a)
    {
        if (!in) return true;
        a.rate = to_int(in->sample_rate, a.rate);
        a.channels = to_int(in->channels, a.channels);
        a.type = to_int(in->sample_type, a.type);
        a.target = to_int(in->target_rate, a.target);
        if (in->length) a.length = to_long(*in->length);
        a.normalize = in->normalize.value_or(false);
        a.flat = in->flat.value_or(false);
        if (a.length < 0 || a.length > kMaxBytes / 4) return fail(InvalidArgument, "length must be 0 or more samples"), false;
        return true;
    }
}

// =====================================================================================================================
// Library
// =====================================================================================================================

std::string onnx_get_version() { return kVersion; }

std::string onnx_get_runtime_version() { return platform::version(); }

std::int32_t onnx_get_availability()
{
    const std::string why = platform::start();
    return why.empty() ? static_cast<std::int32_t>(Ok) : fail(RuntimeMissing, why);
}

bool onnx_has_accelerator(std::int32_t accelerator) { return platform::has(static_cast<Accelerator>(accelerator)); }

std::string onnx_get_accelerator_name(std::int32_t accelerator)
{
    const char* n = accelerator_name(static_cast<Accelerator>(accelerator));
    return n ? n : "";
}

std::int32_t onnx_shutdown()
{
    engine::shutdown();
    return Ok;
}

std::string onnx_last_error() { return last_error(); }

gm_structs::OnnxStats onnx_get_stats()
{
    gm_structs::OnnxStats o{};
    o.sessions = engine::session_count();
    o.tensors = tensors::count();
    o.tensor_bytes = tensors::byte_size();
    o.runs = engine::active_runs();
    return o;
}

// =====================================================================================================================
// Sessions
// =====================================================================================================================

std::int32_t onnx_session_load(std::string_view path, const std::optional<gm_structs::OnnxSessionOptions>& options, const GMFunction& callback)
{
    if (path.empty()) return fail(InvalidArgument, "path is empty");
    Source s;
    s.path = std::string(path);
    return load(std::move(s), options, callback);
}

std::int32_t onnx_session_load_buffer(GMBuffer model, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::OnnxSessionOptions>& options, const GMFunction& callback)
{
    const std::uint8_t* p = bytes_of(model, offset, size);
    if (!p) return BufferTooSmall;
    if (size == 0) return fail(InvalidArgument, "size is 0");
    Source s;
    s.bytes = std::make_shared<std::string>(reinterpret_cast<const char*>(p), static_cast<std::size_t>(size));
    return load(std::move(s), options, callback);
}

std::int32_t onnx_session_free(std::int32_t session) { return engine::session_free(session); }

bool onnx_session_is_ready(std::int32_t session)
{
    SessionInfo i;
    return engine::session_info(session, i) && i.ready;
}

gm_structs::OnnxSessionInfo onnx_session_get_info(std::int32_t session)
{
    SessionInfo i;
    (void)find_session(session, i);
    return describe(i);
}

gm_structs::OnnxValueInfo onnx_session_get_input(std::int32_t session, std::int32_t index) { return value_info(session, index, true); }

gm_structs::OnnxValueInfo onnx_session_get_output(std::int32_t session, std::int32_t index) { return value_info(session, index, false); }

std::string onnx_session_get_metadata(std::int32_t session, std::string_view key)
{
    SessionInfo i;
    if (find_session(session, i))
        for (const auto& m : i.report.metadata)
            if (m.first == key) return m.second;
    return "";
}

gm_structs::OnnxSessionStats onnx_session_get_stats(std::int32_t session)
{
    gm_structs::OnnxSessionStats o{};
    SessionStats s;
    if (!engine::session_stats(session, s))
    {
        (void)fail(InvalidHandle, "there is no session " + std::to_string(session));
        return o;
    }
    o.waiting = s.waiting;
    o.run_count = s.runs;
    o.failed_count = s.failed;
    o.last_ms = s.last;
    o.average_ms = s.runs > 0 ? s.total / s.runs : 0;
    o.best_ms = s.best;
    o.worst_ms = s.worst;
    return o;
}

// =====================================================================================================================
// Running
// =====================================================================================================================

std::int32_t onnx_run(std::int32_t session, const std::vector<std::int32_t>& inputs, const std::optional<gm_structs::OnnxRunOptions>& options, const GMFunction& callback)
{
    RunOptions o;
    if (options)
    {
        if (options->input_names) o.input_names = *options->input_names;
        if (options->output_names) o.output_names = *options->output_names;
        if (options->output_tensors) o.output_tensors = *options->output_tensors;
    }
    RunCallback done;
    if (callback)
        done = [callback](const RunResult& r) {
            gm_structs::OnnxResult g{};
            g.run = r.run;
            g.session = r.session;
            g.success = r.status == Ok;
            g.status = r.status;
            g.error_message = r.error.substr(0, 3000);
            g.outputs = r.outputs;
            g.output_names = r.output_names;
            g.wait_ms = r.wait_ms;
            g.run_ms = r.run_ms;
            callback.call(g);
        };
    return engine::run(session, inputs, std::move(o), std::move(done));
}

std::int32_t onnx_run_cancel(std::int32_t run) { return engine::run_cancel(run); }

std::int32_t onnx_session_cancel(std::int32_t session) { return engine::session_cancel(session); }

bool onnx_run_is_active(std::int32_t run) { return engine::run_is_active(run); }

// =====================================================================================================================
// Tensors
// =====================================================================================================================

std::int32_t onnx_tensor_create(std::int32_t tensor_type, const std::vector<double>& shape)
{
    Outcome o;
    TensorPtr t = make_tensor(tensor_type, to_shape(shape), o);
    if (t) clear(*t);
    return give(std::move(t), o);
}

std::int32_t onnx_tensor_free(std::int32_t tensor) { return tensors::remove(tensor) ? static_cast<std::int32_t>(Ok) : fail(InvalidHandle, "there is no tensor " + std::to_string(tensor)); }

std::int32_t onnx_tensor_free_all()
{
    tensors::clear();
    return Ok;
}

bool onnx_tensor_is_valid(std::int32_t tensor) { return tensors::get(tensor) != nullptr; }

gm_structs::OnnxTensorInfo onnx_tensor_get_info(std::int32_t tensor)
{
    gm_structs::OnnxTensorInfo o{};
    o.tensor = tensor;
    const TensorPtr t = tensor_of(tensor);
    if (!t) return o;
    o.valid = true;
    o.tensor_type = t->type;
    o.shape = to_reals(t->shape);
    o.element_count = static_cast<double>(t->count);
    o.element_bytes = static_cast<std::int32_t>(type_size(t->type));
    o.byte_size = static_cast<double>(t->count) * o.element_bytes;
    return o;
}

namespace
{
    // first and count against the tensor
    bool part_of(const Tensor& t, double first, double count, std::int64_t& f, std::int64_t& n)
    {
        f = to_long(first);
        n = to_long(count);
        if (f >= 0 && n >= 0 && f <= t.count && n <= t.count - f) return true;
        return fail(OutOfRange, "the tensor has " + std::to_string(t.count) + " elements, not " + std::to_string(n) + " from " + std::to_string(f) + " on"), false;
    }
}

std::int32_t onnx_tensor_write(std::int32_t tensor, double first, double count, GMBuffer source, std::int32_t offset, std::int32_t source_type)
{
    const std::size_t size = type_size(source_type);
    if (!size) return fail(InvalidArgument, "source_type must be an OnnxType");
    TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    std::int64_t f = 0, n = 0;
    if (!part_of(*t, first, count, f, n)) return OutOfRange;
    const std::uint8_t* p = bytes_of(source, offset, n * static_cast<std::int64_t>(size));
    if (!p) return BufferTooSmall;
    t.reset(); // else it looks as if a run held it
    t = to_change(tensor);
    if (!t) return why_not(tensor);
    convert(p, source_type, t->at(f), t->type, n);
    return Ok;
}

std::int32_t onnx_tensor_read(std::int32_t tensor, double first, double count, GMBuffer target, std::int32_t offset, std::int32_t target_type)
{
    const std::size_t size = type_size(target_type);
    if (!size) return fail(InvalidArgument, "target_type must be an OnnxType");
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    std::int64_t f = 0, n = 0;
    if (!part_of(*t, first, count, f, n)) return OutOfRange;
    std::uint8_t* p = bytes_of(target, offset, n * static_cast<std::int64_t>(size));
    if (!p) return BufferTooSmall;
    convert(t->at(f), t->type, p, target_type, n);
    return static_cast<std::int32_t>(n);
}

double onnx_tensor_get(std::int32_t tensor, double index)
{
    const TensorPtr t = tensor_of(tensor);
    std::int64_t f = 0, n = 0;
    return t && part_of(*t, index, 1, f, n) ? get_number(*t, f) : 0;
}

std::int32_t onnx_tensor_set(std::int32_t tensor, double index, double value)
{
    const TensorPtr t = to_change(tensor);
    if (!t) return why_not(tensor);
    std::int64_t f = 0, n = 0;
    if (!part_of(*t, index, 1, f, n)) return OutOfRange;
    set_number(*t, f, value);
    return Ok;
}

std::int32_t onnx_tensor_fill(std::int32_t tensor, double value)
{
    const TensorPtr t = to_change(tensor);
    if (!t) return why_not(tensor);
    if (t->count == 0) return Ok;
    set_number(*t, 0, value);
    // doubles what is filled
    const std::size_t size = type_size(t->type), all = static_cast<std::size_t>(t->count) * size;
    for (std::size_t done = size; done < all; done *= 2) std::memcpy(t->bytes.data() + done, t->bytes.data(), std::min(done, all - done));
    return Ok;
}

std::int32_t onnx_tensor_reshape(std::int32_t tensor, const std::vector<double>& shape)
{
    const TensorPtr t = to_change(tensor);
    if (!t) return why_not(tensor);
    Shape s = to_shape(shape);
    const auto open = std::find(s.begin(), s.end(), -1);
    if (open != s.end())
    {
        *open = 1;
        const std::int64_t rest = shape_count(s);
        *open = rest > 0 && t->count % rest == 0 ? t->count / rest : -1;
    }
    if (s.size() > 16 || shape_count(s) != t->count) return fail(ShapeMismatch, "the tensor has " + std::to_string(t->count) + " elements: that is not " + shape_text(s));
    t->shape = std::move(s);
    return Ok;
}

std::int32_t onnx_tensor_slice(std::int32_t tensor, std::int32_t axis, double start, double length)
{
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    if (!math::find_axis(*t, axis)) return fail(OutOfRange, "the tensor has no axis " + std::to_string(axis));
    Outcome o;
    TensorPtr r = math::slice(*t, axis, to_long(start), to_long(length), o);
    return give(std::move(r), o);
}

std::int32_t onnx_tensor_transpose(std::int32_t tensor, const std::vector<std::int32_t>& axes)
{
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    Outcome o;
    TensorPtr r = math::transpose(*t, axes, o);
    return give(std::move(r), o);
}

std::int32_t onnx_tensor_convert(std::int32_t tensor, std::int32_t tensor_type)
{
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    Outcome o;
    TensorPtr r = to_type(*t, tensor_type, o);
    return give(std::move(r), o);
}

// =====================================================================================================================
// Arithmetic
// =====================================================================================================================

namespace
{
    bool is_fraction(const Tensor& t) { return t.type == F32 || t.type == F64 || t.type == F16; }
}

std::int32_t onnx_tensor_softmax(std::int32_t tensor, std::int32_t axis)
{
    const TensorPtr t = to_change(tensor);
    if (!t) return why_not(tensor);
    if (!is_fraction(*t)) return fail(TypeMismatch, "softmax needs a tensor of Float32, Float16 or Float64");
    if (!math::find_axis(*t, axis)) return fail(OutOfRange, "the tensor " + shape_text(t->shape) + " has no such axis");
    return math::softmax(*t, axis) ? static_cast<std::int32_t>(Ok) : fail(OutOfMemory, "no memory for softmax");
}

std::int32_t onnx_tensor_sigmoid(std::int32_t tensor)
{
    const TensorPtr t = to_change(tensor);
    if (!t) return why_not(tensor);
    if (!is_fraction(*t)) return fail(TypeMismatch, "sigmoid needs a tensor of Float32, Float16 or Float64");
    math::sigmoid(*t);
    return Ok;
}

std::int32_t onnx_tensor_scale(std::int32_t tensor, double multiply, double add)
{
    const TensorPtr t = to_change(tensor);
    if (!t) return why_not(tensor);
    math::scale(*t, multiply, add);
    return Ok;
}

std::int32_t onnx_tensor_argmax(std::int32_t tensor, std::int32_t axis)
{
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    if (!math::find_axis(*t, axis)) return fail(OutOfRange, "the tensor " + shape_text(t->shape) + " has no such axis");
    Outcome o;
    TensorPtr r = math::argmax(*t, axis, o);
    return give(std::move(r), o);
}

gm_structs::OnnxRange onnx_tensor_get_range(std::int32_t tensor)
{
    gm_structs::OnnxRange o{};
    o.minimum_index = o.maximum_index = -1;
    const TensorPtr t = tensor_of(tensor);
    if (!t) return o;
    const math::Range r = math::range(*t);
    o.minimum = r.low;
    o.maximum = r.high;
    o.average = r.average;
    o.minimum_index = static_cast<double>(r.low_at);
    o.maximum_index = static_cast<double>(r.high_at);
    return o;
}

gm_structs::OnnxTopK onnx_tensor_top_k(std::int32_t tensor, std::int32_t count)
{
    gm_structs::OnnxTopK o{};
    const TensorPtr t = tensor_of(tensor);
    if (t) math::top_k(*t, std::min(200, std::max(0, count)), o.indices, o.values);
    return o;
}

gm_structs::OnnxBoxes onnx_nms(std::int32_t boxes, std::int32_t scores, const std::optional<gm_structs::OnnxBoxOptions>& options)
{
    gm_structs::OnnxBoxes o{};
    const TensorPtr b = tensor_of(boxes), s = tensor_of(scores);
    if (!b || !s) return o;
    math::BoxOptions p;
    if (options)
    {
        const std::int32_t f = to_int(options->box_format, 0);
        if (f < 0 || f > 2) return (void)fail(InvalidArgument, "box_format must be an OnnxBoxFormat"), o;
        p.format = static_cast<math::BoxFormat>(f);
        p.score = options->score_threshold.value_or(p.score);
        p.overlap = options->overlap_threshold.value_or(p.overlap);
        p.most = std::min(150, std::max(0, to_int(options->max_boxes, p.most)));
        p.classes_first = options->classes_first.value_or(false);
        p.any_class = options->any_class.value_or(false);
    }
    std::vector<math::Box> found;
    const std::string why = math::nms(*b, *s, p, found);
    if (!why.empty()) (void)fail(ShapeMismatch, why);
    for (const math::Box& x : found)
    {
        gm_structs::OnnxBox g{};
        g.left = x.left;
        g.top = x.top;
        g.box_width = x.width;
        g.box_height = x.height;
        g.confidence = x.score;
        g.class_index = x.cls;
        g.box_index = x.index;
        o.boxes.push_back(g);
    }
    return o;
}

// =====================================================================================================================
// Pictures
// =====================================================================================================================

std::int32_t onnx_tensor_from_image(GMBuffer pixels, std::int32_t offset, std::int32_t width, std::int32_t height, const std::optional<gm_structs::OnnxImageOptions>& options)
{
    if (width <= 0 || height <= 0) return fail(InvalidArgument, "width and height must be more than 0");
    const std::uint8_t* p = bytes_of(pixels, offset, static_cast<std::int64_t>(width) * height * 4);
    if (!p) return BufferTooSmall;
    image::FromOptions f;
    if (options)
    {
        const auto size = [](const std::optional<double>& v) { return v ? to_long(*v) : 0; };
        const std::int32_t fit = to_int(options->fit, 0), layout = to_int(options->layout, 0), channels = to_int(options->channels, 0);
        f.width = size(options->width), f.height = size(options->height);
        f.x = size(options->source_x), f.y = size(options->source_y), f.w = size(options->source_width), f.h = size(options->source_height);
        f.type = to_int(options->tensor_type, F32);
        if (!good_fit(fit) || layout < 0 || layout > 1 || !good_channels(channels)) return fail(InvalidArgument, "fit, layout or channels is not one of its enum");
        if (f.width < 0 || f.height < 0 || f.w < 0 || f.h < 0) return fail(InvalidArgument, "a size is negative");
        f.fit = static_cast<image::Fit>(fit);
        f.layout = static_cast<image::Layout>(layout);
        f.channels = static_cast<image::Channels>(channels);
        f.scale = options->scale.value_or(f.type == F32 || f.type == F16 || f.type == F64 ? 1.0 / 255 : 1.0);
        if (options->mean_value) f.mean = *options->mean_value;
        if (options->deviation) f.deviation = *options->deviation;
        if (const char* why = check_norm(f.mean, f.deviation)) return fail(InvalidArgument, why);
        f.pad = static_cast<std::uint32_t>(std::max(0, to_int(options->pad_colour, 0)));
        f.smooth = options->smooth.value_or(true);
    }
    Outcome o;
    TensorPtr t = image::from_image(p, width, height, f, o);
    return give(std::move(t), o);
}

std::int32_t onnx_tensor_to_image(std::int32_t tensor, GMBuffer pixels, std::int32_t offset, const std::optional<gm_structs::OnnxPictureOptions>& options)
{
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    image::ToOptions p;
    if (options)
    {
        const std::int32_t layout = to_int(options->layout, 0), palette = to_int(options->palette, 0);
        p.width = to_int(options->width, 0), p.height = to_int(options->height, 0);
        p.channels = to_int(options->channels, -1);
        p.index = to_int(options->index, 0);
        if (layout < 0 || layout > 1 || palette < 0 || palette > 3 || (options->channels && !good_channels(p.channels)) || p.width < 0 || p.height < 0)
            return fail(InvalidArgument, "layout, palette or channels is not one of its enum, or a size is negative");
        p.layout = static_cast<image::Layout>(layout);
        p.palette = static_cast<image::Palette>(palette);
        p.scale = options->scale.value_or(p.scale);
        if (options->mean_value) p.mean = *options->mean_value;
        if (options->deviation) p.deviation = *options->deviation;
        if (const char* why = check_norm(p.mean, p.deviation)) return fail(InvalidArgument, why);
        p.stretch_range = options->stretch_range.value_or(false);
        p.invert = options->invert.value_or(false);
        p.only_alpha = options->only_alpha.value_or(false);
    }
    std::int64_t w = 0, h = 0;
    std::string why;
    std::int32_t status = image::picture_size(*t, p, w, h, why);
    if (status != Ok) return fail(status, why);
    std::uint8_t* to = bytes_of(pixels, offset, w * h * 4);
    if (!to) return BufferTooSmall;
    status = image::to_image(*t, p, to, why);
    return status == Ok ? status : fail(status, why);
}

gm_structs::OnnxImageFit onnx_image_get_fit(double width, double height, double model_width, double model_height, std::int32_t fit)
{
    gm_structs::OnnxImageFit o{};
    if (!(width > 0 && height > 0 && model_width > 0 && model_height > 0) || !good_fit(fit)) return (void)fail(InvalidArgument, "the sizes must be more than 0, and fit an OnnxFit"), o;
    const image::Place p = image::place(width, height, model_width, model_height, static_cast<image::Fit>(fit), true);
    o.scale_x = p.scale_x;
    o.scale_y = p.scale_y;
    o.offset_x = p.offset_x;
    o.offset_y = p.offset_y;
    return o;
}

// =====================================================================================================================
// Sound
// =====================================================================================================================

std::int32_t onnx_tensor_from_audio(GMBuffer samples, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::OnnxAudioOptions>& options)
{
    const std::uint8_t* p = bytes_of(samples, offset, size);
    if (!p) return BufferTooSmall;
    audio::Options a;
    if (!read_audio(options, a)) return InvalidArgument;
    Outcome o;
    TensorPtr t = audio::from_samples(p, static_cast<std::size_t>(size), a, o);
    return give(std::move(t), o);
}

std::int32_t onnx_tensor_from_wav(GMBuffer file, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::OnnxAudioOptions>& options)
{
    const std::uint8_t* p = bytes_of(file, offset, size);
    if (!p) return BufferTooSmall;
    audio::Options a;
    if (!read_audio(options, a)) return InvalidArgument;
    Outcome o;
    TensorPtr t = audio::from_wav(p, static_cast<std::size_t>(size), a, o);
    return give(std::move(t), o);
}

std::int32_t onnx_tensor_to_audio(std::int32_t tensor, GMBuffer samples, std::int32_t offset)
{
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    if (t->count > 0x3FFFFFFF) return fail(OutOfRange, "the sound is too long");
    std::uint8_t* p = bytes_of(samples, offset, t->count * 2);
    if (!p) return BufferTooSmall;
    for (std::int64_t i = 0; i < t->count; ++i, p += 2)
    {
        const double v = get_number(*t, i) * 32767;
        const std::int16_t s = static_cast<std::int16_t>(std::lround(v > 32767 ? 32767 : v > -32768 ? v : v == v ? -32768 : 0));
        std::memcpy(p, &s, 2); // the offset may be odd
    }
    return static_cast<std::int32_t>(t->count);
}

std::int32_t onnx_tensor_mel(std::int32_t tensor, const std::optional<gm_structs::OnnxMelOptions>& options)
{
    const TensorPtr t = tensor_of(tensor);
    if (!t) return InvalidHandle;
    audio::MelOptions m;
    if (options)
    {
        m.rate = to_int(options->sample_rate, m.rate);
        m.fft = to_int(options->fft_size, m.fft);
        m.window = to_int(options->window_size, 0);
        m.hop = to_int(options->hop_size, m.hop);
        m.mels = to_int(options->mel_count, m.mels);
        m.low = options->low_hz.value_or(m.low);
        m.high = options->high_hz.value_or(m.high);
        const std::int32_t scale = to_int(options->mel_scale, 0), log = to_int(options->logarithm, 1);
        if (scale < 0 || scale > 1 || log < 0 || log > 3) return fail(InvalidArgument, "mel_scale or logarithm is not one of its enum");
        m.slaney = scale == 1;
        m.log = static_cast<audio::Log>(log);
        m.area_norm = options->area_norm.value_or(false);
        m.power = options->spectrum_power.value_or(m.power);
        m.floor = options->log_floor.value_or(m.floor);
        m.center = options->center.value_or(true);
        m.time_first = options->time_first.value_or(false);
        m.mfcc = to_int(options->mfcc_count, 0);
    }
    Outcome o;
    TensorPtr r = audio::mel(*t, m, o);
    return give(std::move(r), o);
}
