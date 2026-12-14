// GMONNX: one model in ONNX Runtime
#pragma once

#include "core/ox_engine.h"

#include <memory>
#include <mutex>

struct OrtSessionOptions;
struct OrtRunOptions;

namespace gox::ort
{
    // What another thread can interrupt: the loading of a model, or a run
    class Brake
    {
    public:
        void stop_run(std::int32_t run);
        void stop_all();
        bool stopped();

        bool loading(OrtSessionOptions* o); // null: done. false: don't start
        bool running(OrtRunOptions* o, std::int32_t run);

    private:
        std::mutex lock_;
        OrtSessionOptions* options_ = nullptr;
        OrtRunOptions* run_options_ = nullptr;
        std::int32_t run_ = 0;
        bool all_ = false;
    };

    class Model // for one thread
    {
    public:
        virtual ~Model() = default;
        virtual RunReport run(const Work& w, Brake& brake) = 0;
    };

    std::unique_ptr<Model> load(const Work& w, Brake& brake, LoadReport& report);
}
