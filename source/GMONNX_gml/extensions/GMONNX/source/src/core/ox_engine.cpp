#include "ox_engine.h"

#include <algorithm>
#include <deque>
#include <map>
#include <mutex>

namespace gox
{
    const char* accelerator_name(Accelerator a)
    {
        switch (a)
        {
        case Accelerator::Processor: return "Processor";
        case Accelerator::Hardware: return "Hardware";
        case Accelerator::Fastest: return "Fastest";
        case Accelerator::CoreML: return "Core ML";
        case Accelerator::DirectML: return "DirectML";
        case Accelerator::NNAPI: return "NNAPI";
        case Accelerator::XNNPACK: return "XNNPACK";
        case Accelerator::WebGPU: return "WebGPU";
        }
        return nullptr;
    }
}

namespace gox::engine
{
    namespace
    {
        struct Session
        {
            bool taken = false; // the platform has the model's source
            Source source;
            SessionOptions options;
            SessionInfo info;
            SessionCallback done;
            std::deque<std::int32_t> line; // runs that wait
            SessionStats stats;
        };
        struct Run
        {
            std::int32_t session = 0;
            std::vector<TensorPtr> inputs;
            RunOptions options;
            RunCallback done;
            double asked = 0, started = 0;
            bool working = false;
        };
        // Never destroyed: a thread may still use it while the game ends
        struct Books
        {
            std::mutex lock;
            std::map<std::int32_t, Session> sessions;
            std::map<std::int32_t, Run> runs;
            std::int32_t last_session = 0, last_run = 0;
        };
        Books& books()
        {
            static Books* b = new Books;
            return *b;
        }
        using Hold = std::unique_lock<std::mutex>;

        std::int32_t next_number(std::int32_t& last)
        {
            last = last == 0x7FFFFFFF ? 1 : last + 1;
            return last;
        }

        struct Ended // a callback to call when the lock is open again
        {
            RunCallback done;
            RunResult result;
        };
        void tell(std::vector<Ended>& list)
        {
            for (Ended& e : list)
                if (e.done) e.done(e.result);
            list.clear();
        }

        // Takes a run out of the books. The lock is held
        Ended end_run(Books& b, std::map<std::int32_t, Run>::iterator i, std::int32_t status, std::string why)
        {
            Run& r = i->second;
            Ended e;
            e.done = std::move(r.done);
            e.result.run = i->first;
            e.result.session = r.session;
            e.result.status = status;
            e.result.error = std::move(why);
            const double now = platform::clock();
            e.result.wait_ms = (r.working ? r.started : now) - r.asked;
            const auto s = b.sessions.find(r.session);
            if (s != b.sessions.end())
            {
                std::deque<std::int32_t>& line = s->second.line;
                line.erase(std::remove(line.begin(), line.end(), i->first), line.end());
                if (status != Ok && status != Cancelled) s->second.stats.failed += 1;
            }
            b.runs.erase(i);
            return e;
        }

        // Ends every run of a session. Gives the one the platform works on now, or 0
        std::int32_t end_all(Books& b, std::int32_t session, std::int32_t status, const std::string& why, std::vector<Ended>& out)
        {
            std::int32_t working = 0;
            for (auto i = b.runs.begin(); i != b.runs.end();)
            {
                const auto r = i++;
                if (r->second.session != session) continue;
                if (r->second.working) working = r->first;
                out.push_back(end_run(b, r, status, why));
            }
            return working;
        }
    }

    // ---- the game -----------------------------------------------------------------------------------------------------------
    std::int32_t session_load(Source source, SessionOptions options, SessionCallback done)
    {
        if (!accelerator_name(options.accelerator)) return fail(InvalidArgument, "accelerator must be an OnnxAccelerator");
        if (options.dimension_names.size() != options.dimension_values.size()) return fail(InvalidArgument, "dimension_names and dimension_values must have the same length");
        for (std::int64_t v : options.dimension_values)
            if (v < 1) return fail(InvalidArgument, "dimension_values must be 1 or more");
        Books& b = books();
        std::int32_t id = 0;
        {
            const Hold hold(b.lock);
            id = next_number(b.last_session);
            Session& s = b.sessions[id];
            s.source = std::move(source);
            s.options = std::move(options);
            s.done = std::move(done);
            s.info.session = id;
            s.info.report.status = NotReady;
            s.info.report.accelerator = s.options.accelerator;
        }
        platform::open(id);
        platform::wake(id);
        return id;
    }

    std::int32_t session_free(std::int32_t session)
    {
        Books& b = books();
        std::vector<Ended> ended;
        std::int32_t working = 0;
        SessionCallback done;
        SessionInfo info;
        {
            const Hold hold(b.lock);
            const auto s = b.sessions.find(session);
            if (s == b.sessions.end()) return fail(InvalidHandle, "there is no session " + std::to_string(session));
            working = end_all(b, session, Cancelled, "the session was freed", ended);
            if (s->second.info.report.status == NotReady) // the one that loads it waits for an answer too
            {
                done = std::move(s->second.done);
                info = s->second.info;
                info.report.status = Cancelled;
                info.report.error = "the session was freed";
            }
            b.sessions.erase(s);
        }
        if (working) platform::stop(session, working);
        platform::close(session);
        if (done) done(info);
        tell(ended);
        return Ok;
    }

    bool session_info(std::int32_t session, SessionInfo& out)
    {
        Books& b = books();
        const Hold hold(b.lock);
        const auto s = b.sessions.find(session);
        if (s == b.sessions.end()) return false;
        out = s->second.info;
        return true;
    }

    bool session_stats(std::int32_t session, SessionStats& out)
    {
        Books& b = books();
        const Hold hold(b.lock);
        const auto s = b.sessions.find(session);
        if (s == b.sessions.end()) return false;
        out = s->second.stats;
        for (const auto& r : b.runs) out.waiting += r.second.session == session;
        return true;
    }

    std::int32_t run(std::int32_t session, const std::vector<std::int32_t>& inputs, RunOptions options, RunCallback done)
    {
        if (!options.input_names.empty() && options.input_names.size() != inputs.size())
            return fail(InvalidArgument, std::to_string(inputs.size()) + " tensors, but " + std::to_string(options.input_names.size()) + " input_names");
        if (!options.output_names.empty() && options.output_tensors.size() > options.output_names.size()) return fail(InvalidArgument, "more output_tensors than output_names");
        Run r;
        r.session = session;
        for (std::int32_t id : inputs)
        {
            r.inputs.push_back(tensors::get(id));
            if (!r.inputs.back()) return fail(InvalidHandle, "there is no tensor " + std::to_string(id));
        }
        for (std::int32_t id : options.output_tensors)
            if (id != 0 && !tensors::get(id)) return fail(InvalidHandle, "there is no tensor " + std::to_string(id) + " (output_tensors)");
        r.options = std::move(options);
        r.done = std::move(done);
        r.asked = platform::clock();
        Books& b = books();
        std::int32_t id = 0;
        {
            const Hold hold(b.lock);
            const auto s = b.sessions.find(session);
            if (s == b.sessions.end()) return fail(InvalidHandle, "there is no session " + std::to_string(session));
            id = next_number(b.last_run);
            b.runs[id] = std::move(r);
            s->second.line.push_back(id);
        }
        platform::wake(session);
        return id;
    }

    std::int32_t run_cancel(std::int32_t run)
    {
        Books& b = books();
        std::vector<Ended> ended;
        std::int32_t session = 0;
        bool working = false;
        {
            const Hold hold(b.lock);
            const auto r = b.runs.find(run);
            if (r == b.runs.end()) return fail(InvalidHandle, "there is no run " + std::to_string(run) + " that waits or works");
            session = r->second.session;
            working = r->second.working;
            ended.push_back(end_run(b, r, Cancelled, "cancelled"));
        }
        if (working) platform::stop(session, run);
        tell(ended);
        return Ok;
    }

    std::int32_t session_cancel(std::int32_t session)
    {
        Books& b = books();
        std::vector<Ended> ended;
        std::int32_t working = 0;
        {
            const Hold hold(b.lock);
            if (!b.sessions.count(session)) return fail(InvalidHandle, "there is no session " + std::to_string(session));
            working = end_all(b, session, Cancelled, "cancelled", ended);
        }
        if (working) platform::stop(session, working);
        tell(ended);
        return Ok;
    }

    bool run_is_active(std::int32_t run) { return wanted(run); }

    std::int32_t session_count()
    {
        Books& b = books();
        const Hold hold(b.lock);
        return static_cast<std::int32_t>(b.sessions.size());
    }

    std::int32_t active_runs()
    {
        Books& b = books();
        const Hold hold(b.lock);
        return static_cast<std::int32_t>(b.runs.size());
    }

    void shutdown()
    {
        Books& b = books();
        std::vector<std::int32_t> all;
        {
            const Hold hold(b.lock);
            for (const auto& s : b.sessions) all.push_back(s.first);
        }
        for (std::int32_t s : all) (void)session_free(s);
        platform::finish();
        tensors::clear();
    }

    // ---- the platform ------------------------------------------------------------------------------------------------------
    std::string check_input(const ValueInfo& want, const Tensor& have, std::int32_t& status)
    {
        const std::string who = "input \"" + want.name + "\" ";
        if (want.type != have.type)
        {
            status = TypeMismatch;
            return who + (want.type == Unknown ? std::string("is not a tensor of numbers") : std::string("wants ") + type_name(want.type) + ", the tensor is " + type_name(have.type));
        }
        bool good = want.shape.size() == have.shape.size();
        for (std::size_t i = 0; good && i < want.shape.size(); ++i) good = want.shape[i] < 0 || want.shape[i] == have.shape[i];
        if (good) return "";
        status = ShapeMismatch;
        return who + "wants the shape " + shape_text(want.shape) + ", the tensor has " + shape_text(have.shape);
    }

    namespace
    {
        std::int64_t fixed(const ValueInfo& v, std::size_t i, const SessionOptions& o)
        {
            if (v.shape[i] >= 0) return v.shape[i];
            if (i < v.dimension_names.size() && !v.dimension_names[i].empty())
                for (std::size_t k = 0; k < o.dimension_names.size(); ++k)
                    if (o.dimension_names[k] == v.dimension_names[i]) return o.dimension_values[k];
            return -1;
        }
    }

    bool zeros(const std::vector<ValueInfo>& inputs, const SessionOptions& options, std::vector<TensorPtr>& out)
    {
        out.clear();
        for (const ValueInfo& v : inputs)
        {
            Shape s = v.shape;
            for (std::size_t i = 0; i < s.size(); ++i)
                if (s[i] < 0) s[i] = std::max<std::int64_t>(1, fixed(v, i, options));
            Outcome o;
            TensorPtr t = make_tensor(v.type, s, o);
            if (!t) return false;
            clear(*t);
            out.push_back(std::move(t));
        }
        return true;
    }

    bool is_static(const std::vector<ValueInfo>& inputs, const SessionOptions& options)
    {
        for (const ValueInfo& v : inputs)
            for (std::size_t i = 0; i < v.shape.size(); ++i)
                if (fixed(v, i, options) < 0) return false;
        return true;
    }

    bool next(std::int32_t session, Work& out)
    {
        Books& b = books();
        std::vector<Ended> ended;
        bool found = false;
        {
            const Hold hold(b.lock);
            const auto at = b.sessions.find(session);
            if (at == b.sessions.end()) return false;
            Session& s = at->second;
            if (!s.taken)
            {
                s.taken = true;
                out = Work();
                out.kind = Work::Kind::Load;
                out.source = std::move(s.source);
                out.options = s.options;
                return true;
            }
            const LoadReport& model = s.info.report;
            if (model.status == NotReady) return false;
            while (!found && !s.line.empty())
            {
                const auto r = b.runs.find(s.line.front());
                s.line.pop_front();
                if (r == b.runs.end()) continue;
                Run& run = r->second;
                std::int32_t status = Ok;
                std::string why;
                if (model.status != Ok) status = model.status, why = "the model did not load: " + model.error;
                std::vector<std::string>& in = run.options.input_names;
                std::vector<std::string>& names = run.options.output_names;
                if (status == Ok && in.empty())
                {
                    if (run.inputs.size() != model.inputs.size())
                        status = InvalidArgument, why = "the model has " + std::to_string(model.inputs.size()) + " inputs, and got " + std::to_string(run.inputs.size()) + " tensors";
                    else
                        for (const ValueInfo& v : model.inputs) in.push_back(v.name);
                }
                for (std::size_t i = 0; status == Ok && i < in.size(); ++i)
                {
                    const auto v = std::find_if(model.inputs.begin(), model.inputs.end(), [&](const ValueInfo& x) { return x.name == in[i]; });
                    if (v == model.inputs.end()) status = InvalidArgument, why = "the model has no input \"" + in[i] + "\"";
                    else why = check_input(*v, *run.inputs[i], status);
                }
                if (status == Ok && names.empty())
                {
                    for (const ValueInfo& v : model.outputs)
                        if (v.type != Unknown) names.push_back(v.name);
                    if (names.empty()) status = NotSupported, why = "the model has no output that is a tensor of numbers";
                }
                for (std::size_t i = 0; status == Ok && i < names.size(); ++i)
                {
                    const auto v = std::find_if(model.outputs.begin(), model.outputs.end(), [&](const ValueInfo& x) { return x.name == names[i]; });
                    if (v == model.outputs.end()) status = InvalidArgument, why = "the model has no output \"" + names[i] + "\"";
                    else if (v->type == Unknown) status = NotSupported, why = "output \"" + names[i] + "\" is not a tensor of numbers";
                }
                if (status == Ok && run.options.output_tensors.size() > names.size()) status = InvalidArgument, why = "more output_tensors than outputs";
                if (status != Ok)
                {
                    ended.push_back(end_run(b, r, status, std::move(why)));
                    continue;
                }
                run.working = true;
                run.started = platform::clock();
                out = Work();
                out.kind = Work::Kind::Run;
                out.run = r->first;
                out.inputs = std::move(run.inputs);
                out.input_names = in;
                out.output_names = names;
                found = true;
            }
        }
        tell(ended);
        return found;
    }

    bool wanted(std::int32_t run)
    {
        Books& b = books();
        const Hold hold(b.lock);
        return b.runs.count(run) > 0;
    }

    void loaded(std::int32_t session, LoadReport report)
    {
        Books& b = books();
        SessionCallback done;
        SessionInfo info;
        {
            const Hold hold(b.lock);
            const auto s = b.sessions.find(session);
            if (s == b.sessions.end()) return;
            s->second.info.ready = report.status == Ok;
            s->second.info.report = std::move(report);
            done = std::move(s->second.done);
            if (done) info = s->second.info;
        }
        if (done) done(info);
    }

    void fell_back(std::int32_t session, std::string why)
    {
        Books& b = books();
        const Hold hold(b.lock);
        const auto s = b.sessions.find(session);
        if (s == b.sessions.end()) return;
        s->second.info.report.accelerator = Accelerator::Processor;
        s->second.info.report.fallback = std::move(why);
    }

    void finished(std::int32_t run, RunReport report)
    {
        Books& b = books();
        std::vector<Ended> ended;
        {
            const Hold hold(b.lock);
            const auto r = b.runs.find(run);
            if (r == b.runs.end()) return; // cancelled
            const RunOptions options = std::move(r->second.options);
            const auto s = b.sessions.find(r->second.session);
            if (s != b.sessions.end() && report.status == Ok)
            {
                SessionStats& t = s->second.stats;
                t.best = t.runs == 0 ? report.ms : std::min(t.best, report.ms);
                t.worst = std::max(t.worst, report.ms);
                t.last = report.ms;
                t.total += report.ms;
                t.runs += 1;
            }
            Ended e = end_run(b, r, report.status, std::move(report.error));
            e.result.run_ms = report.ms;
            if (report.status == Ok)
            {
                e.result.output_names = options.output_names;
                for (std::size_t i = 0; i < report.outputs.size(); ++i)
                {
                    const std::int32_t to = i < options.output_tensors.size() ? options.output_tensors[i] : 0;
                    if (to == 0) e.result.outputs.push_back(tensors::add(std::move(report.outputs[i])));
                    else e.result.outputs.push_back(tensors::replace(to, std::move(report.outputs[i])) ? to : 0); // 0: freed meanwhile
                }
            }
            ended.push_back(std::move(e));
        }
        tell(ended);
    }
}
