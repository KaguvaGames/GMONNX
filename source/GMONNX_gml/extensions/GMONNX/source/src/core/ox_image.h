// GMONNX: pictures to tensors and back. A picture has 4 bytes per pixel: red, green, blue, alpha
#pragma once

#include "ox_tensor.h"

namespace gox::image
{
    enum class Layout : std::int32_t { PlanesFirst = 0, PlanesLast = 1 };
    enum class Channels : std::int32_t { Rgb = 0, Bgr = 1, Gray = 2, Rgba = 3, Alpha = 4 };
    enum class Fit : std::int32_t { Stretch = 0, Cover = 1, Contain = 2 };
    enum class Palette : std::int32_t { Gray = 0, Heat = 1, Ocean = 2, Rainbow = 3 };
    std::int64_t channel_count(Channels c);

    struct Place // model = picture * scale + offset
    {
        double scale_x = 1, scale_y = 1, offset_x = 0, offset_y = 0;
    };
    // `whole`: the size of the fitted picture is a whole number of pixels, as from_image makes it
    Place place(double w, double h, double model_w, double model_h, Fit fit, bool whole);

    struct FromOptions
    {
        std::int64_t width = 0, height = 0; // 0: the picture's own
        Fit fit = Fit::Stretch;
        Layout layout = Layout::PlanesFirst;
        Channels channels = Channels::Rgb;
        std::int32_t type = F32;
        double scale = 1.0 / 255;
        std::vector<double> mean, deviation; // none, one, or one per channel
        std::uint32_t pad = 0;               // 0xBBGGRR
        std::int64_t x = 0, y = 0, w = 0, h = 0; // a part of the picture; w, h 0: all of it
        bool smooth = true;
    };
    TensorPtr from_image(const std::uint8_t* pixels, std::int64_t width, std::int64_t height, const FromOptions& f, Outcome& o);

    struct ToOptions
    {
        std::int64_t width = 0, height = 0; // 0: the tensor's own
        Layout layout = Layout::PlanesFirst;
        std::int32_t channels = -1; // Channels, or -1: by their number
        Fit fit = Fit::Stretch;
        double scale = 255;
        std::vector<double> mean, deviation;
        bool stretch_range = false, invert = false, only_alpha = false;
        Palette palette = Palette::Gray;
        std::int64_t index = 0;
    };
    // The size of the picture that to_image writes. Ok, or why the tensor is no picture
    std::int32_t picture_size(const Tensor& t, const ToOptions& p, std::int64_t& w, std::int64_t& h, std::string& why);
    std::int32_t to_image(const Tensor& t, const ToOptions& p, std::uint8_t* pixels, std::string& why);
}
