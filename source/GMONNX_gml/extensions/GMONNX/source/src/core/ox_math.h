// GMONNX: arithmetic on what comes out of a model
#pragma once

#include "ox_tensor.h"

namespace gox::math
{
    // -1 is the last axis. false: the tensor has no such axis
    bool find_axis(const Tensor& t, std::int32_t& axis);

    bool softmax(Tensor& t, std::int32_t axis); // false: no memory
    void sigmoid(Tensor& t);
    void scale(Tensor& t, double multiply, double add);
    TensorPtr argmax(const Tensor& t, std::int32_t axis, Outcome& o);
    TensorPtr slice(const Tensor& t, std::int32_t axis, std::int64_t start, std::int64_t length, Outcome& o);
    TensorPtr transpose(const Tensor& t, const std::vector<std::int32_t>& axes, Outcome& o);

    struct Range
    {
        double low = 0, high = 0, average = 0;
        std::int64_t low_at = -1, high_at = -1;
    };
    Range range(const Tensor& t);
    void top_k(const Tensor& t, std::int32_t k, std::vector<double>& index, std::vector<double>& value);

    enum class BoxFormat : std::int32_t { Corners = 0, Center = 1, Size = 2 };
    struct BoxOptions
    {
        BoxFormat format = BoxFormat::Corners;
        double score = 0.25, overlap = 0.45;
        std::int32_t most = 50;
        bool classes_first = false, any_class = false;
    };
    struct Box
    {
        double left = 0, top = 0, width = 0, height = 0, score = 0;
        std::int32_t cls = 0, index = 0;
    };
    // "", or what is wrong with the shapes
    std::string nms(const Tensor& boxes, const Tensor& scores, const BoxOptions& o, std::vector<Box>& out);
}
