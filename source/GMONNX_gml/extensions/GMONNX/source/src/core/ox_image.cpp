#include "ox_image.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace gox::image
{
    std::int64_t channel_count(Channels c) { return c == Channels::Rgb || c == Channels::Bgr ? 3 : c == Channels::Rgba ? 4 : 1; }

    Place place(double w, double h, double mw, double mh, Fit fit, bool whole)
    {
        Place p;
        p.scale_x = mw / w;
        p.scale_y = mh / h;
        if (fit == Fit::Cover)
        {
            p.scale_x = p.scale_y = std::max(p.scale_x, p.scale_y);
            p.offset_x = (mw - w * p.scale_x) / 2;
            p.offset_y = (mh - h * p.scale_y) / 2;
        }
        if (fit == Fit::Contain)
        {
            const double s = std::min(p.scale_x, p.scale_y);
            double pw = w * s, ph = h * s;
            if (whole) pw = std::max(1.0, std::round(pw)), ph = std::max(1.0, std::round(ph));
            p.scale_x = pw / w;
            p.scale_y = ph / h;
            p.offset_x = (mw - pw) / 2;
            p.offset_y = (mh - ph) / 2;
            if (whole) p.offset_x = std::floor(p.offset_x), p.offset_y = std::floor(p.offset_y);
        }
        return p;
    }

    namespace
    {
        // For each new pixel: the old ones it is made of and how much of each. The triangle filter of Pillow's BILINEAR: between
        // two pixels when a picture grows, the average of all the covered ones when it shrinks
        struct Weights
        {
            struct Part
            {
                std::int64_t first = 0;
                std::size_t at = 0, count = 0;
            };
            std::vector<Part> parts;
            std::vector<float> w;
            std::int64_t low = 0, high = 0; // the old pixels that are needed: low ... high - 1
        };

        // new pixels 0 ... n - 1 are the old ones from `begin` to `end` (may have fractions), of `size` there are
        Weights weights(double begin, double end, std::int64_t n, std::int64_t size, bool smooth)
        {
            Weights r;
            const double scale = (end - begin) / static_cast<double>(n), filter = std::max(1.0, scale);
            r.low = size;
            for (std::int64_t i = 0; i < n; ++i)
            {
                const double center = begin + (static_cast<double>(i) + 0.5) * scale;
                Weights::Part p;
                p.at = r.w.size();
                if (!smooth)
                {
                    p.first = std::clamp<std::int64_t>(static_cast<std::int64_t>(std::floor(center)), 0, size - 1);
                    r.w.push_back(1);
                }
                else
                {
                    std::int64_t a = std::clamp<std::int64_t>(static_cast<std::int64_t>(std::floor(center - filter + 0.5)), 0, size - 1);
                    const std::int64_t b = std::clamp<std::int64_t>(static_cast<std::int64_t>(std::floor(center + filter + 0.5)), a + 1, size);
                    double sum = 0;
                    p.first = a;
                    for (; a < b; ++a)
                    {
                        const double v = std::max(0.0, 1 - std::fabs((static_cast<double>(a) + 0.5 - center) / filter));
                        if (v <= 0 && r.w.size() == p.at && a + 1 < b)
                        {
                            p.first = a + 1;
                            continue;
                        }
                        r.w.push_back(static_cast<float>(v));
                        sum += v;
                    }
                    while (r.w.size() > p.at + 1 && r.w.back() <= 0) r.w.pop_back();
                    if (sum <= 0) r.w[p.at] = 1, sum = 1; // just outside the picture: its edge
                    for (std::size_t k = p.at; k < r.w.size(); ++k) r.w[k] = static_cast<float>(r.w[k] / sum);
                }
                p.count = r.w.size() - p.at;
                r.low = std::min(r.low, p.first);
                r.high = std::max(r.high, p.first + static_cast<std::int64_t>(p.count));
                r.parts.push_back(p);
            }
            return r;
        }

        // fetch(y, row): puts the c numbers of every old pixel of row y into row. out gets nw * nh pixels of c numbers
        template <class F> void resize(F&& fetch, std::int64_t w, std::int64_t c, const Weights& x, const Weights& y, float* out)
        {
            const std::int64_t nw = static_cast<std::int64_t>(x.parts.size()), nh = static_cast<std::int64_t>(y.parts.size()), line = nw * c;
            std::vector<float> row(static_cast<std::size_t>(w * c)), narrow;
            // only as many lines are kept as one new pixel needs
            std::size_t tall = 1;
            for (const auto& p : y.parts) tall = std::max(tall, p.count);
            narrow.resize(tall * static_cast<std::size_t>(line));
            std::int64_t have = y.low; // lines made so far: up to here
            for (std::int64_t j = 0; j < nh; ++j)
            {
                const Weights::Part& py = y.parts[static_cast<std::size_t>(j)];
                have = std::max(have, py.first);
                for (; have < py.first + static_cast<std::int64_t>(py.count); ++have)
                {
                    fetch(have, row.data());
                    float* to = &narrow[static_cast<std::size_t>(have % static_cast<std::int64_t>(tall)) * static_cast<std::size_t>(line)];
                    for (const Weights::Part& px : x.parts)
                    {
                        const float* from = &row[static_cast<std::size_t>(px.first * c)];
                        const float* f = &x.w[px.at];
                        for (std::int64_t k = 0; k < c; ++k)
                        {
                            float v = 0;
                            for (std::size_t i = 0; i < px.count; ++i) v += from[i * static_cast<std::size_t>(c) + static_cast<std::size_t>(k)] * f[i];
                            *to++ = v;
                        }
                    }
                }
                float* to = out + j * line;
                std::fill(to, to + line, 0.0f);
                for (std::size_t i = 0; i < py.count; ++i)
                {
                    const float* from = &narrow[static_cast<std::size_t>((py.first + static_cast<std::int64_t>(i)) % static_cast<std::int64_t>(tall)) * static_cast<std::size_t>(line)];
                    const float f = y.w[py.at + i];
                    for (std::int64_t k = 0; k < line; ++k) to[k] += from[k] * f;
                }
            }
        }

        double pick(const std::vector<double>& v, std::size_t i, double none) { return v.empty() ? none : v[std::min(i, v.size() - 1)]; }

        void read_row(const std::uint8_t* p, std::int64_t w, Channels c, float* o)
        {
            for (std::int64_t i = 0; i < w; ++i, p += 4)
                switch (c)
                {
                case Channels::Rgba: o[3] = p[3]; [[fallthrough]];
                case Channels::Rgb:
                    o[0] = p[0], o[1] = p[1], o[2] = p[2];
                    o += c == Channels::Rgba ? 4 : 3;
                    break;
                case Channels::Bgr:
                    o[0] = p[2], o[1] = p[1], o[2] = p[0];
                    o += 3;
                    break;
                case Channels::Gray: *o++ = 0.299f * p[0] + 0.587f * p[1] + 0.114f * p[2]; break; // as Pillow's "L"
                case Channels::Alpha: *o++ = p[3]; break;
                }
        }

        struct Grid // how a tensor holds pictures
        {
            std::int64_t pictures = 1, c = 1, w = 0, h = 0;
            bool planes = true; // the channels are the outer axis
        };
        bool grid_of(const Tensor& t, Layout layout, Grid& g)
        {
            const Shape& s = t.shape;
            const auto few = [](std::int64_t n) { return n == 1 || n == 3 || n == 4; };
            g.planes = layout == Layout::PlanesFirst;
            if (s.size() == 2) g.h = s[0], g.w = s[1];
            else if (s.size() == 3)
            {
                if (g.planes && few(s[0])) g.c = s[0], g.h = s[1], g.w = s[2];
                else if (!g.planes && few(s[2])) g.h = s[0], g.w = s[1], g.c = s[2];
                else g.pictures = s[0], g.h = s[1], g.w = s[2];
            }
            else if (s.size() == 4)
            {
                g.pictures = s[0];
                if (g.planes) g.c = s[1], g.h = s[2], g.w = s[3];
                else g.h = s[1], g.w = s[2], g.c = s[3];
            }
            else return false;
            return few(g.c) && g.w > 0 && g.h > 0 && g.pictures > 0;
        }

        struct Colour
        {
            float r, g, b;
        };
        Colour ramp(Palette p, float v)
        {
            static const Colour heat[] = {{0, 0, 0}, {120, 10, 30}, {220, 60, 10}, {250, 170, 20}, {255, 255, 220}};
            static const Colour ocean[] = {{20, 10, 60}, {30, 70, 130}, {30, 140, 130}, {110, 200, 90}, {250, 240, 120}};
            static const Colour rainbow[] = {{60, 30, 150}, {40, 130, 240}, {50, 210, 120}, {240, 200, 40}, {220, 40, 30}};
            const Colour* c = p == Palette::Heat ? heat : p == Palette::Ocean ? ocean : rainbow;
            v = std::clamp(v, 0.0f, 1.0f) * 4;
            const int i = std::min(3, static_cast<int>(v));
            v -= static_cast<float>(i);
            return {c[i].r + (c[i + 1].r - c[i].r) * v, c[i].g + (c[i + 1].g - c[i].g) * v, c[i].b + (c[i + 1].b - c[i].b) * v};
        }
        std::uint8_t byte(float v) { return v >= 254.5f ? 255 : v > 0 ? static_cast<std::uint8_t>(v + 0.5f) : 0; }
    }

    TensorPtr from_image(const std::uint8_t* pixels, std::int64_t width, std::int64_t height, const FromOptions& f, Outcome& o)
    {
        const std::int64_t sw = f.w > 0 ? f.w : width - f.x, sh = f.h > 0 ? f.h : height - f.y;
        if (f.x < 0 || f.y < 0 || sw <= 0 || sh <= 0 || f.x + sw > width || f.y + sh > height) return o(OutOfRange, "that part is not inside the picture of " + std::to_string(width) + " x " + std::to_string(height));
        const std::int64_t w = f.width > 0 ? f.width : sw, h = f.height > 0 ? f.height : sh, c = channel_count(f.channels);
        if (w > 32768 || h > 32768) return o(InvalidArgument, "a picture of more than 32768 pixels");
        TensorPtr t = make_tensor(f.type, f.layout == Layout::PlanesFirst ? Shape{1, c, h, w} : Shape{1, h, w, c}, o);
        if (!t) return nullptr;

        // where the picture lands: all of the model, or (Contain) a part of it
        const Place p = place(static_cast<double>(sw), static_cast<double>(sh), static_cast<double>(w), static_cast<double>(h), f.fit, true);
        std::int64_t x0 = 0, y0 = 0, pw = w, ph = h;
        double left = 0, top = 0, right = static_cast<double>(sw), bottom = static_cast<double>(sh);
        if (f.fit == Fit::Contain)
        {
            x0 = static_cast<std::int64_t>(p.offset_x), y0 = static_cast<std::int64_t>(p.offset_y);
            pw = std::min<std::int64_t>(w - x0, std::llround(p.scale_x * static_cast<double>(sw)));
            ph = std::min<std::int64_t>(h - y0, std::llround(p.scale_y * static_cast<double>(sh)));
        }
        if (f.fit == Fit::Cover)
        {
            left = -p.offset_x / p.scale_x, right = left + static_cast<double>(w) / p.scale_x;
            top = -p.offset_y / p.scale_y, bottom = top + static_cast<double>(h) / p.scale_y;
        }
        std::vector<float> fitted(static_cast<std::size_t>(pw * ph * c));
        const std::uint8_t* source = pixels + (f.y * width + f.x) * 4;
        resize([&](std::int64_t y, float* row) { read_row(source + y * width * 4, sw, f.channels, row); }, sw, c, weights(left, right, pw, sw, f.smooth), weights(top, bottom, ph, sh, f.smooth),
               fitted.data());

        // pixel -> number, with the colour of the border
        const std::uint8_t border[4] = {static_cast<std::uint8_t>(f.pad), static_cast<std::uint8_t>(f.pad >> 8), static_cast<std::uint8_t>(f.pad >> 16), 255};
        float edge[4];
        read_row(border, 1, f.channels, edge);
        float mul[4], add[4];
        for (std::size_t k = 0; k < static_cast<std::size_t>(c); ++k)
        {
            const double d = pick(f.deviation, k, 1);
            mul[k] = static_cast<float>(f.scale / d);
            add[k] = static_cast<float>(-pick(f.mean, k, 0) / d);
        }
        std::vector<float> line(static_cast<std::size_t>(w * c));
        const std::int64_t plane = w * h;
        for (std::int64_t y = 0; y < h; ++y)
        {
            const bool inside = y >= y0 && y < y0 + ph;
            for (std::int64_t k = 0; k < c; ++k)
            {
                const float m = mul[k], a = add[k], e = edge[k] * m + a;
                float* to = f.layout == Layout::PlanesFirst ? &line[static_cast<std::size_t>(k * w)] : &line[static_cast<std::size_t>(k)];
                const std::int64_t step = f.layout == Layout::PlanesFirst ? 1 : c;
                for (std::int64_t x = 0; x < w; ++x)
                    to[x * step] = inside && x >= x0 && x < x0 + pw ? fitted[static_cast<std::size_t>(((y - y0) * pw + x - x0) * c + k)] * m + a : e;
            }
            if (f.layout == Layout::PlanesFirst)
                for (std::int64_t k = 0; k < c; ++k) convert(&line[static_cast<std::size_t>(k * w)], F32, t->at(k * plane + y * w), f.type, w);
            else convert(line.data(), F32, t->at(y * w * c), f.type, w * c);
        }
        return t;
    }

    std::int32_t picture_size(const Tensor& t, const ToOptions& p, std::int64_t& w, std::int64_t& h, std::string& why)
    {
        Grid g;
        if (!grid_of(t, p.layout, g))
        {
            why = "a tensor " + shape_text(t.shape) + " is not a picture: it must be [height, width] or have 1, 3 or 4 channels where the layout says";
            return ShapeMismatch;
        }
        if (p.index < 0 || p.index >= g.pictures)
        {
            why = "index must be 0 to " + std::to_string(g.pictures - 1);
            return OutOfRange;
        }
        w = p.width > 0 ? p.width : g.w;
        h = p.height > 0 ? p.height : g.h;
        if (w > 32768 || h > 32768)
        {
            why = "a picture of more than 32768 pixels";
            return InvalidArgument;
        }
        return Ok;
    }

    std::int32_t to_image(const Tensor& t, const ToOptions& p, std::uint8_t* pixels, std::string& why)
    {
        std::int64_t w = 0, h = 0;
        const std::int32_t status = picture_size(t, p, w, h, why);
        if (status != Ok) return status;
        Grid g;
        (void)grid_of(t, p.layout, g);
        const std::int64_t c = g.c;
        const Channels ch = p.channels >= 0 ? static_cast<Channels>(p.channels) : c == 1 ? Channels::Gray : c == 3 ? Channels::Rgb : Channels::Rgba;
        if (channel_count(ch) != c)
        {
            why = "the tensor has " + std::to_string(c) + " channels, which is not what `channels` says";
            return ShapeMismatch;
        }
        const std::int64_t start = p.index * c * g.w * g.h;

        float mul[4], add[4];
        if (p.stretch_range)
        {
            double low = HUGE_VAL, high = -HUGE_VAL;
            std::vector<float> line(static_cast<std::size_t>(g.w));
            for (std::int64_t y = 0; y < g.h * c; ++y)
            {
                convert(t.at(start + y * g.w), t.type, line.data(), F32, g.w);
                for (float v : line)
                    if (std::isfinite(v)) low = std::min<double>(low, v), high = std::max<double>(high, v);
            }
            const double m = high > low ? 255 / (high - low) : 0;
            for (int k = 0; k < 4; ++k) mul[k] = static_cast<float>(m), add[k] = high > low ? static_cast<float>(-low * m) : 0;
        }
        else
            for (std::size_t k = 0; k < 4; ++k)
            {
                mul[k] = static_cast<float>(pick(p.deviation, k, 1) * p.scale);
                add[k] = static_cast<float>(pick(p.mean, k, 0) * p.scale);
            }

        // which part of the tensor is the picture (Contain), or which part of the picture the tensor is (Cover)
        std::int64_t x0 = 0, y0 = 0, x1 = w, y1 = h;
        double left = 0, top = 0, right = static_cast<double>(g.w), bottom = static_cast<double>(g.h);
        if (p.fit != Fit::Stretch)
        {
            const Place q = place(static_cast<double>(w), static_cast<double>(h), static_cast<double>(g.w), static_cast<double>(g.h), p.fit, false);
            if (p.fit == Fit::Cover)
            {
                x0 = std::clamp<std::int64_t>(std::llround(-q.offset_x / q.scale_x), 0, w - 1), x1 = std::clamp<std::int64_t>(w - x0, x0 + 1, w);
                y0 = std::clamp<std::int64_t>(std::llround(-q.offset_y / q.scale_y), 0, h - 1), y1 = std::clamp<std::int64_t>(h - y0, y0 + 1, h);
            }
            else
            {
                left = q.offset_x, right = left + static_cast<double>(w) * q.scale_x;
                top = q.offset_y, bottom = top + static_cast<double>(h) * q.scale_y;
            }
        }
        const std::int64_t pw = x1 - x0, ph = y1 - y0;
        std::vector<float> fitted(static_cast<std::size_t>(pw * ph * c)), plane(static_cast<std::size_t>(g.w));
        resize(
            [&](std::int64_t y, float* row) {
                if (!g.planes || c == 1) convert(t.at(start + y * g.w * c), t.type, row, F32, g.w * c);
                else
                    for (std::int64_t k = 0; k < c; ++k)
                    {
                        convert(t.at(start + (k * g.h + y) * g.w), t.type, plane.data(), F32, g.w);
                        for (std::int64_t x = 0; x < g.w; ++x) row[x * c + k] = plane[static_cast<std::size_t>(x)];
                    }
            },
            g.w, c, weights(left, right, pw, g.w, true), weights(top, bottom, ph, g.h, true), fitted.data());

        const float* f = fitted.data();
        for (std::int64_t y = 0; y < h; ++y)
            for (std::int64_t x = 0; x < w; ++x)
            {
                std::uint8_t* o = pixels + (y * w + x) * 4;
                if (y < y0 || y >= y1 || x < x0 || x >= x1) // the model didn't see this
                {
                    if (p.only_alpha) o[3] = 0;
                    continue;
                }
                float v[4] = {0, 0, 0, 255};
                for (std::int64_t k = 0; k < c; ++k)
                {
                    v[k] = *f++ * mul[k] + add[k];
                    if (p.invert && k < 3) v[k] = 255 - v[k];
                }
                if (p.only_alpha) o[3] = byte(c == 4 ? v[3] : v[0]);
                else if (c == 1)
                {
                    if (p.palette == Palette::Gray) o[0] = o[1] = o[2] = byte(v[0]);
                    else
                    {
                        const Colour q = ramp(p.palette, v[0] / 255);
                        o[0] = byte(q.r), o[1] = byte(q.g), o[2] = byte(q.b);
                    }
                    o[3] = 255;
                }
                else
                {
                    const bool swap = ch == Channels::Bgr;
                    o[0] = byte(v[swap ? 2 : 0]), o[1] = byte(v[1]), o[2] = byte(v[swap ? 0 : 2]), o[3] = byte(v[3]);
                }
            }
        return Ok;
    }
}
