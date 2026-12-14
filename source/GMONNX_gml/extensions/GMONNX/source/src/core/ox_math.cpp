#include "ox_math.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace gox::math
{
    namespace
    {
        // Around an axis: how many blocks before it, its own length, and the numbers of one step along it
        struct Span
        {
            std::int64_t outer = 1, length = 1, inner = 1;
        };
        Span span_of(const Tensor& t, std::int32_t axis)
        {
            Span s;
            for (std::size_t i = 0; i < t.shape.size(); ++i)
            {
                if (i < static_cast<std::size_t>(axis)) s.outer *= t.shape[i];
                else if (i == static_cast<std::size_t>(axis)) s.length = t.shape[i];
                else s.inner *= t.shape[i];
            }
            return s;
        }

        constexpr std::int64_t kPiece = 1024;

        // f(numbers, how many) over the whole tensor in pieces; what f changes is written back
        template <class F> void change(Tensor& t, F&& f)
        {
            double part[kPiece];
            for (std::int64_t i = 0; i < t.count; i += kPiece)
            {
                const std::int64_t n = std::min(kPiece, t.count - i);
                convert(t.at(i), t.type, part, F64, n);
                f(part, n);
                convert(part, F64, t.at(i), t.type, n);
            }
        }
        template <class F> void look(const Tensor& t, F&& f) // f(index, number)
        {
            double part[kPiece];
            for (std::int64_t i = 0; i < t.count; i += kPiece)
            {
                const std::int64_t n = std::min(kPiece, t.count - i);
                convert(t.at(i), t.type, part, F64, n);
                for (std::int64_t k = 0; k < n; ++k) f(i + k, part[k]);
            }
        }

        // Row by row, so that the memory is read in its own order also when the axis isn't the last one
        template <class T> void softmax_rows(T* p, const Span& s)
        {
            std::vector<T> high(static_cast<std::size_t>(s.inner)), sum(static_cast<std::size_t>(s.inner));
            const std::int64_t w = s.inner;
            for (std::int64_t o = 0; o < s.outer; ++o, p += s.length * w)
            {
                std::copy(p, p + w, high.begin());
                for (std::int64_t k = 1; k < s.length; ++k)
                    for (std::int64_t i = 0; i < w; ++i) high[static_cast<std::size_t>(i)] = std::max(high[static_cast<std::size_t>(i)], p[k * w + i]);
                std::fill(sum.begin(), sum.end(), T(0));
                for (std::int64_t k = 0; k < s.length; ++k)
                    for (std::int64_t i = 0; i < w; ++i) sum[static_cast<std::size_t>(i)] += p[k * w + i] = std::exp(p[k * w + i] - high[static_cast<std::size_t>(i)]);
                for (std::int64_t k = 0; k < s.length; ++k)
                    for (std::int64_t i = 0; i < w; ++i) p[k * w + i] /= sum[static_cast<std::size_t>(i)];
            }
        }
        template <class T> void argmax_rows(const T* p, const Span& s, std::int32_t* out)
        {
            std::vector<T> high(static_cast<std::size_t>(s.inner));
            const std::int64_t w = s.inner;
            for (std::int64_t o = 0; o < s.outer; ++o, p += s.length * w, out += w)
            {
                std::copy(p, p + w, high.begin());
                std::fill(out, out + w, 0);
                for (std::int64_t k = 1; k < s.length; ++k)
                    for (std::int64_t i = 0; i < w; ++i)
                        if (p[k * w + i] > high[static_cast<std::size_t>(i)]) high[static_cast<std::size_t>(i)] = p[k * w + i], out[i] = static_cast<std::int32_t>(k);
            }
        }
    }

    bool find_axis(const Tensor& t, std::int32_t& axis)
    {
        const std::int32_t rank = static_cast<std::int32_t>(t.shape.size());
        if (axis < 0) axis += rank;
        return axis >= 0 && axis < rank;
    }

    bool softmax(Tensor& t, std::int32_t axis)
    {
        const Span s = span_of(t, axis);
        if (t.count == 0) return true;
        if (t.type == F32)
        {
            softmax_rows(t.as<float>(), s);
            return true;
        }
        Outcome o;
        const TensorPtr d = to_type(t, F64, o);
        if (!d) return false;
        softmax_rows(d->as<double>(), s);
        convert(d->bytes.data(), F64, t.bytes.data(), t.type, t.count);
        return true;
    }

    void sigmoid(Tensor& t)
    {
        change(t, [](double* v, std::int64_t n) {
            for (std::int64_t i = 0; i < n; ++i) v[i] = 1 / (1 + std::exp(-v[i]));
        });
    }

    void scale(Tensor& t, double multiply, double add)
    {
        change(t, [=](double* v, std::int64_t n) {
            for (std::int64_t i = 0; i < n; ++i) v[i] = v[i] * multiply + add;
        });
    }

    TensorPtr argmax(const Tensor& t, std::int32_t axis, Outcome& o)
    {
        const Span s = span_of(t, axis);
        if (s.length <= 0) return o(InvalidArgument, "that axis has no numbers");
        Shape shape = t.shape;
        shape.erase(shape.begin() + axis);
        TensorPtr r = make_tensor(I32, shape, o);
        if (!r || r->count == 0) return r;
        if (t.type == F32) argmax_rows(t.as<float>(), s, r->as<std::int32_t>());
        else
        {
            const TensorPtr d = to_type(t, F64, o);
            if (!d) return nullptr;
            argmax_rows(d->as<double>(), s, r->as<std::int32_t>());
        }
        return r;
    }

    TensorPtr slice(const Tensor& t, std::int32_t axis, std::int64_t start, std::int64_t length, Outcome& o)
    {
        const Span s = span_of(t, axis);
        if (start < 0 || length < 0 || start > s.length || length > s.length - start)
            return o(OutOfRange, "the part " + std::to_string(start) + " + " + std::to_string(length) + " is not inside an axis of " + std::to_string(s.length));
        Shape shape = t.shape;
        shape[static_cast<std::size_t>(axis)] = length;
        TensorPtr r = make_tensor(t.type, shape, o);
        if (!r || r->count == 0) return r;
        const std::size_t n = static_cast<std::size_t>(s.inner * length) * type_size(t.type);
        for (std::int64_t k = 0; k < s.outer; ++k) std::memcpy(r->at(k * length * s.inner), t.at((k * s.length + start) * s.inner), n);
        return r;
    }

    TensorPtr transpose(const Tensor& t, const std::vector<std::int32_t>& axes, Outcome& o)
    {
        const std::size_t rank = t.shape.size();
        std::vector<char> seen(rank, 0);
        bool good = axes.size() == rank;
        for (std::int32_t a : axes)
        {
            good = good && a >= 0 && a < static_cast<std::int32_t>(rank) && !seen[static_cast<std::size_t>(a)];
            if (!good) return o(InvalidArgument, "axes must name each of the " + std::to_string(rank) + " axes once");
            seen[static_cast<std::size_t>(a)] = 1;
        }
        if (!good) return o(InvalidArgument, "axes must name each of the " + std::to_string(rank) + " axes once");
        std::vector<std::int64_t> far(rank, 1), step(rank, 1), at(rank, 0); // how far one step along an axis is, in t and for r
        for (std::size_t i = rank; i-- > 1;) far[i - 1] = far[i] * t.shape[i];
        Shape shape(rank);
        for (std::size_t i = 0; i < rank; ++i)
        {
            shape[i] = t.shape[static_cast<std::size_t>(axes[i])];
            step[i] = far[static_cast<std::size_t>(axes[i])];
        }
        TensorPtr r = make_tensor(t.type, shape, o);
        if (!r || r->count == 0) return r;
        const std::size_t size = type_size(t.type);
        std::int64_t source = 0;
        for (std::int64_t i = 0; i < r->count; ++i)
        {
            std::memcpy(r->at(i), t.at(source), size);
            for (std::size_t a = rank; a-- > 0;)
            {
                source += step[a];
                if (++at[a] < shape[a]) break;
                source -= step[a] * shape[a];
                at[a] = 0;
            }
        }
        return r;
    }

    Range range(const Tensor& t)
    {
        Range r;
        double sum = 0;
        std::int64_t n = 0;
        look(t, [&](std::int64_t i, double v) {
            if (std::isnan(v)) return;
            if (r.low_at < 0 || v < r.low) r.low = v, r.low_at = i;
            if (r.high_at < 0 || v > r.high) r.high = v, r.high_at = i;
            sum += v;
            ++n;
        });
        r.average = n ? sum / static_cast<double>(n) : 0;
        return r;
    }

    void top_k(const Tensor& t, std::int32_t k, std::vector<double>& index, std::vector<double>& value)
    {
        std::vector<std::pair<double, std::int64_t>> best; // the best first
        const std::size_t most = static_cast<std::size_t>(std::max(0, k));
        look(t, [&](std::int64_t i, double v) {
            if (std::isnan(v) || most == 0 || (best.size() == most && v <= best.back().first)) return;
            best.insert(std::upper_bound(best.begin(), best.end(), v, [](double a, const auto& b) { return a > b.first; }), {v, i});
            if (best.size() > most) best.pop_back();
        });
        for (const auto& b : best)
        {
            value.push_back(b.first);
            index.push_back(static_cast<double>(b.second));
        }
    }

    std::string nms(const Tensor& boxes, const Tensor& scores, const BoxOptions& o, std::vector<Box>& out)
    {
        Shape b = boxes.shape, s = scores.shape;
        if (b.size() == 3 && b[0] == 1) b.erase(b.begin());
        if (b.size() != 2 || b[1] != 4) return "boxes must be [n, 4] or [1, n, 4], not " + shape_text(boxes.shape);
        const std::int64_t n = b[0];
        if (s.size() == 3 && s[0] == 1) s.erase(s.begin());
        bool first = o.classes_first;
        std::int64_t classes = 1;
        if (s.size() == 2)
        {
            if (s[0] == 1 && s[1] == n && n != 1) first = true; // [1, n]: one class
            classes = first ? s[0] : s[1];
        }
        if (!((s.size() == 1 && s[0] == n) || (s.size() == 2 && (first ? s[1] : s[0]) == n)))
            return "the scores " + shape_text(scores.shape) + " don't fit " + std::to_string(n) + " boxes (see classes_first)";

        std::vector<Box> all;
        look(scores, [&](std::int64_t i, double v) {
            if (!(v > o.score)) return;
            Box x;
            x.score = v;
            x.cls = static_cast<std::int32_t>(first ? i / n : i % classes);
            x.index = static_cast<std::int32_t>(first ? i % n : i / classes);
            double p[4];
            convert(boxes.at(static_cast<std::int64_t>(x.index) * 4), boxes.type, p, F64, 4);
            if (o.format == BoxFormat::Corners)
            {
                x.left = std::min(p[0], p[2]), x.top = std::min(p[1], p[3]);
                x.width = std::fabs(p[2] - p[0]), x.height = std::fabs(p[3] - p[1]);
            }
            else
            {
                const bool center = o.format == BoxFormat::Center;
                x.left = p[0] - (center ? p[2] / 2 : 0), x.top = p[1] - (center ? p[3] / 2 : 0);
                x.width = p[2], x.height = p[3];
            }
            all.push_back(x);
        });
        std::stable_sort(all.begin(), all.end(), [](const Box& a, const Box& c) { return a.score > c.score; });
        for (const Box& a : all)
        {
            if (static_cast<std::int32_t>(out.size()) >= o.most) break;
            const bool known = std::any_of(out.begin(), out.end(), [&](const Box& k) {
                if (k.cls != a.cls && !o.any_class) return false;
                const double w = std::min(a.left + a.width, k.left + k.width) - std::max(a.left, k.left), h = std::min(a.top + a.height, k.top + k.height) - std::max(a.top, k.top);
                if (w <= 0 || h <= 0) return false;
                return w * h / (a.width * a.height + k.width * k.height - w * h) > o.overlap;
            });
            if (!known) out.push_back(a);
        }
        return "";
    }
}
