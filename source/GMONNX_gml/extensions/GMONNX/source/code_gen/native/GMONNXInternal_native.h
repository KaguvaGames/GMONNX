// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class OnnxStatus : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        FileNotFound = -3,
        LoadFailed = -4,
        RuntimeMissing = -5,
        NotReady = -6,
        RunFailed = -7,
        ShapeMismatch = -8,
        TypeMismatch = -9,
        BufferTooSmall = -10,
        OutOfRange = -11,
        NotSupported = -12,
        Cancelled = -13,
        OutOfMemory = -14
    };

    enum class OnnxType : std::int32_t
    {
        Unknown = 0,
        Float32 = 1,
        Uint8 = 2,
        Int8 = 3,
        Uint16 = 4,
        Int16 = 5,
        Int32 = 6,
        Int64 = 7,
        Bool = 9,
        Float16 = 10,
        Float64 = 11,
        Uint32 = 12,
        Uint64 = 13
    };

    enum class OnnxAccelerator : std::int32_t
    {
        Processor = 0,
        Hardware = 1,
        Fastest = 2,
        CoreML = 10,
        DirectML = 11,
        NNAPI = 12,
        XNNPACK = 13,
        WebGPU = 14
    };

    enum class OnnxLayout : std::int32_t
    {
        PlanesFirst = 0,
        PlanesLast = 1
    };

    enum class OnnxChannels : std::int32_t
    {
        RGB = 0,
        BGR = 1,
        Gray = 2,
        RGBA = 3,
        Alpha = 4
    };

    enum class OnnxFit : std::int32_t
    {
        Stretch = 0,
        Cover = 1,
        Contain = 2
    };

    enum class OnnxPalette : std::int32_t
    {
        Gray = 0,
        Heat = 1,
        Ocean = 2,
        Rainbow = 3
    };

    enum class OnnxBoxFormat : std::int32_t
    {
        Corners = 0,
        Center = 1,
        Size = 2
    };

    enum class OnnxMelScale : std::int32_t
    {
        HTK = 0,
        Slaney = 1
    };

    enum class OnnxLogarithm : std::int32_t
    {
        None = 0,
        Natural = 1,
        Ten = 2,
        Decibel = 3
    };

}


namespace gm_structs
{
    struct OnnxSessionOptions;
    struct OnnxSessionInfo;
    struct OnnxValueInfo;
    struct OnnxSessionStats;
    struct OnnxTensorInfo;
    struct OnnxRunOptions;
    struct OnnxResult;
    struct OnnxStats;
    struct OnnxImageOptions;
    struct OnnxPictureOptions;
    struct OnnxImageFit;
    struct OnnxAudioOptions;
    struct OnnxMelOptions;
    struct OnnxRange;
    struct OnnxTopK;
    struct OnnxBoxOptions;
    struct OnnxBox;
    struct OnnxBoxes;

    struct OnnxSessionOptions
    {
        std::optional<double> accelerator;
        std::optional<bool> allow_fallback;
        std::optional<double> threads;
        std::optional<bool> warm_up;
        std::optional<std::vector<std::string>> dimension_names;
        std::optional<std::vector<double>> dimension_values;
    };

    struct OnnxSessionInfo
    {
        std::int32_t session;
        bool ready;
        std::int32_t status;
        std::string error_message;
        std::int32_t input_count;
        std::int32_t output_count;
        std::int32_t accelerator;
        std::string accelerator_name;
        std::string fallback_reason;
        std::int32_t node_count;
        std::int32_t accelerated_nodes;
        std::int32_t threads;
        double load_ms;
        double warm_up_ms;
        std::string producer;
        std::string graph_name;
        std::string description;
        double model_version;
        std::vector<std::string> metadata_keys;
    };

    struct OnnxValueInfo
    {
        bool found;
        std::string name;
        std::int32_t tensor_type;
        std::vector<double> shape;
        std::vector<std::string> dimension_names;
    };

    struct OnnxSessionStats
    {
        std::int32_t waiting;
        double run_count;
        double failed_count;
        double last_ms;
        double average_ms;
        double best_ms;
        double worst_ms;
    };

    struct OnnxTensorInfo
    {
        std::int32_t tensor;
        bool valid;
        std::int32_t tensor_type;
        std::vector<double> shape;
        double element_count;
        std::int32_t element_bytes;
        double byte_size;
    };

    struct OnnxRunOptions
    {
        std::optional<std::vector<std::string>> input_names;
        std::optional<std::vector<std::string>> output_names;
        std::optional<std::vector<std::int32_t>> output_tensors;
    };

    struct OnnxResult
    {
        std::int32_t run;
        std::int32_t session;
        bool success;
        std::int32_t status;
        std::string error_message;
        std::vector<std::int32_t> outputs;
        std::vector<std::string> output_names;
        double wait_ms;
        double run_ms;
    };

    struct OnnxStats
    {
        std::int32_t sessions;
        std::int32_t tensors;
        double tensor_bytes;
        std::int32_t runs;
    };

    struct OnnxImageOptions
    {
        std::optional<double> width;
        std::optional<double> height;
        std::optional<double> fit;
        std::optional<double> layout;
        std::optional<double> channels;
        std::optional<double> tensor_type;
        std::optional<double> scale;
        std::optional<std::vector<double>> mean_value;
        std::optional<std::vector<double>> deviation;
        std::optional<double> pad_colour;
        std::optional<double> source_x;
        std::optional<double> source_y;
        std::optional<double> source_width;
        std::optional<double> source_height;
        std::optional<bool> smooth;
    };

    struct OnnxPictureOptions
    {
        std::optional<double> width;
        std::optional<double> height;
        std::optional<double> layout;
        std::optional<double> channels;
        std::optional<double> scale;
        std::optional<std::vector<double>> mean_value;
        std::optional<std::vector<double>> deviation;
        std::optional<bool> stretch_range;
        std::optional<bool> invert;
        std::optional<double> palette;
        std::optional<bool> only_alpha;
        std::optional<double> index;
    };

    struct OnnxImageFit
    {
        double scale_x;
        double scale_y;
        double offset_x;
        double offset_y;
    };

    struct OnnxAudioOptions
    {
        std::optional<double> sample_rate;
        std::optional<double> channels;
        std::optional<double> sample_type;
        std::optional<double> target_rate;
        std::optional<double> length;
        std::optional<bool> normalize;
        std::optional<bool> flat;
    };

    struct OnnxMelOptions
    {
        std::optional<double> sample_rate;
        std::optional<double> fft_size;
        std::optional<double> window_size;
        std::optional<double> hop_size;
        std::optional<double> mel_count;
        std::optional<double> low_hz;
        std::optional<double> high_hz;
        std::optional<double> mel_scale;
        std::optional<bool> area_norm;
        std::optional<double> spectrum_power;
        std::optional<double> logarithm;
        std::optional<double> log_floor;
        std::optional<bool> center;
        std::optional<bool> time_first;
        std::optional<double> mfcc_count;
    };

    struct OnnxRange
    {
        double minimum;
        double maximum;
        double average;
        double minimum_index;
        double maximum_index;
    };

    struct OnnxTopK
    {
        std::vector<double> indices;
        std::vector<double> values;
    };

    struct OnnxBoxOptions
    {
        std::optional<double> box_format;
        std::optional<double> score_threshold;
        std::optional<double> overlap_threshold;
        std::optional<double> max_boxes;
        std::optional<bool> classes_first;
        std::optional<bool> any_class;
    };

    struct OnnxBox
    {
        double left;
        double top;
        double box_width;
        double box_height;
        double confidence;
        std::int32_t class_index;
        std::int32_t box_index;
    };

    struct OnnxBoxes
    {
        std::vector<gm_structs::OnnxBox> boxes;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::OnnxSessionOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxSessionOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.accelerator);
        gm::wire::codec::writeValue(_buf, obj.allow_fallback);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.warm_up);
        gm::wire::codec::writeValue(_buf, obj.dimension_names);
        gm::wire::codec::writeValue(_buf, obj.dimension_values);
    }

    template<>
    inline gm_structs::OnnxSessionOptions readValue<gm_structs::OnnxSessionOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxSessionOptions obj;
        obj.accelerator = gm::wire::codec::readOptional<double>(_buf);
        obj.allow_fallback = gm::wire::codec::readOptional<bool>(_buf);
        obj.threads = gm::wire::codec::readOptional<double>(_buf);
        obj.warm_up = gm::wire::codec::readOptional<bool>(_buf);
        obj.dimension_names = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.dimension_values = gm::wire::codec::readOptional<std::vector<double>>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxSessionInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxSessionInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.session);
        gm::wire::codec::writeValue(_buf, obj.ready);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.input_count);
        gm::wire::codec::writeValue(_buf, obj.output_count);
        gm::wire::codec::writeValue(_buf, obj.accelerator);
        gm::wire::codec::writeValue(_buf, obj.accelerator_name);
        gm::wire::codec::writeValue(_buf, obj.fallback_reason);
        gm::wire::codec::writeValue(_buf, obj.node_count);
        gm::wire::codec::writeValue(_buf, obj.accelerated_nodes);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.load_ms);
        gm::wire::codec::writeValue(_buf, obj.warm_up_ms);
        gm::wire::codec::writeValue(_buf, obj.producer);
        gm::wire::codec::writeValue(_buf, obj.graph_name);
        gm::wire::codec::writeValue(_buf, obj.description);
        gm::wire::codec::writeValue(_buf, obj.model_version);
        gm::wire::codec::writeValue(_buf, obj.metadata_keys);
    }

    template<>
    inline gm_structs::OnnxSessionInfo readValue<gm_structs::OnnxSessionInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxSessionInfo obj;
        obj.session = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.ready = gm::wire::codec::readValue<bool>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.input_count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.output_count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.accelerator = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.accelerator_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.fallback_reason = gm::wire::codec::readValue<std::string>(_buf);
        obj.node_count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.accelerated_nodes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.threads = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.load_ms = gm::wire::codec::readValue<double>(_buf);
        obj.warm_up_ms = gm::wire::codec::readValue<double>(_buf);
        obj.producer = gm::wire::codec::readValue<std::string>(_buf);
        obj.graph_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.description = gm::wire::codec::readValue<std::string>(_buf);
        obj.model_version = gm::wire::codec::readValue<double>(_buf);
        obj.metadata_keys = gm::wire::codec::readVector<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxValueInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxValueInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.found);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.tensor_type);
        gm::wire::codec::writeValue(_buf, obj.shape);
        gm::wire::codec::writeValue(_buf, obj.dimension_names);
    }

    template<>
    inline gm_structs::OnnxValueInfo readValue<gm_structs::OnnxValueInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxValueInfo obj;
        obj.found = gm::wire::codec::readValue<bool>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.tensor_type = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.shape = gm::wire::codec::readVector<double>(_buf);
        obj.dimension_names = gm::wire::codec::readVector<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxSessionStats>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxSessionStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.waiting);
        gm::wire::codec::writeValue(_buf, obj.run_count);
        gm::wire::codec::writeValue(_buf, obj.failed_count);
        gm::wire::codec::writeValue(_buf, obj.last_ms);
        gm::wire::codec::writeValue(_buf, obj.average_ms);
        gm::wire::codec::writeValue(_buf, obj.best_ms);
        gm::wire::codec::writeValue(_buf, obj.worst_ms);
    }

    template<>
    inline gm_structs::OnnxSessionStats readValue<gm_structs::OnnxSessionStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxSessionStats obj;
        obj.waiting = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.run_count = gm::wire::codec::readValue<double>(_buf);
        obj.failed_count = gm::wire::codec::readValue<double>(_buf);
        obj.last_ms = gm::wire::codec::readValue<double>(_buf);
        obj.average_ms = gm::wire::codec::readValue<double>(_buf);
        obj.best_ms = gm::wire::codec::readValue<double>(_buf);
        obj.worst_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxTensorInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxTensorInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.tensor);
        gm::wire::codec::writeValue(_buf, obj.valid);
        gm::wire::codec::writeValue(_buf, obj.tensor_type);
        gm::wire::codec::writeValue(_buf, obj.shape);
        gm::wire::codec::writeValue(_buf, obj.element_count);
        gm::wire::codec::writeValue(_buf, obj.element_bytes);
        gm::wire::codec::writeValue(_buf, obj.byte_size);
    }

    template<>
    inline gm_structs::OnnxTensorInfo readValue<gm_structs::OnnxTensorInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxTensorInfo obj;
        obj.tensor = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.valid = gm::wire::codec::readValue<bool>(_buf);
        obj.tensor_type = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.shape = gm::wire::codec::readVector<double>(_buf);
        obj.element_count = gm::wire::codec::readValue<double>(_buf);
        obj.element_bytes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.byte_size = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxRunOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxRunOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.input_names);
        gm::wire::codec::writeValue(_buf, obj.output_names);
        gm::wire::codec::writeValue(_buf, obj.output_tensors);
    }

    template<>
    inline gm_structs::OnnxRunOptions readValue<gm_structs::OnnxRunOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxRunOptions obj;
        obj.input_names = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.output_names = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.output_tensors = gm::wire::codec::readOptional<std::vector<std::int32_t>>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxResult>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.run);
        gm::wire::codec::writeValue(_buf, obj.session);
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.outputs);
        gm::wire::codec::writeValue(_buf, obj.output_names);
        gm::wire::codec::writeValue(_buf, obj.wait_ms);
        gm::wire::codec::writeValue(_buf, obj.run_ms);
    }

    template<>
    inline gm_structs::OnnxResult readValue<gm_structs::OnnxResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxResult obj;
        obj.run = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.session = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.outputs = gm::wire::codec::readVector<std::int32_t>(_buf);
        obj.output_names = gm::wire::codec::readVector<std::string>(_buf);
        obj.wait_ms = gm::wire::codec::readValue<double>(_buf);
        obj.run_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxStats>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sessions);
        gm::wire::codec::writeValue(_buf, obj.tensors);
        gm::wire::codec::writeValue(_buf, obj.tensor_bytes);
        gm::wire::codec::writeValue(_buf, obj.runs);
    }

    template<>
    inline gm_structs::OnnxStats readValue<gm_structs::OnnxStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxStats obj;
        obj.sessions = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.tensors = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.tensor_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.runs = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxImageOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxImageOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.fit);
        gm::wire::codec::writeValue(_buf, obj.layout);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.tensor_type);
        gm::wire::codec::writeValue(_buf, obj.scale);
        gm::wire::codec::writeValue(_buf, obj.mean_value);
        gm::wire::codec::writeValue(_buf, obj.deviation);
        gm::wire::codec::writeValue(_buf, obj.pad_colour);
        gm::wire::codec::writeValue(_buf, obj.source_x);
        gm::wire::codec::writeValue(_buf, obj.source_y);
        gm::wire::codec::writeValue(_buf, obj.source_width);
        gm::wire::codec::writeValue(_buf, obj.source_height);
        gm::wire::codec::writeValue(_buf, obj.smooth);
    }

    template<>
    inline gm_structs::OnnxImageOptions readValue<gm_structs::OnnxImageOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxImageOptions obj;
        obj.width = gm::wire::codec::readOptional<double>(_buf);
        obj.height = gm::wire::codec::readOptional<double>(_buf);
        obj.fit = gm::wire::codec::readOptional<double>(_buf);
        obj.layout = gm::wire::codec::readOptional<double>(_buf);
        obj.channels = gm::wire::codec::readOptional<double>(_buf);
        obj.tensor_type = gm::wire::codec::readOptional<double>(_buf);
        obj.scale = gm::wire::codec::readOptional<double>(_buf);
        obj.mean_value = gm::wire::codec::readOptional<std::vector<double>>(_buf);
        obj.deviation = gm::wire::codec::readOptional<std::vector<double>>(_buf);
        obj.pad_colour = gm::wire::codec::readOptional<double>(_buf);
        obj.source_x = gm::wire::codec::readOptional<double>(_buf);
        obj.source_y = gm::wire::codec::readOptional<double>(_buf);
        obj.source_width = gm::wire::codec::readOptional<double>(_buf);
        obj.source_height = gm::wire::codec::readOptional<double>(_buf);
        obj.smooth = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxPictureOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxPictureOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.layout);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.scale);
        gm::wire::codec::writeValue(_buf, obj.mean_value);
        gm::wire::codec::writeValue(_buf, obj.deviation);
        gm::wire::codec::writeValue(_buf, obj.stretch_range);
        gm::wire::codec::writeValue(_buf, obj.invert);
        gm::wire::codec::writeValue(_buf, obj.palette);
        gm::wire::codec::writeValue(_buf, obj.only_alpha);
        gm::wire::codec::writeValue(_buf, obj.index);
    }

    template<>
    inline gm_structs::OnnxPictureOptions readValue<gm_structs::OnnxPictureOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxPictureOptions obj;
        obj.width = gm::wire::codec::readOptional<double>(_buf);
        obj.height = gm::wire::codec::readOptional<double>(_buf);
        obj.layout = gm::wire::codec::readOptional<double>(_buf);
        obj.channels = gm::wire::codec::readOptional<double>(_buf);
        obj.scale = gm::wire::codec::readOptional<double>(_buf);
        obj.mean_value = gm::wire::codec::readOptional<std::vector<double>>(_buf);
        obj.deviation = gm::wire::codec::readOptional<std::vector<double>>(_buf);
        obj.stretch_range = gm::wire::codec::readOptional<bool>(_buf);
        obj.invert = gm::wire::codec::readOptional<bool>(_buf);
        obj.palette = gm::wire::codec::readOptional<double>(_buf);
        obj.only_alpha = gm::wire::codec::readOptional<bool>(_buf);
        obj.index = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxImageFit>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxImageFit& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.scale_x);
        gm::wire::codec::writeValue(_buf, obj.scale_y);
        gm::wire::codec::writeValue(_buf, obj.offset_x);
        gm::wire::codec::writeValue(_buf, obj.offset_y);
    }

    template<>
    inline gm_structs::OnnxImageFit readValue<gm_structs::OnnxImageFit>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxImageFit obj;
        obj.scale_x = gm::wire::codec::readValue<double>(_buf);
        obj.scale_y = gm::wire::codec::readValue<double>(_buf);
        obj.offset_x = gm::wire::codec::readValue<double>(_buf);
        obj.offset_y = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxAudioOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxAudioOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.sample_type);
        gm::wire::codec::writeValue(_buf, obj.target_rate);
        gm::wire::codec::writeValue(_buf, obj.length);
        gm::wire::codec::writeValue(_buf, obj.normalize);
        gm::wire::codec::writeValue(_buf, obj.flat);
    }

    template<>
    inline gm_structs::OnnxAudioOptions readValue<gm_structs::OnnxAudioOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxAudioOptions obj;
        obj.sample_rate = gm::wire::codec::readOptional<double>(_buf);
        obj.channels = gm::wire::codec::readOptional<double>(_buf);
        obj.sample_type = gm::wire::codec::readOptional<double>(_buf);
        obj.target_rate = gm::wire::codec::readOptional<double>(_buf);
        obj.length = gm::wire::codec::readOptional<double>(_buf);
        obj.normalize = gm::wire::codec::readOptional<bool>(_buf);
        obj.flat = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxMelOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxMelOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.fft_size);
        gm::wire::codec::writeValue(_buf, obj.window_size);
        gm::wire::codec::writeValue(_buf, obj.hop_size);
        gm::wire::codec::writeValue(_buf, obj.mel_count);
        gm::wire::codec::writeValue(_buf, obj.low_hz);
        gm::wire::codec::writeValue(_buf, obj.high_hz);
        gm::wire::codec::writeValue(_buf, obj.mel_scale);
        gm::wire::codec::writeValue(_buf, obj.area_norm);
        gm::wire::codec::writeValue(_buf, obj.spectrum_power);
        gm::wire::codec::writeValue(_buf, obj.logarithm);
        gm::wire::codec::writeValue(_buf, obj.log_floor);
        gm::wire::codec::writeValue(_buf, obj.center);
        gm::wire::codec::writeValue(_buf, obj.time_first);
        gm::wire::codec::writeValue(_buf, obj.mfcc_count);
    }

    template<>
    inline gm_structs::OnnxMelOptions readValue<gm_structs::OnnxMelOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxMelOptions obj;
        obj.sample_rate = gm::wire::codec::readOptional<double>(_buf);
        obj.fft_size = gm::wire::codec::readOptional<double>(_buf);
        obj.window_size = gm::wire::codec::readOptional<double>(_buf);
        obj.hop_size = gm::wire::codec::readOptional<double>(_buf);
        obj.mel_count = gm::wire::codec::readOptional<double>(_buf);
        obj.low_hz = gm::wire::codec::readOptional<double>(_buf);
        obj.high_hz = gm::wire::codec::readOptional<double>(_buf);
        obj.mel_scale = gm::wire::codec::readOptional<double>(_buf);
        obj.area_norm = gm::wire::codec::readOptional<bool>(_buf);
        obj.spectrum_power = gm::wire::codec::readOptional<double>(_buf);
        obj.logarithm = gm::wire::codec::readOptional<double>(_buf);
        obj.log_floor = gm::wire::codec::readOptional<double>(_buf);
        obj.center = gm::wire::codec::readOptional<bool>(_buf);
        obj.time_first = gm::wire::codec::readOptional<bool>(_buf);
        obj.mfcc_count = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxRange>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxRange& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.minimum);
        gm::wire::codec::writeValue(_buf, obj.maximum);
        gm::wire::codec::writeValue(_buf, obj.average);
        gm::wire::codec::writeValue(_buf, obj.minimum_index);
        gm::wire::codec::writeValue(_buf, obj.maximum_index);
    }

    template<>
    inline gm_structs::OnnxRange readValue<gm_structs::OnnxRange>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxRange obj;
        obj.minimum = gm::wire::codec::readValue<double>(_buf);
        obj.maximum = gm::wire::codec::readValue<double>(_buf);
        obj.average = gm::wire::codec::readValue<double>(_buf);
        obj.minimum_index = gm::wire::codec::readValue<double>(_buf);
        obj.maximum_index = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxTopK>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxTopK& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.indices);
        gm::wire::codec::writeValue(_buf, obj.values);
    }

    template<>
    inline gm_structs::OnnxTopK readValue<gm_structs::OnnxTopK>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxTopK obj;
        obj.indices = gm::wire::codec::readVector<double>(_buf);
        obj.values = gm::wire::codec::readVector<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxBoxOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxBoxOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.box_format);
        gm::wire::codec::writeValue(_buf, obj.score_threshold);
        gm::wire::codec::writeValue(_buf, obj.overlap_threshold);
        gm::wire::codec::writeValue(_buf, obj.max_boxes);
        gm::wire::codec::writeValue(_buf, obj.classes_first);
        gm::wire::codec::writeValue(_buf, obj.any_class);
    }

    template<>
    inline gm_structs::OnnxBoxOptions readValue<gm_structs::OnnxBoxOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxBoxOptions obj;
        obj.box_format = gm::wire::codec::readOptional<double>(_buf);
        obj.score_threshold = gm::wire::codec::readOptional<double>(_buf);
        obj.overlap_threshold = gm::wire::codec::readOptional<double>(_buf);
        obj.max_boxes = gm::wire::codec::readOptional<double>(_buf);
        obj.classes_first = gm::wire::codec::readOptional<bool>(_buf);
        obj.any_class = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxBox>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxBox& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.left);
        gm::wire::codec::writeValue(_buf, obj.top);
        gm::wire::codec::writeValue(_buf, obj.box_width);
        gm::wire::codec::writeValue(_buf, obj.box_height);
        gm::wire::codec::writeValue(_buf, obj.confidence);
        gm::wire::codec::writeValue(_buf, obj.class_index);
        gm::wire::codec::writeValue(_buf, obj.box_index);
    }

    template<>
    inline gm_structs::OnnxBox readValue<gm_structs::OnnxBox>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxBox obj;
        obj.left = gm::wire::codec::readValue<double>(_buf);
        obj.top = gm::wire::codec::readValue<double>(_buf);
        obj.box_width = gm::wire::codec::readValue<double>(_buf);
        obj.box_height = gm::wire::codec::readValue<double>(_buf);
        obj.confidence = gm::wire::codec::readValue<double>(_buf);
        obj.class_index = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.box_index = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OnnxBoxes>(gm::byteio::IByteWriter& _buf, const gm_structs::OnnxBoxes& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.boxes);
    }

    template<>
    inline gm_structs::OnnxBoxes readValue<gm_structs::OnnxBoxes>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OnnxBoxes obj;
        obj.boxes = gm::wire::codec::readVector<gm_structs::OnnxBox>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::OnnxSessionOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxSessionInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxValueInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxSessionStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxTensorInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxRunOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxImageOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxPictureOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxImageFit>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxAudioOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 11;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxMelOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 12;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxRange>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 13;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxTopK>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 14;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxBoxOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 15;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxBox>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 16;
    };

    template<>
    struct gm_struct_traits<gm_structs::OnnxBoxes>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 17;
    };

}

std::string onnx_get_version();
std::string onnx_get_runtime_version();
std::int32_t onnx_get_availability();
bool onnx_has_accelerator(std::int32_t accelerator);
std::string onnx_get_accelerator_name(std::int32_t accelerator);
std::int32_t onnx_shutdown();
std::string onnx_last_error();
gm_structs::OnnxStats onnx_get_stats();
std::int32_t onnx_session_load(std::string_view path, const std::optional<gm_structs::OnnxSessionOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t onnx_session_load_buffer(gm::wire::GMBuffer model, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::OnnxSessionOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t onnx_session_free(std::int32_t session);
bool onnx_session_is_ready(std::int32_t session);
gm_structs::OnnxSessionInfo onnx_session_get_info(std::int32_t session);
gm_structs::OnnxValueInfo onnx_session_get_input(std::int32_t session, std::int32_t index);
gm_structs::OnnxValueInfo onnx_session_get_output(std::int32_t session, std::int32_t index);
std::string onnx_session_get_metadata(std::int32_t session, std::string_view key);
gm_structs::OnnxSessionStats onnx_session_get_stats(std::int32_t session);
std::int32_t onnx_run(std::int32_t session, const std::vector<std::int32_t>& inputs, const std::optional<gm_structs::OnnxRunOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t onnx_run_cancel(std::int32_t run);
std::int32_t onnx_session_cancel(std::int32_t session);
bool onnx_run_is_active(std::int32_t run);
std::int32_t onnx_tensor_create(std::int32_t tensor_type, const std::vector<double>& shape);
std::int32_t onnx_tensor_free(std::int32_t tensor);
std::int32_t onnx_tensor_free_all();
bool onnx_tensor_is_valid(std::int32_t tensor);
gm_structs::OnnxTensorInfo onnx_tensor_get_info(std::int32_t tensor);
std::int32_t onnx_tensor_write(std::int32_t tensor, double first, double count, gm::wire::GMBuffer source, std::int32_t offset, std::int32_t source_type);
std::int32_t onnx_tensor_read(std::int32_t tensor, double first, double count, gm::wire::GMBuffer target, std::int32_t offset, std::int32_t target_type);
double onnx_tensor_get(std::int32_t tensor, double index);
std::int32_t onnx_tensor_set(std::int32_t tensor, double index, double value);
std::int32_t onnx_tensor_fill(std::int32_t tensor, double value);
std::int32_t onnx_tensor_reshape(std::int32_t tensor, const std::vector<double>& shape);
std::int32_t onnx_tensor_slice(std::int32_t tensor, std::int32_t axis, double start, double length);
std::int32_t onnx_tensor_transpose(std::int32_t tensor, const std::vector<std::int32_t>& axes);
std::int32_t onnx_tensor_convert(std::int32_t tensor, std::int32_t tensor_type);
std::int32_t onnx_tensor_softmax(std::int32_t tensor, std::int32_t axis);
std::int32_t onnx_tensor_sigmoid(std::int32_t tensor);
std::int32_t onnx_tensor_scale(std::int32_t tensor, double multiply, double add);
std::int32_t onnx_tensor_argmax(std::int32_t tensor, std::int32_t axis);
gm_structs::OnnxRange onnx_tensor_get_range(std::int32_t tensor);
gm_structs::OnnxTopK onnx_tensor_top_k(std::int32_t tensor, std::int32_t count);
gm_structs::OnnxBoxes onnx_nms(std::int32_t boxes, std::int32_t scores, const std::optional<gm_structs::OnnxBoxOptions>& options);
std::int32_t onnx_tensor_from_image(gm::wire::GMBuffer pixels, std::int32_t offset, std::int32_t width, std::int32_t height, const std::optional<gm_structs::OnnxImageOptions>& options);
std::int32_t onnx_tensor_to_image(std::int32_t tensor, gm::wire::GMBuffer pixels, std::int32_t offset, const std::optional<gm_structs::OnnxPictureOptions>& options);
gm_structs::OnnxImageFit onnx_image_get_fit(double width, double height, double model_width, double model_height, std::int32_t fit);
std::int32_t onnx_tensor_from_audio(gm::wire::GMBuffer samples, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::OnnxAudioOptions>& options);
std::int32_t onnx_tensor_from_wav(gm::wire::GMBuffer file, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::OnnxAudioOptions>& options);
std::int32_t onnx_tensor_to_audio(std::int32_t tensor, gm::wire::GMBuffer samples, std::int32_t offset);
std::int32_t onnx_tensor_mel(std::int32_t tensor, const std::optional<gm_structs::OnnxMelOptions>& options);
