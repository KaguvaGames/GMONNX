// GMONNX: sessions and runs. Keeps the books: what is loaded, what waits, what was cancelled. A platform does the work:
// native (src/native): a thread per session and ONNX Runtime's C API; HTML5 (src/web): JavaScript and onnxruntime-web.
//
//   game  -> session_load / run / ...   -> platform::wake(session)
//   platform: next(session, work) -> does it -> loaded(...) or finished(...), until next() says there is nothing
#pragma once

#include "ox_tensor.h"

#include <functional>
#include <utility>

namespace gox
{
    enum class Accelerator : std::int32_t { Processor = 0, Hardware = 1, Fastest = 2, CoreML = 10, DirectML = 11, NNAPI = 12, XNNPACK = 13, WebGPU = 14 };
    const char* accelerator_name(Accelerator a); // null: there is no such one

    struct SessionOptions
    {
        Accelerator accelerator = Accelerator::Processor;
        bool allow_fallback = true, warm_up = false;
        std::int32_t threads = 0; // 0: the platform chooses
        std::vector<std::string> dimension_names;
        std::vector<std::int64_t> dimension_values;
    };

    struct ValueInfo // an input or output of a model
    {
        std::string name;
        std::int32_t type = Unknown;
        Shape shape; // -1: free
        std::vector<std::string> dimension_names;
    };

    struct Source // of a model
    {
        std::string path;
        std::shared_ptr<std::string> bytes; // instead of the path
    };

    struct LoadReport
    {
        std::int32_t status = Ok;
        std::string error;
        std::vector<ValueInfo> inputs, outputs;
        Accelerator accelerator = Accelerator::Processor;
        std::string fallback;
        std::int32_t nodes = -1, accelerated = -1, threads = 1;
        double load_ms = 0, warm_up_ms = 0, model_version = 0;
        std::string producer, graph, description;
        std::vector<std::pair<std::string, std::string>> metadata;
    };

    struct Work
    {
        enum class Kind { Nothing, Load, Run } kind = Kind::Nothing;
        // Load
        Source source;
        SessionOptions options;
        // Run
        std::int32_t run = 0;
        std::vector<TensorPtr> inputs;
        std::vector<std::string> input_names, output_names;
    };

    struct RunReport
    {
        std::int32_t status = Ok;
        std::string error;
        std::vector<TensorPtr> outputs;
        double ms = 0;
    };

    struct SessionInfo
    {
        std::int32_t session = 0;
        bool ready = false;
        LoadReport report; // status NotReady while it loads
    };

    struct RunResult // for the callback
    {
        std::int32_t run = 0, session = 0, status = Ok;
        std::string error;
        std::vector<std::int32_t> outputs;
        std::vector<std::string> output_names;
        double wait_ms = 0, run_ms = 0;
    };

    struct SessionStats
    {
        std::int32_t waiting = 0;
        double runs = 0, failed = 0, last = 0, total = 0, best = 0, worst = 0;
    };

    struct RunOptions
    {
        std::vector<std::string> input_names, output_names;
        std::vector<std::int32_t> output_tensors;
    };

    using SessionCallback = std::function<void(const SessionInfo&)>;
    using RunCallback = std::function<void(const RunResult&)>;

    namespace engine
    {
        // ---- the game. The functions return a number > 0 or a Status -----------------------------------------------------
        std::int32_t session_load(Source source, SessionOptions options, SessionCallback done);
        std::int32_t session_free(std::int32_t session);
        bool session_info(std::int32_t session, SessionInfo& out);
        bool session_stats(std::int32_t session, SessionStats& out);
        std::int32_t run(std::int32_t session, const std::vector<std::int32_t>& inputs, RunOptions options, RunCallback done);
        std::int32_t run_cancel(std::int32_t run);
        std::int32_t session_cancel(std::int32_t session);
        bool run_is_active(std::int32_t run);
        std::int32_t session_count();
        std::int32_t active_runs();
        void shutdown(); // cancels, frees, waits for the platform

        // ---- the platform. Any thread ------------------------------------------------------------------------------------
        bool next(std::int32_t session, Work& out); // false: nothing to do, or the session is gone
        bool wanted(std::int32_t run);              // false: it was cancelled
        void loaded(std::int32_t session, LoadReport report);
        void finished(std::int32_t run, RunReport report);
        void fell_back(std::int32_t session, std::string why); // the accelerator stopped working, the processor goes on

        // What the model wants against what it gets. "" when all is well
        std::string check_input(const ValueInfo& want, const Tensor& have, std::int32_t& status);
        // Zeros in the shape of the inputs, with the free sizes fixed by the options or 1. false: can't be made
        bool zeros(const std::vector<ValueInfo>& inputs, const SessionOptions& options, std::vector<TensorPtr>& out);
        bool is_static(const std::vector<ValueInfo>& inputs, const SessionOptions& options);
    }

    namespace platform
    {
        void open(std::int32_t session);  // it exists: get ready to work for it
        void wake(std::int32_t session);  // next() has something new
        void stop(std::int32_t session, std::int32_t run); // the result of this run isn't wanted any more
        void close(std::int32_t session); // it is gone: free its model. May return before that is done
        void finish();                    // after close() of all sessions: waits until everything is freed
        double clock();                   // milliseconds

        // ---- the runtime -------------------------------------------------------------------------------------------------
        std::string start(); // "", or why it can't be used
        std::string version();
        bool has(Accelerator a);
    }
}
