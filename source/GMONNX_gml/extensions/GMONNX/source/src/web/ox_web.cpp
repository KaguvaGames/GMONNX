// GMONNX in a browser: the same C++ as WebAssembly, and ONNX Runtime is Microsoft's own JavaScript package, onnxruntime-web,
// in a worker of its own. There are no threads here: JavaScript (tools/web/bridge.js) asks gox_web_next() what there is to do,
// does it with promises, and tells the result. Meanwhile the game goes on.
// The only accelerator is WebGPU, for a model that asks for it. Whether it really works is known when that model is loaded.
#include "core/ox_engine.h"

#include <cstdlib>
#include <map>

#define IMPORT(name) __attribute__((import_module("env"), import_name(#name)))
#define EXPORT extern "C" __attribute__((used, visibility("default")))

extern "C" IMPORT(gox_web_wake) void gox_web_wake(std::int32_t session);
extern "C" IMPORT(gox_web_close) void gox_web_close(std::int32_t session);
extern "C" IMPORT(gox_web_clock) double gox_web_clock();
extern "C" IMPORT(gox_web_has_gpu) std::int32_t gox_web_has_gpu(); // the browser knows WebGPU

using namespace gox;

namespace
{
    bool is_gpu(Accelerator a) { return a == Accelerator::Hardware || a == Accelerator::WebGPU; }
    const char* no_accelerator(Accelerator a) { return is_gpu(a) ? "this browser has no WebGPU" : "a browser has only the processor and WebGPU"; }

    struct Job // what JavaScript works on for a session
    {
        Work work;
        RunReport report;
    };
    std::map<std::int32_t, Job>& jobs()
    {
        static std::map<std::int32_t, Job> j;
        return j;
    }

    std::int32_t address(const void* p) { return static_cast<std::int32_t>(reinterpret_cast<std::intptr_t>(p)); }

    std::vector<std::string> split(const std::string& s, char by)
    {
        std::vector<std::string> out;
        std::size_t from = 0;
        for (std::size_t i = s.find(by); i != std::string::npos; i = s.find(by, from))
        {
            out.push_back(s.substr(from, i - from));
            from = i + 1;
        }
        out.push_back(s.substr(from));
        return out;
    }

    // Lines that end with 0x1E, parts of a line between 0x1F, parts of a part between 0x1D
    void read_report(const std::string& text, LoadReport& r)
    {
        for (const std::string& line : split(text, '\x1e'))
        {
            const std::vector<std::string> p = split(line, '\x1f');
            if ((p[0] == "in" || p[0] == "out") && p.size() == 5)
            {
                ValueInfo v;
                v.name = p[1];
                v.type = std::atoi(p[2].c_str());
                if (!type_size(v.type)) v.type = Unknown;
                if (!p[3].empty())
                {
                    for (const std::string& d : split(p[3], ',')) v.shape.push_back(std::atoll(d.c_str()));
                    v.dimension_names = split(p[4], '\x1d');
                }
                (p[0] == "in" ? r.inputs : r.outputs).push_back(std::move(v));
            }
            else if (p[0] == "meta" && p.size() == 3) r.metadata.emplace_back(p[1], p[2]);
            else if (p[0] == "model" && p.size() == 10)
            {
                r.producer = p[1];
                r.graph = p[2];
                r.description = p[3];
                r.model_version = std::atof(p[4].c_str());
                r.load_ms = std::atof(p[5].c_str());
                r.warm_up_ms = std::atof(p[6].c_str());
                r.threads = std::atoi(p[7].c_str());
                r.accelerator = p[8] == "1" ? Accelerator::WebGPU : Accelerator::Processor;
                r.fallback = p[9];
            }
        }
    }
}

namespace gox::platform
{
    void open(std::int32_t) {}
    void wake(std::int32_t session) { gox_web_wake(session); }
    void stop(std::int32_t, std::int32_t) {} // a run can't be interrupted: its result is dropped
    void close(std::int32_t session)
    {
        jobs().erase(session);
        gox_web_close(session);
    }
    void finish() {}
    double clock() { return gox_web_clock(); }

    // onnxruntime-web is fetched with the first model: what is wrong then is told by that model's callback
    std::string start() { return ""; }
    std::string version() { return "1.23.2"; }
    bool has(Accelerator a) { return a == Accelerator::Processor || a == Accelerator::Fastest || (is_gpu(a) && gox_web_has_gpu()); }
}

// ---- for tools/web/bridge.js ---------------------------------------------------------------------------------------------------
// 0: nothing to do, 1: load a model, 2: run it
EXPORT std::int32_t gox_web_next(std::int32_t session)
{
    Work w;
    while (engine::next(session, w))
    {
        if (w.kind == Work::Kind::Load && !platform::has(w.options.accelerator) && !w.options.allow_fallback)
        {
            LoadReport r;
            r.status = LoadFailed;
            r.error = no_accelerator(w.options.accelerator);
            engine::loaded(session, std::move(r));
            continue;
        }
        Job& j = jobs()[session];
        j.work = std::move(w);
        j.report = RunReport();
        return j.work.kind == Work::Kind::Load ? 1 : 2;
    }
    jobs().erase(session);
    return 0;
}

// out: path, bytes (or 0), their size, warm up, number of fixed sizes, try the graphics card, may fall back
EXPORT void gox_web_load_info(std::int32_t session, std::int32_t* out)
{
    const Work& w = jobs()[session].work;
    out[0] = address(w.source.path.c_str());
    out[1] = w.source.bytes ? address(w.source.bytes->data()) : 0;
    out[2] = w.source.bytes ? static_cast<std::int32_t>(w.source.bytes->size()) : 0;
    out[3] = w.options.warm_up || w.options.accelerator == Accelerator::Fastest;
    out[4] = static_cast<std::int32_t>(w.options.dimension_names.size());
    out[5] = is_gpu(w.options.accelerator);
    out[6] = w.options.allow_fallback;
}
// out: name, size
EXPORT void gox_web_dimension(std::int32_t session, std::int32_t i, std::int32_t* out)
{
    const Work& w = jobs()[session].work;
    out[0] = address(w.options.dimension_names[static_cast<std::size_t>(i)].c_str());
    out[1] = static_cast<std::int32_t>(w.options.dimension_values[static_cast<std::size_t>(i)]);
}

EXPORT void gox_web_loaded(std::int32_t session, std::int32_t status, const char* error, const char* report)
{
    const auto j = jobs().find(session);
    if (j == jobs().end()) return; // freed meanwhile
    LoadReport r;
    r.status = status;
    r.error = error;
    if (status == Ok)
    {
        read_report(report, r);
        const Accelerator asked = j->second.work.options.accelerator;
        if (r.fallback.empty() && !platform::has(asked)) r.fallback = no_accelerator(asked);
    }
    j->second.work = Work();
    engine::loaded(session, std::move(r));
}

EXPORT void gox_web_fell_back(std::int32_t session, const char* why) { engine::fell_back(session, why); }

// out: run, inputs, outputs
EXPORT void gox_web_run_info(std::int32_t session, std::int32_t* out)
{
    const Work& w = jobs()[session].work;
    out[0] = w.run;
    out[1] = static_cast<std::int32_t>(w.inputs.size());
    out[2] = static_cast<std::int32_t>(w.output_names.size());
}
// out: name, type, data, bytes, rank, then the sizes (16 at most)
EXPORT void gox_web_input(std::int32_t session, std::int32_t k, std::int32_t* out)
{
    const Work& w = jobs()[session].work;
    const Tensor& t = *w.inputs[static_cast<std::size_t>(k)];
    out[0] = address(w.input_names[static_cast<std::size_t>(k)].c_str());
    out[1] = t.type;
    out[2] = address(t.bytes.data());
    out[3] = static_cast<std::int32_t>(static_cast<std::size_t>(t.count) * type_size(t.type));
    out[4] = static_cast<std::int32_t>(t.shape.size());
    for (std::size_t i = 0; i < t.shape.size(); ++i) out[5 + i] = static_cast<std::int32_t>(t.shape[i]);
}
EXPORT std::int32_t gox_web_output_name(std::int32_t session, std::int32_t k) { return address(jobs()[session].work.output_names[static_cast<std::size_t>(k)].c_str()); }

EXPORT std::int32_t gox_web_wanted(std::int32_t run) { return engine::wanted(run) ? 1 : 0; }

// The next output: where JavaScript puts its numbers, or 0
EXPORT std::int32_t gox_web_output(std::int32_t session, std::int32_t type, std::int32_t rank, const std::int32_t* dims)
{
    const auto j = jobs().find(session);
    if (j == jobs().end()) return 0;
    Outcome o;
    TensorPtr t = make_tensor(type, Shape(dims, dims + rank), o);
    if (!t)
    {
        j->second.report.status = o.status;
        j->second.report.error = o.why;
        return 0;
    }
    j->second.report.outputs.push_back(t);
    return address(t->bytes.data());
}
EXPORT void gox_web_finished(std::int32_t session, std::int32_t status, const char* error, double ms)
{
    const auto j = jobs().find(session);
    if (j == jobs().end()) return;
    RunReport r = std::move(j->second.report);
    if (r.status == Ok && status != Ok) r.status = status, r.error = error;
    if (r.status != Ok) r.outputs.clear();
    r.ms = ms;
    const std::int32_t run = j->second.work.run;
    j->second.work = Work(); // lets go of the inputs
    engine::finished(run, std::move(r));
}
