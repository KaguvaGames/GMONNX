#include "ox_audio.h"

#include <algorithm>
#include <cmath>
#include <complex>
#include <cstring>
#include <numeric>

namespace gox::audio
{
    namespace
    {
        constexpr double kPi = 3.14159265358979323846;

        // All channels mixed, -1 to 1. type I32 with 3 bytes: 24-bit samples
        std::vector<float> mix(const std::uint8_t* p, std::size_t size, std::int32_t type, std::size_t bytes, std::size_t channels)
        {
            std::vector<float> out(size / (bytes * channels));
            for (float& o : out)
            {
                double sum = 0;
                for (std::size_t c = 0; c < channels; ++c, p += bytes)
                {
                    if (bytes == 3) sum += static_cast<double>(static_cast<std::int32_t>(static_cast<std::uint32_t>(p[0]) << 8 | static_cast<std::uint32_t>(p[1]) << 16 | static_cast<std::uint32_t>(p[2]) << 24)) / 2147483648.0;
                    else
                    {
                        double v = 0;
                        convert(p, type, &v, F64, 1);
                        sum += type == U8 ? (v - 128) / 128 : type == I16 ? v / 32768 : type == I32 ? v / 2147483648.0 : v;
                    }
                }
                o = static_cast<float>(sum / static_cast<double>(channels));
            }
            return out;
        }

        TensorPtr finish(std::vector<float> v, const Options& a, Outcome& o)
        {
            if (a.target > 0 && a.target != a.rate) v = resample(v, a.rate, a.target);
            if (a.normalize)
            {
                float peak = 0;
                for (float x : v) peak = std::max(peak, std::fabs(x));
                if (peak > 0)
                    for (float& x : v) x /= peak;
            }
            const std::int64_t n = a.length > 0 ? a.length : static_cast<std::int64_t>(v.size());
            TensorPtr t = make_tensor(F32, a.flat ? Shape{n} : Shape{1, n}, o);
            if (!t) return t;
            const std::size_t have = std::min(v.size(), static_cast<std::size_t>(n));
            clear(*t);
            if (have) std::memcpy(t->bytes.data(), v.data(), have * sizeof(float));
            return t;
        }

        std::uint32_t u32(const std::uint8_t* p) { return p[0] | static_cast<std::uint32_t>(p[1]) << 8 | static_cast<std::uint32_t>(p[2]) << 16 | static_cast<std::uint32_t>(p[3]) << 24; }
        std::uint32_t u16(const std::uint8_t* p) { return p[0] | static_cast<std::uint32_t>(p[1]) << 8; }
    }

    TensorPtr from_samples(const std::uint8_t* data, std::size_t size, const Options& a, Outcome& o)
    {
        if (a.type != U8 && a.type != I16 && a.type != I32 && a.type != F32) return o(InvalidArgument, "sample_type must be Uint8, Int16, Int32 or Float32");
        if (a.channels < 1 || a.channels > 8) return o(InvalidArgument, "channels must be 1 to 8");
        if (a.rate < 100 || a.rate > 768000 || a.target < 0 || a.target > 768000 || (a.target > 0 && a.target < 100)) return o(InvalidArgument, "a sound has 100 to 768000 samples per second");
        return finish(mix(data, size, a.type, type_size(a.type), static_cast<std::size_t>(a.channels)), a, o);
    }

    TensorPtr from_wav(const std::uint8_t* d, std::size_t size, Options a, Outcome& o)
    {
        const auto no = [&](const char* why) { return o(LoadFailed, std::string("not a .wav file that can be read: ") + why); };
        if (size < 12 || std::memcmp(d, "RIFF", 4) != 0 || std::memcmp(d + 8, "WAVE", 4) != 0) return no("it doesn't start with RIFF and WAVE");
        std::uint32_t format = 0, bits = 0;
        for (std::size_t i = 12; i + 8 <= size;)
        {
            const std::uint8_t* p = d + i + 8;
            const std::size_t left = size - i - 8, n = std::min<std::size_t>(u32(d + i + 4), left);
            if (std::memcmp(d + i, "fmt ", 4) == 0 && n >= 16)
            {
                format = u16(p);
                a.channels = static_cast<std::int32_t>(u16(p + 2));
                a.rate = static_cast<std::int32_t>(std::min(u32(p + 4), 0x7FFFFFFFu));
                bits = u16(p + 14);
                if (format == 0xFFFE && n >= 26) format = u16(p + 24); // WAVE_FORMAT_EXTENSIBLE
            }
            else if (std::memcmp(d + i, "data", 4) == 0)
            {
                if (!format) return no("it has no format");
                if (a.channels < 1 || a.channels > 32 || a.rate < 100 || a.rate > 768000) return no("channels or sample rate");
                if (format == 1 && bits == 8) a.type = U8;
                else if (format == 1 && bits == 16) a.type = I16;
                else if (format == 1 && (bits == 24 || bits == 32)) a.type = I32;
                else if (format == 3 && bits == 32) a.type = F32;
                else if (format == 3 && bits == 64) a.type = F64;
                else return no("only plain PCM and float samples are supported, not compressed ones");
                if (a.target != 0 && (a.target < 100 || a.target > 768000)) return o(InvalidArgument, "target_rate must be 100 to 768000");
                return finish(mix(p, n, a.type, bits / 8, static_cast<std::size_t>(a.channels)), a, o);
            }
            i += 8 + n + (n & 1);
        }
        return no("it has no samples");
    }

    std::vector<float> resample(const std::vector<float>& in, std::int32_t from, std::int32_t to)
    {
        if (from == to || in.empty()) return in;
        const std::int32_t g = std::gcd(from, to);
        const std::int64_t a = from / g, b = to / g;
        constexpr double kWidth = 6;
        const double base = static_cast<double>(std::min(a, b)) * 0.99;
        const std::int64_t width = static_cast<std::int64_t>(std::ceil(kWidth * static_cast<double>(a) / base));
        // out[n] lies at in[n * a / b]: the same weights come back every b samples
        const std::size_t taps = static_cast<std::size_t>(2 * width + 1);
        std::vector<float> w;
        const bool table = b <= 4096;
        if (table) w.resize(static_cast<std::size_t>(b) * taps);
        const auto fill = [&](std::int64_t phase, float* to_w) {
            const double middle = static_cast<double>((phase * a) % b) / static_cast<double>(b);
            for (std::size_t k = 0; k < taps; ++k)
            {
                const double t = (static_cast<double>(static_cast<std::int64_t>(k) - width) - middle) / static_cast<double>(a) * base;
                if (std::fabs(t) >= kWidth)
                {
                    to_w[k] = 0;
                    continue;
                }
                const double c = std::cos(t * kPi / kWidth / 2), s = t == 0 ? 1 : std::sin(kPi * t) / (kPi * t);
                to_w[k] = static_cast<float>(s * c * c * base / static_cast<double>(a));
            }
        };
        if (table)
            for (std::int64_t i = 0; i < b; ++i) fill(i, &w[static_cast<std::size_t>(i) * taps]);
        else w.resize(taps);
        const std::int64_t size = static_cast<std::int64_t>(in.size()), n = (b * size + a - 1) / a;
        std::vector<float> out(static_cast<std::size_t>(n));
        for (std::int64_t i = 0; i < n; ++i)
        {
            const std::int64_t phase = i % b, first = i * a / b - width;
            if (!table) fill(phase, w.data());
            const float* f = table ? &w[static_cast<std::size_t>(phase) * taps] : w.data();
            const std::int64_t k0 = std::max<std::int64_t>(0, -first), k1 = std::min<std::int64_t>(static_cast<std::int64_t>(taps), size - first);
            float v = 0;
            for (std::int64_t k = k0; k < k1; ++k) v += f[k] * in[static_cast<std::size_t>(first + k)];
            out[static_cast<std::size_t>(i)] = v;
        }
        return out;
    }

    // ---- mel spectrogram -----------------------------------------------------------------------------------------------------
    namespace
    {
        // The power or size of the lower half of the spectrum of real numbers
        class Spectrum
        {
        public:
            explicit Spectrum(std::size_t n) : n_(n), fast_((n & (n - 1)) == 0), turn_(n), work_(n)
            {
                for (std::size_t i = 0; i < n; ++i) turn_[i] = std::polar(1.0, -2 * kPi * static_cast<double>(i) / static_cast<double>(n));
            }
            void run(const std::vector<double>& in, std::vector<double>& power)
            {
                const std::size_t half = n_ / 2 + 1;
                if (!fast_) // any other size, by definition
                {
                    for (std::size_t k = 0; k < half; ++k)
                    {
                        std::complex<double> s = 0;
                        for (std::size_t i = 0, at = 0; i < n_; ++i)
                        {
                            s += in[i] * turn_[at];
                            at += k;
                            if (at >= n_) at -= n_;
                        }
                        power[k] = std::norm(s);
                    }
                    return;
                }
                for (std::size_t i = 0, j = 0; i < n_; ++i)
                {
                    work_[j] = in[i];
                    std::size_t bit = n_ >> 1;
                    for (; bit && (j & bit); bit >>= 1) j ^= bit;
                    j |= bit;
                }
                for (std::size_t len = 2; len <= n_; len <<= 1)
                    for (std::size_t i = 0; i < n_; i += len)
                        for (std::size_t k = 0; k < len / 2; ++k)
                        {
                            const std::complex<double> a = work_[i + k], b = work_[i + k + len / 2] * turn_[k * (n_ / len)];
                            work_[i + k] = a + b;
                            work_[i + k + len / 2] = a - b;
                        }
                for (std::size_t k = 0; k < half; ++k) power[k] = std::norm(work_[k]);
            }

        private:
            std::size_t n_;
            bool fast_;
            std::vector<std::complex<double>> turn_, work_;
        };

        double to_mel(double hz, bool slaney)
        {
            if (!slaney) return 2595 * std::log10(1 + hz / 700);
            return hz < 1000 ? hz * 3 / 200 : 15 + std::log(hz / 1000) / (std::log(6.4) / 27);
        }
        double to_hz(double mel, bool slaney)
        {
            if (!slaney) return 700 * (std::pow(10, mel / 2595) - 1);
            return mel < 15 ? mel * 200 / 3 : 1000 * std::exp((mel - 15) * (std::log(6.4) / 27));
        }
    }

    TensorPtr mel(const Tensor& sound, const MelOptions& m, Outcome& o)
    {
        std::int64_t n = sound.count;
        for (std::size_t i = 0; i + 1 < sound.shape.size(); ++i)
            if (sound.shape[i] != 1) return o(ShapeMismatch, "the sound must be [samples] or [1, samples], not " + shape_text(sound.shape));
        const double high = m.high > 0 ? m.high : m.rate / 2.0;
        const std::int64_t window = m.window > 0 ? m.window : m.fft;
        if (m.fft < 16 || m.fft > 16384 || (m.fft & 1) || window < 2 || window > m.fft || m.hop < 1 || m.mels < 1 || m.mels > 512 || m.rate < 100)
            return o(InvalidArgument, "fft_size must be even, 16 to 16384, window_size not more than that, hop_size 1 or more, mel_count 1 to 512");
        if (!(m.low >= 0) || !(high > m.low) || high > m.rate / 2.0 + 0.5 || (m.power != 1 && m.power != 2) || !(m.floor > 0 || m.log == Log::None) || m.mfcc < 0 || m.mfcc > m.mels)
            return o(InvalidArgument, "low_hz must be under high_hz and half the sample rate, power 1 or 2, log_floor more than 0, mfcc_count not more than mel_count");
        const std::int64_t pad = m.center ? m.fft / 2 : 0, frames = n + 2 * pad < m.fft || n == 0 ? 0 : 1 + (n + 2 * pad - m.fft) / m.hop;
        if (frames == 0) return o(ShapeMismatch, "the sound is shorter than fft_size");
        if (m.center && n < 2) return o(ShapeMismatch, "the sound has only one sample");

        Outcome trouble;
        const TensorPtr samples = sound.type == F32 ? nullptr : to_type(sound, F32, trouble);
        if (sound.type != F32 && !samples) return o(trouble.status, trouble.why);
        const float* x = sound.type == F32 ? sound.as<float>() : samples->as<float>();

        // a periodic Hann window in the middle of the piece
        std::vector<double> hann(static_cast<std::size_t>(m.fft), 0.0);
        const std::int64_t before = (m.fft - window) / 2;
        for (std::int64_t i = 0; i < window; ++i) hann[static_cast<std::size_t>(before + i)] = 0.5 - 0.5 * std::cos(2 * kPi * static_cast<double>(i) / static_cast<double>(window));

        // triangles over the frequencies
        const std::size_t half = static_cast<std::size_t>(m.fft) / 2 + 1, bands = static_cast<std::size_t>(m.mels);
        std::vector<double> edge(bands + 2);
        const double m0 = to_mel(m.low, m.slaney), m1 = to_mel(high, m.slaney);
        for (std::size_t i = 0; i < edge.size(); ++i) edge[i] = to_hz(m0 + (m1 - m0) * static_cast<double>(i) / static_cast<double>(bands + 1), m.slaney);
        struct Band
        {
            std::size_t first = 0;
            std::vector<double> w;
        };
        std::vector<Band> band(bands);
        for (std::size_t b = 0; b < bands; ++b)
            for (std::size_t k = 0; k < half; ++k)
            {
                const double hz = static_cast<double>(m.rate / 2) * static_cast<double>(k) / static_cast<double>(half - 1);
                double v = std::min((hz - edge[b]) / (edge[b + 1] - edge[b]), (edge[b + 2] - hz) / (edge[b + 2] - edge[b + 1]));
                if (!(v > 0)) continue;
                if (m.area_norm) v *= 2 / (edge[b + 2] - edge[b]);
                if (band[b].w.empty()) band[b].first = k;
                band[b].w.push_back(v);
            }

        const std::int64_t rows = m.mfcc > 0 ? m.mfcc : m.mels;
        TensorPtr t = make_tensor(F32, m.time_first ? Shape{1, frames, rows} : Shape{1, rows, frames}, o);
        if (!t) return t;
        float* out = t->as<float>();
        std::vector<double> cosines; // DCT-II, orthonormal
        if (m.mfcc > 0)
            for (std::int64_t i = 0; i < rows; ++i)
                for (std::size_t b = 0; b < bands; ++b)
                    cosines.push_back(std::cos(kPi / static_cast<double>(bands) * (static_cast<double>(b) + 0.5) * static_cast<double>(i)) * std::sqrt((i == 0 ? 1.0 : 2.0) / static_cast<double>(bands)));

        Spectrum spectrum(static_cast<std::size_t>(m.fft));
        std::vector<double> piece(static_cast<std::size_t>(m.fft)), power(half), value(bands);
        const std::int64_t round = 2 * (n - 1); // mirrored sound comes back after this many samples
        for (std::int64_t f = 0; f < frames; ++f)
        {
            for (std::int64_t i = 0; i < m.fft; ++i)
            {
                std::int64_t at = f * m.hop + i - pad;
                if (at < 0 || at >= n)
                {
                    at = ((at % round) + round) % round;
                    if (at >= n) at = round - at;
                }
                piece[static_cast<std::size_t>(i)] = hann[static_cast<std::size_t>(i)] * static_cast<double>(x[at]);
            }
            spectrum.run(piece, power);
            if (m.power == 1)
                for (double& p : power) p = std::sqrt(p);
            for (std::size_t b = 0; b < bands; ++b)
            {
                double v = 0;
                for (std::size_t k = 0; k < band[b].w.size(); ++k) v += band[b].w[k] * power[band[b].first + k];
                if (m.log != Log::None) v = std::max(v, m.floor);
                value[b] = m.log == Log::Natural ? std::log(v) : m.log == Log::Ten ? std::log10(v) : m.log == Log::Decibel ? 10 * std::log10(v) : v;
            }
            for (std::int64_t r = 0; r < rows; ++r)
            {
                double v = 0;
                if (m.mfcc > 0)
                    for (std::size_t b = 0; b < bands; ++b) v += cosines[static_cast<std::size_t>(r) * bands + b] * value[b];
                else v = value[static_cast<std::size_t>(r)];
                out[m.time_first ? f * rows + r : r * frames + f] = static_cast<float>(v);
            }
        }
        return t;
    }
}
