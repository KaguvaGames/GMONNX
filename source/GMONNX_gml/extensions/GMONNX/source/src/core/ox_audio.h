// GMONNX: sound to tensors
#pragma once

#include "ox_tensor.h"

namespace gox::audio
{
    struct Options
    {
        std::int32_t rate = 44100, channels = 1, type = I16, target = 0; // target 0: the sound's own rate
        std::int64_t length = 0;                                         // 0: as long as the sound is
        bool normalize = false, flat = false;
    };
    TensorPtr from_samples(const std::uint8_t* data, std::size_t size, const Options& a, Outcome& o);
    TensorPtr from_wav(const std::uint8_t* data, std::size_t size, Options a, Outcome& o); // rate, channels and type come from the file

    // The method of torchaudio.functional.resample with its usual settings (sinc_interp_hann, width 6, rolloff 0.99)
    std::vector<float> resample(const std::vector<float>& in, std::int32_t from, std::int32_t to);

    enum class Log : std::int32_t { None = 0, Natural = 1, Ten = 2, Decibel = 3 };
    struct MelOptions
    {
        std::int32_t rate = 16000, fft = 512, window = 0, hop = 160, mels = 40, mfcc = 0;
        double low = 0, high = 0, power = 2, floor = 1e-6;
        bool slaney = false, area_norm = false, center = true, time_first = false;
        Log log = Log::Natural;
    };
    TensorPtr mel(const Tensor& sound, const MelOptions& m, Outcome& o);
}
