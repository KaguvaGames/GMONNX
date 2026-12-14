// GMONNX on ONNX Runtime (MIT, Microsoft): its C API, loaded when the game first needs it. The library isn't linked, so a game
// starts without it and onnx_get_availability() tells what is missing. The same library file serves other extensions: the
// GMONNXRuntime extension holds it.
#include "ox_ort.h"

#include "ox_files.h"

#include "onnxruntime_c_api.h"

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#include <dlfcn.h>
#endif
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <thread>

namespace gox
{
    namespace
    {
        const OrtApi* g_api = nullptr;
        OrtEnv* g_env = nullptr;
        std::string g_version;
        std::vector<std::string> g_providers;
        std::mutex g_lock;

        using GetBase = const OrtApiBase*(ORT_API_CALL*)(void);

#if defined(_WIN32)
        HMODULE g_library = nullptr;
        GetBase find_library(std::string& why)
        {
            // By its full path: Windows has an older onnxruntime.dll of its own, which a plain name would find
            HMODULE self = nullptr;
            GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, reinterpret_cast<LPCWSTR>(&find_library), &self);
            std::wstring w(32768, L'\0');
            w.resize(GetModuleFileNameW(self, &w[0], static_cast<DWORD>(w.size())));
            const std::size_t i = w.find_last_of(L"\\/");
            w = (i == std::wstring::npos ? std::wstring() : w.substr(0, i + 1)) + L"onnxruntime.dll";
            g_library = LoadLibraryExW(w.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
            if (!g_library)
            {
                why = "onnxruntime.dll could not be opened (Windows error " + std::to_string(GetLastError()) + "). It must be next to the game, and needs the Visual C++ 2015-2022 runtime";
                return nullptr;
            }
            return reinterpret_cast<GetBase>(reinterpret_cast<void*>(GetProcAddress(g_library, "OrtGetApiBase")));
        }
        void* symbol(const char* name) { return reinterpret_cast<void*>(GetProcAddress(g_library, name)); }
#elif defined(__APPLE__) && TARGET_OS_IPHONE
        // onnxruntime.xcframework is a static library that the app links
        GetBase find_library(std::string&) { return &OrtGetApiBase; }
        void* symbol(const char*) { return nullptr; }
#else
        void* g_library = RTLD_DEFAULT;
        GetBase find_library(std::string& why)
        {
            // Another extension may have opened it for everyone
            if (void* f = dlsym(RTLD_DEFAULT, "OrtGetApiBase")) return reinterpret_cast<GetBase>(f);
#if defined(__APPLE__)
            const char* const names[] = {"libonnxruntime.dylib", "onnxruntime.framework/onnxruntime", "../Frameworks/libonnxruntime.dylib"};
#else
            const char* const names[] = {"libonnxruntime.so", "libonnxruntime.so.1"};
#endif
            std::string dir;
#if !defined(__ANDROID__) // Android knows the folder (it can even be inside the .apk)
            Dl_info info{};
            if (dladdr(reinterpret_cast<void*>(&find_library), &info) && info.dli_fname)
            {
                const std::string p = info.dli_fname;
                const std::size_t i = p.rfind('/');
                dir = i == std::string::npos ? std::string("./") : p.substr(0, i + 1);
            }
#endif
            for (const char* n : names)
            {
                if (void* h = dlopen((dir + n).c_str(), RTLD_NOW | RTLD_LOCAL))
                    if (void* f = dlsym(h, "OrtGetApiBase"))
                    {
                        g_library = h;
                        return reinterpret_cast<GetBase>(f);
                    }
                if (const char* e = dlerror())
                    if (why.empty()) why = e;
            }
            if (why.empty()) why = "the ONNX Runtime library was not found";
            return nullptr;
        }
        void* symbol(const char* name) { return dlsym(g_library, name); }
#endif

        std::string text(OrtStatus* s)
        {
            if (!s) return "";
            std::string t = g_api->GetErrorMessage(s);
            g_api->ReleaseStatus(s);
            return t.empty() ? "unknown ONNX Runtime error" : t;
        }

        std::string open_library()
        {
            const std::lock_guard<std::mutex> hold(g_lock);
            if (g_env) return "";
            std::string why;
            const GetBase base = find_library(why);
            if (!base) return why.empty() ? "the library has no OrtGetApiBase" : why;
            g_version = base()->GetVersionString();
            g_api = base()->GetApi(ORT_API_VERSION);
            if (!g_api) return "ONNX Runtime " + g_version + " is older than the 1." + std::to_string(ORT_API_VERSION) + " that GMONNX needs";
            OrtEnv* env = nullptr;
            const std::string e = text(g_api->CreateEnv(ORT_LOGGING_LEVEL_FATAL, "gmonnx", &env));
            if (!e.empty()) return e;
            (void)text(g_api->DisableTelemetryEvents(env)); // Windows: no trace events for Microsoft
            char** names = nullptr;
            int n = 0;
            g_providers.clear();
            if (text(g_api->GetAvailableProviders(&names, &n)).empty())
            {
                for (int i = 0; i < n; ++i) g_providers.emplace_back(names[i]);
                (void)text(g_api->ReleaseAvailableProviders(names, n));
            }
            g_env = env;
            return "";
        }

        const char* provider(Accelerator a)
        {
            switch (a)
            {
            case Accelerator::CoreML: return "CoreMLExecutionProvider";
            case Accelerator::DirectML: return "DmlExecutionProvider";
            case Accelerator::NNAPI: return "NnapiExecutionProvider";
            case Accelerator::XNNPACK: return "XnnpackExecutionProvider";
            case Accelerator::WebGPU: return "WebGpuExecutionProvider";
            default: return "CPUExecutionProvider";
            }
        }

        constexpr Accelerator kHardware =
#if defined(_WIN32)
            Accelerator::DirectML;
#elif defined(__APPLE__)
            Accelerator::CoreML;
#elif defined(__ANDROID__)
            Accelerator::NNAPI;
#else
            Accelerator::Processor;
#endif

        std::string append(OrtSessionOptions* o, Accelerator a, int threads)
        {
            std::vector<const char*> keys, values;
            const std::string n = std::to_string(threads);
            const auto add = [&](const char* k, const char* v) { keys.push_back(k), values.push_back(v); };
            const char* name = "";
            switch (a)
            {
            case Accelerator::CoreML:
                name = "CoreML";
                // Not the newer "MLProgram": macOS 27 threw an exception in the middle of loading such a model, inside a dispatch
                // block where nobody can catch it, and the game was gone (a plain network of 5 convolutions, 2026-12-13)
                add("ModelFormat", "NeuralNetwork");
                break;
            case Accelerator::DirectML:
                name = "DML";
                add("device_filter", "gpu");
                add("performance_preference", "high_performance");
                (void)text(g_api->DisableMemPattern(o)); // DirectML asks for it
                break;
            case Accelerator::XNNPACK:
                name = "XNNPACK";
                add("intra_op_num_threads", n.c_str());
                break;
            case Accelerator::WebGPU: name = "WebGPU"; break;
            case Accelerator::NNAPI:
            {
                using Append = OrtStatus*(ORT_API_CALL*)(OrtSessionOptions*, std::uint32_t);
                const auto f = reinterpret_cast<Append>(symbol("OrtSessionOptionsAppendExecutionProvider_Nnapi"));
                if (!f) return "this library has no NNAPI";
                return text(f(o, 4)); // CPU_DISABLED: without it NNAPI may use its own slow processor code
            }
            default: return "";
            }
            return text(g_api->SessionOptionsAppendExecutionProvider(o, name, keys.data(), values.data(), keys.size()));
        }

        // Listens to what ONNX Runtime says while it loads a model: the only place where it tells which steps went where
        struct Log
        {
            std::mutex lock;
            bool on = true;
            std::int32_t processor = 0, other = 0, total = -1, taken = 0;

            static std::int32_t number_after(const std::string& s, const char* what)
            {
                const std::size_t i = s.find(what);
                return i == std::string::npos ? -1 : std::atoi(s.c_str() + i + std::strlen(what));
            }
            static void ORT_API_CALL listen(void* self, OrtLoggingLevel, const char*, const char*, const char*, const char* message)
            {
                Log& l = *static_cast<Log*>(self);
                const std::lock_guard<std::mutex> hold(l.lock);
                if (!l.on || !message) return;
                const std::string m = message;
                // " Node(s) placed on [CPUExecutionProvider]. Number of nodes: 12", or "All nodes placed on [...]. Number..."
                const std::size_t at = m.find("placed on [");
                if (at != std::string::npos)
                {
                    const std::int32_t n = std::max(0, number_after(m, "Number of nodes: "));
                    (m.compare(at + 11, 3, "CPU") == 0 ? l.processor : l.other) += n;
                }
                // "CoreMLExecutionProvider::GetCapability, number of partitions supported by CoreML: 1 number of nodes in the
                // graph: 12 number of nodes supported by CoreML: 12". It comes again after the graph has changed
                const std::int32_t graph = number_after(m, "number of nodes in the graph: ");
                if (graph >= 0)
                {
                    const std::size_t i = m.find("number of nodes supported by ");
                    const std::size_t c = i == std::string::npos ? i : m.find(": ", i);
                    const std::int32_t t = c == std::string::npos ? 0 : std::atoi(m.c_str() + c + 2);
                    if (l.total < 0 || t > l.taken) l.total = graph, l.taken = t;
                }
            }
        };

        class OrtModel final : public ort::Model
        {
        public:
            ~OrtModel() override
            {
                if (session_) g_api->ReleaseSession(session_);
                if (memory_) g_api->ReleaseMemoryInfo(memory_);
            }

            std::string open(const Work& w, const std::string& real, Accelerator a, int threads, ort::Brake& brake)
            {
                OrtSessionOptions* o = nullptr;
                std::string e = text(g_api->CreateSessionOptions(&o));
                if (!e.empty()) return e;
                // Waiting threads must sleep: the default keeps every core busy between two runs
                const bool own_threads = a == Accelerator::XNNPACK;
                for (OrtStatus* s : {g_api->SetIntraOpNumThreads(o, own_threads ? 1 : threads), g_api->SetInterOpNumThreads(o, 1), g_api->SetSessionExecutionMode(o, ORT_SEQUENTIAL),
                                     g_api->SetSessionGraphOptimizationLevel(o, ORT_ENABLE_ALL), g_api->AddSessionConfigEntry(o, "session.intra_op.allow_spinning", "0"),
                                     g_api->AddSessionConfigEntry(o, "session.inter_op.allow_spinning", "0"), g_api->SetUserLoggingFunction(o, &Log::listen, &log_),
                                     g_api->SetSessionLogSeverityLevel(o, ORT_LOGGING_LEVEL_VERBOSE)})
                {
                    const std::string t = text(s);
                    if (e.empty()) e = t;
                }
                for (std::size_t i = 0; e.empty() && i < w.options.dimension_names.size(); ++i)
                    e = text(g_api->AddFreeDimensionOverrideByName(o, w.options.dimension_names[i].c_str(), w.options.dimension_values[i]));
                if (e.empty()) e = append(o, a, threads);
                if (e.empty() && brake.loading(o))
                {
#ifdef _WIN32
                    const std::wstring path = files::wide(real);
#else
                    const std::string& path = real;
#endif
                    e = text(w.source.bytes ? g_api->CreateSessionFromArray(g_env, w.source.bytes->data(), w.source.bytes->size(), o, &session_) : g_api->CreateSession(g_env, path.c_str(), o, &session_));
                }
                else if (e.empty()) e = "cancelled";
                (void)brake.loading(nullptr);
                g_api->ReleaseSessionOptions(o);
                if (e.empty()) e = text(g_api->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &memory_));
                const std::lock_guard<std::mutex> hold(log_.lock);
                log_.on = false;
                return e;
            }

            void describe(LoadReport& r)
            {
                OrtAllocator* memory = nullptr;
                if (!text(g_api->GetAllocatorWithDefaultOptions(&memory)).empty()) return;
                const auto take = [&](OrtStatus* s, char* c) {
                    std::string t = text(s).empty() && c ? std::string(c) : std::string();
                    if (c) (void)text(g_api->AllocatorFree(memory, c));
                    return t;
                };
                for (const bool in : {true, false})
                {
                    std::size_t n = 0;
                    (void)text(in ? g_api->SessionGetInputCount(session_, &n) : g_api->SessionGetOutputCount(session_, &n));
                    for (std::size_t i = 0; i < n; ++i)
                    {
                        ValueInfo v;
                        char* name = nullptr;
                        OrtStatus* s = in ? g_api->SessionGetInputName(session_, i, memory, &name) : g_api->SessionGetOutputName(session_, i, memory, &name);
                        v.name = take(s, name);
                        OrtTypeInfo* type = nullptr;
                        if (text(in ? g_api->SessionGetInputTypeInfo(session_, i, &type) : g_api->SessionGetOutputTypeInfo(session_, i, &type)).empty())
                        {
                            const OrtTensorTypeAndShapeInfo* t = nullptr;
                            if (text(g_api->CastTypeInfoToTensorInfo(type, &t)).empty() && t) read_shape(t, v);
                            g_api->ReleaseTypeInfo(type);
                        }
                        (in ? r.inputs : r.outputs).push_back(std::move(v));
                    }
                }
                OrtModelMetadata* m = nullptr;
                if (!text(g_api->SessionGetModelMetadata(session_, &m)).empty()) return;
                char* c = nullptr;
                OrtStatus* s = g_api->ModelMetadataGetProducerName(m, memory, &c);
                r.producer = take(s, c);
                c = nullptr;
                s = g_api->ModelMetadataGetGraphName(m, memory, &c);
                r.graph = take(s, c);
                c = nullptr;
                s = g_api->ModelMetadataGetDescription(m, memory, &c);
                r.description = take(s, c);
                std::int64_t version = 0;
                if (text(g_api->ModelMetadataGetVersion(m, &version)).empty()) r.model_version = static_cast<double>(version);
                char** keys = nullptr;
                std::int64_t n = 0;
                if (text(g_api->ModelMetadataGetCustomMetadataMapKeys(m, memory, &keys, &n)).empty() && keys)
                {
                    for (std::int64_t i = 0; i < n; ++i)
                    {
                        c = nullptr;
                        s = g_api->ModelMetadataLookupCustomMetadataMap(m, memory, keys[i], &c);
                        std::string value = take(s, c);
                        r.metadata.emplace_back(keys[i], std::move(value));
                        (void)text(g_api->AllocatorFree(memory, keys[i]));
                    }
                    (void)text(g_api->AllocatorFree(memory, keys));
                }
                std::sort(r.metadata.begin(), r.metadata.end());
                g_api->ReleaseModelMetadata(m);
            }

            void count_nodes(std::int32_t& nodes, std::int32_t& accelerated)
            {
                const std::lock_guard<std::mutex> hold(log_.lock);
                // An accelerator melts all the steps it takes into one: then only what it said itself is the real number
                if (log_.total >= 0 && log_.other > 0) nodes = log_.total, accelerated = log_.taken;
                else nodes = log_.processor + log_.other, accelerated = log_.other;
            }

            RunReport run(const Work& w, ort::Brake& brake) override
            {
                RunReport r;
                OrtRunOptions* o = nullptr;
                std::string e = text(g_api->CreateRunOptions(&o));
                if (!e.empty()) return failed(e);
                (void)text(g_api->RunOptionsSetRunLogSeverityLevel(o, ORT_LOGGING_LEVEL_FATAL));
                std::vector<const char*> in, out;
                std::vector<OrtValue*> iv(w.inputs.size(), nullptr), ov(w.output_names.size(), nullptr);
                for (std::size_t k = 0; k < w.inputs.size() && e.empty(); ++k)
                {
                    const Tensor& t = *w.inputs[k];
                    in.push_back(w.input_names[k].c_str());
                    // ONNX Runtime never writes to an input
                    e = text(g_api->CreateTensorWithDataAsOrtValue(memory_, const_cast<std::uint8_t*>(t.bytes.data()), static_cast<std::size_t>(t.count) * type_size(t.type), t.shape.data(),
                                                                   t.shape.size(), static_cast<ONNXTensorElementDataType>(t.type), &iv[k]));
                }
                for (const std::string& n : w.output_names) out.push_back(n.c_str());
                bool stopped = false;
                if (e.empty())
                {
                    stopped = !brake.running(o, w.run);
                    if (!stopped)
                    {
                        const double start = platform::clock();
                        e = text(g_api->Run(session_, o, in.data(), iv.data(), iv.size(), out.data(), out.size(), ov.data()));
                        r.ms = platform::clock() - start;
                    }
                    (void)brake.running(nullptr, 0);
                }
                for (std::size_t k = 0; k < ov.size() && e.empty() && !stopped; ++k)
                {
                    Outcome trouble;
                    TensorPtr t = take(ov[k], trouble);
                    if (!t)
                    {
                        r.status = trouble.status;
                        r.error = "output \"" + w.output_names[k] + "\": " + trouble.why;
                        r.outputs.clear();
                        break;
                    }
                    r.outputs.push_back(std::move(t));
                }
                for (OrtValue* v : iv)
                    if (v) g_api->ReleaseValue(v);
                for (OrtValue* v : ov)
                    if (v) g_api->ReleaseValue(v);
                g_api->ReleaseRunOptions(o);
                if (stopped) r.status = Cancelled, r.error = "cancelled";
                else if (!e.empty()) return failed(e);
                return r;
            }

        private:
            static void read_shape(const OrtTensorTypeAndShapeInfo* t, ValueInfo& v)
            {
                ONNXTensorElementDataType e = ONNX_TENSOR_ELEMENT_DATA_TYPE_UNDEFINED;
                std::size_t rank = 0;
                (void)text(g_api->GetTensorElementType(t, &e));
                (void)text(g_api->GetDimensionsCount(t, &rank));
                v.type = type_size(static_cast<std::int32_t>(e)) ? static_cast<std::int32_t>(e) : static_cast<std::int32_t>(Unknown);
                v.shape.assign(rank, -1);
                std::vector<const char*> names(rank, nullptr);
                if (rank)
                {
                    (void)text(g_api->GetDimensions(t, v.shape.data(), rank));
                    (void)text(g_api->GetSymbolicDimensions(t, names.data(), rank));
                }
                for (std::size_t k = 0; k < rank; ++k)
                {
                    v.shape[k] = std::max<std::int64_t>(-1, v.shape[k]);
                    v.dimension_names.emplace_back(names[k] ? names[k] : "");
                }
            }

            static RunReport failed(const std::string& why)
            {
                RunReport r;
                r.status = RunFailed;
                r.error = why;
                return r;
            }

            static TensorPtr take(OrtValue* v, Outcome& o)
            {
                int is_tensor = 0;
                if (!v || !text(g_api->IsTensor(v, &is_tensor)).empty() || !is_tensor) return o(NotSupported, "not a tensor of numbers");
                OrtTensorTypeAndShapeInfo* info = nullptr;
                std::string e = text(g_api->GetTensorTypeAndShape(v, &info));
                if (!e.empty()) return o(RunFailed, e);
                std::size_t rank = 0;
                ONNXTensorElementDataType type = ONNX_TENSOR_ELEMENT_DATA_TYPE_UNDEFINED;
                e = text(g_api->GetDimensionsCount(info, &rank));
                Shape shape(rank, 0);
                if (e.empty() && rank) e = text(g_api->GetDimensions(info, shape.data(), rank));
                if (e.empty()) e = text(g_api->GetTensorElementType(info, &type));
                g_api->ReleaseTensorTypeAndShapeInfo(info);
                if (!e.empty()) return o(RunFailed, e);
                if (!type_size(static_cast<std::int32_t>(type))) return o(NotSupported, "not a tensor of numbers");
                TensorPtr t = make_tensor(static_cast<std::int32_t>(type), shape, o);
                if (!t) return t;
                void* data = nullptr;
                e = text(g_api->GetTensorMutableData(v, &data));
                if (!e.empty()) return o(RunFailed, e);
                if (t->count) std::memcpy(t->bytes.data(), data, static_cast<std::size_t>(t->count) * type_size(t->type));
                return t;
            }

            Log log_;
            OrtSession* session_ = nullptr;
            OrtMemoryInfo* memory_ = nullptr;
        };

        std::string first_line(const std::string& s) { return s.substr(0, s.find('\n')); }
    }

    // ---- brake --------------------------------------------------------------------------------------------------------------
    namespace ort
    {
        void Brake::stop_run(std::int32_t run)
        {
            const std::lock_guard<std::mutex> hold(lock_);
            if (run_options_ && run_ == run) (void)text(g_api->RunOptionsSetTerminate(run_options_));
        }
        void Brake::stop_all()
        {
            const std::lock_guard<std::mutex> hold(lock_);
            all_ = true;
            if (run_options_) (void)text(g_api->RunOptionsSetTerminate(run_options_));
            if (options_) (void)text(g_api->SessionOptionsSetLoadCancellationFlag(options_, true));
        }
        bool Brake::stopped()
        {
            const std::lock_guard<std::mutex> hold(lock_);
            return all_;
        }
        bool Brake::loading(OrtSessionOptions* o)
        {
            const std::lock_guard<std::mutex> hold(lock_);
            options_ = o;
            return !all_;
        }
        bool Brake::running(OrtRunOptions* o, std::int32_t run)
        {
            {
                const std::lock_guard<std::mutex> hold(lock_);
                run_options_ = o;
                run_ = run;
                if (all_) return false;
            }
            return !o || run == 0 || engine::wanted(run); // cancelled just before?
        }

        // ---- loading --------------------------------------------------------------------------------------------------------
        std::unique_ptr<Model> load(const Work& given, Brake& brake, LoadReport& r)
        {
            const double start = platform::clock();
            const auto no = [&](std::int32_t status, std::string why) {
                r = LoadReport();
                r.status = status;
                r.error = std::move(why);
                r.load_ms = platform::clock() - start;
                return std::unique_ptr<Model>();
            };
            std::string e = open_library();
            if (!e.empty()) return no(RuntimeMissing, e);

            Work w = given;
            std::string real;
            if (!w.source.bytes && !files::locate(w.source.path, real))
            {
                auto bytes = std::make_shared<std::string>();
                if (!files::read(w.source.path, *bytes)) return no(FileNotFound, w.source.path + " was not found, or can't be read");
                w.source.bytes = std::move(bytes);
            }
            const unsigned cores = std::max(1u, std::thread::hardware_concurrency());
            r.threads = w.options.threads > 0 ? w.options.threads : static_cast<std::int32_t>(std::min(4u, std::max(1u, cores / 2)));

            // which ones to try
            const Accelerator asked = w.options.accelerator;
            std::vector<Accelerator> list;
            std::string fallback;
            if (asked == Accelerator::Fastest)
            {
                for (Accelerator a : {Accelerator::CoreML, Accelerator::DirectML, Accelerator::NNAPI, Accelerator::WebGPU, Accelerator::XNNPACK})
                    if (platform::has(a)) list.push_back(a);
                list.push_back(Accelerator::Processor);
            }
            else if (asked == Accelerator::Processor) list.push_back(asked);
            else
            {
                const Accelerator a = asked == Accelerator::Hardware ? kHardware : asked;
                if (a != Accelerator::Processor && platform::has(a)) list.push_back(a);
                else fallback = a == Accelerator::Processor ? std::string("ONNX Runtime has no accelerator for this platform") : std::string(accelerator_name(a)) + " is not in this build of ONNX Runtime";
                if (w.options.allow_fallback) list.push_back(Accelerator::Processor);
            }

            std::unique_ptr<OrtModel> best;
            double best_ms = 0;
            for (const Accelerator a : list)
            {
                if (brake.stopped()) return no(Cancelled, "cancelled");
                if (best && asked != Accelerator::Fastest) break;
                auto m = std::make_unique<OrtModel>();
                LoadReport d;
                d.threads = r.threads;
                d.accelerator = a;
                e = m->open(w, real, a, d.threads, brake);
                const auto note = [&](const std::string& why) { fallback += (fallback.empty() ? "" : "; ") + std::string(accelerator_name(a)) + " " + why; };
                if (!e.empty())
                {
                    if (a == Accelerator::Processor) break; // a bad model
                    note("refused the model: " + first_line(e));
                    continue;
                }
                m->describe(d);
                m->count_nodes(d.nodes, d.accelerated);
                if (a != Accelerator::Processor && d.accelerated == 0)
                {
                    note("can run none of its " + std::to_string(d.nodes) + " steps");
                    continue;
                }

                // a run with zeros: the accelerators do their real work (and find their real problems) in the first one
                const bool is_static = engine::is_static(d.inputs, w.options);
                double ms = 0;
                Work zero;
                if ((w.options.warm_up || asked == Accelerator::Fastest || (a != Accelerator::Processor && is_static)) && engine::zeros(d.inputs, w.options, zero.inputs))
                {
                    for (const ValueInfo& v : d.inputs) zero.input_names.push_back(v.name);
                    for (const ValueInfo& v : d.outputs)
                        if (v.type != Unknown) zero.output_names.push_back(v.name);
                    if (!zero.output_names.empty())
                    {
                        RunReport t = m->run(zero, brake);
                        if (t.status == Ok) d.warm_up_ms = ms = t.ms;
                        if (t.status == Ok && asked == Accelerator::Fastest)
                            for (int i = 0; i < 3; ++i) // the best of the next ones counts
                            {
                                t = m->run(zero, brake);
                                if (t.status == Ok && (i == 0 || t.ms < ms)) ms = t.ms;
                            }
                        if (t.status != Ok && t.status != Cancelled && a != Accelerator::Processor && is_static)
                        {
                            note("failed in a test run: " + first_line(t.error));
                            continue;
                        }
                    }
                }
                if (a != Accelerator::Processor && asked != Accelerator::Fastest && d.accelerated < d.nodes)
                    note("runs " + std::to_string(d.accelerated) + " of " + std::to_string(d.nodes) + " steps, the processor the others");
                if (!best || ms < best_ms)
                {
                    best = std::move(m);
                    best_ms = ms;
                    r = std::move(d);
                }
            }
            if (brake.stopped()) return no(Cancelled, "cancelled");
            if (!best) return no(LoadFailed, e.empty() || fallback.empty() || (!list.empty() && list.back() == Accelerator::Processor) ? (e.empty() ? fallback : e) : fallback);
            r.fallback = fallback;
            r.load_ms = platform::clock() - start - r.warm_up_ms;
            return best;
        }
    }

    namespace platform
    {
        std::string start() { return open_library(); }
        std::string version()
        {
            (void)open_library();
            return g_version;
        }
        bool has(Accelerator a)
        {
            if (!open_library().empty()) return false;
            if (a == Accelerator::Processor || a == Accelerator::Fastest) return true;
            if (a == Accelerator::Hardware) return kHardware != Accelerator::Processor && has(kHardware);
            return accelerator_name(a) && std::find(g_providers.begin(), g_providers.end(), provider(a)) != g_providers.end();
        }
    }
}
