// GMONNX: a thread for every model
#include "ox_ort.h"

#include <chrono>
#include <condition_variable>
#include <map>
#ifdef _WIN32
#include <thread>
#else
#include <pthread.h>
#endif

namespace gox::platform
{
    namespace
    {
        // std::thread, with a larger stack: Apple and Android give a thread 0.5 or 1 MB, and big models need more while they load
        class Thread
        {
        public:
            using Body = void (*)(void*);
#ifdef _WIN32
            bool start(Body body, void* with)
            {
                thread_ = std::thread([body, with] { body(with); });
                return true;
            }
            void join() { thread_.join(); }

        private:
            std::thread thread_;
#else
            bool start(Body body, void* with)
            {
                body_ = body;
                with_ = with;
                pthread_attr_t a;
                pthread_attr_init(&a);
                pthread_attr_setstacksize(&a, 8 * 1024 * 1024);
                started_ = pthread_create(&thread_, &a, &Thread::run, this) == 0;
                pthread_attr_destroy(&a);
                return started_;
            }
            void join()
            {
                if (started_) pthread_join(thread_, nullptr);
                started_ = false;
            }

        private:
            static void* run(void* self)
            {
                Thread& t = *static_cast<Thread*>(self);
                t.body_(t.with_);
                return nullptr;
            }
            pthread_t thread_{};
            Body body_ = nullptr;
            void* with_ = nullptr;
            bool started_ = false;
#endif
        };

        struct Worker
        {
            std::int32_t session = 0;
            ort::Brake brake;
            std::mutex lock;
            std::condition_variable news;
            bool work = false, closing = false, done = false;
            Thread thread;

            bool wait() // false: the session is gone
            {
                std::unique_lock<std::mutex> hold(lock);
                news.wait(hold, [this] { return work || closing; });
                work = false;
                return !closing;
            }
            bool over()
            {
                const std::lock_guard<std::mutex> hold(lock);
                return closing;
            }
            static void body(void* self)
            {
                Worker& w = *static_cast<Worker*>(self);
                {
                    std::unique_ptr<ort::Model> model;
                    Work job;
                    while (w.wait())
                        while (!w.over() && engine::next(w.session, job))
                        {
                            if (job.kind == Work::Kind::Load)
                            {
                                LoadReport r;
                                model = ort::load(job, w.brake, r);
                                job = Work(); // the bytes of the file
                                engine::loaded(w.session, std::move(r));
                            }
                            else if (job.kind == Work::Kind::Run)
                            {
                                RunReport r = model->run(job, w.brake);
                                const std::int32_t run = job.run;
                                job = Work(); // lets go of the inputs: the game can write to them without a copy
                                engine::finished(run, std::move(r));
                            }
                        }
                }
                const std::lock_guard<std::mutex> hold(w.lock);
                w.done = true;
            }
        };

        // Only the game's thread opens and closes. Never destroyed: a game can end while a thread still works, and joining it
        // while a DLL unloads hangs
        struct All
        {
            std::map<std::int32_t, std::unique_ptr<Worker>> open;
            std::vector<std::unique_ptr<Worker>> closed;
        };
        All& all()
        {
            static All* a = new All;
            return *a;
        }

        void sweep()
        {
            std::vector<std::unique_ptr<Worker>>& c = all().closed;
            for (std::size_t i = 0; i < c.size();)
            {
                bool done = false;
                {
                    const std::lock_guard<std::mutex> hold(c[i]->lock);
                    done = c[i]->done;
                }
                if (done)
                {
                    c[i]->thread.join();
                    c.erase(c.begin() + static_cast<std::ptrdiff_t>(i));
                }
                else ++i;
            }
        }
    }

    void open(std::int32_t session)
    {
        sweep();
        auto w = std::make_unique<Worker>();
        w->session = session;
        Worker* raw = w.get();
        all().open[session] = std::move(w);
        if (!raw->thread.start(&Worker::body, raw))
        {
            LoadReport r;
            r.status = OutOfMemory;
            r.error = "the system gives no more threads";
            raw->done = true;
            Work nothing;
            (void)engine::next(session, nothing); // takes the job away
            engine::loaded(session, std::move(r));
        }
    }

    void wake(std::int32_t session)
    {
        const auto i = all().open.find(session);
        if (i == all().open.end()) return;
        {
            const std::lock_guard<std::mutex> hold(i->second->lock);
            i->second->work = true;
        }
        i->second->news.notify_one();
    }

    void stop(std::int32_t session, std::int32_t run)
    {
        const auto i = all().open.find(session);
        if (i != all().open.end()) i->second->brake.stop_run(run);
    }

    void close(std::int32_t session)
    {
        const auto i = all().open.find(session);
        if (i == all().open.end()) return;
        Worker& w = *i->second;
        {
            const std::lock_guard<std::mutex> hold(w.lock);
            w.closing = true;
        }
        w.brake.stop_all();
        w.news.notify_one();
        all().closed.push_back(std::move(i->second));
        all().open.erase(i);
        sweep();
    }

    void finish()
    {
        for (auto& w : all().closed) w->thread.join();
        all().closed.clear();
    }

    double clock()
    {
        using namespace std::chrono;
        return duration<double, std::milli>(steady_clock::now().time_since_epoch()).count();
    }
}
