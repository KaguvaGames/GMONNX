// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum OnnxStatus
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
}

enum OnnxType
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
}

enum OnnxAccelerator
{
    Processor = 0,
    Hardware = 1,
    Fastest = 2,
    CoreML = 10,
    DirectML = 11,
    NNAPI = 12,
    XNNPACK = 13,
    WebGPU = 14
}

enum OnnxLayout
{
    PlanesFirst = 0,
    PlanesLast = 1
}

enum OnnxChannels
{
    RGB = 0,
    BGR = 1,
    Gray = 2,
    RGBA = 3,
    Alpha = 4
}

enum OnnxFit
{
    Stretch = 0,
    Cover = 1,
    Contain = 2
}

enum OnnxPalette
{
    Gray = 0,
    Heat = 1,
    Ocean = 2,
    Rainbow = 3
}

enum OnnxBoxFormat
{
    Corners = 0,
    Center = 1,
    Size = 2
}

enum OnnxMelScale
{
    HTK = 0,
    Slaney = 1
}

enum OnnxLogarithm
{
    None = 0,
    Natural = 1,
    Ten = 2,
    Decibel = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.OnnxSessionOptions}
 */
function OnnxSessionOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2101963956;

    self.accelerator = undefined;
    self.allow_fallback = undefined;
    self.threads = undefined;
    self.warm_up = undefined;
    self.dimension_names = undefined;
    self.dimension_values = undefined;

}

/**
 * @returns {Struct.OnnxSessionInfo}
 */
function OnnxSessionInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3462725730;

    self.session = undefined;
    self.ready = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.input_count = undefined;
    self.output_count = undefined;
    self.accelerator = undefined;
    self.accelerator_name = undefined;
    self.fallback_reason = undefined;
    self.node_count = undefined;
    self.accelerated_nodes = undefined;
    self.threads = undefined;
    self.load_ms = undefined;
    self.warm_up_ms = undefined;
    self.producer = undefined;
    self.graph_name = undefined;
    self.description = undefined;
    self.model_version = undefined;
    self.metadata_keys = undefined;

}

/**
 * @returns {Struct.OnnxValueInfo}
 */
function OnnxValueInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2559392739;

    self.found = undefined;
    self.name = undefined;
    self.tensor_type = undefined;
    self.shape = undefined;
    self.dimension_names = undefined;

}

/**
 * @returns {Struct.OnnxSessionStats}
 */
function OnnxSessionStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 221415801;

    self.waiting = undefined;
    self.run_count = undefined;
    self.failed_count = undefined;
    self.last_ms = undefined;
    self.average_ms = undefined;
    self.best_ms = undefined;
    self.worst_ms = undefined;

}

/**
 * @returns {Struct.OnnxTensorInfo}
 */
function OnnxTensorInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1416371211;

    self.tensor = undefined;
    self.valid = undefined;
    self.tensor_type = undefined;
    self.shape = undefined;
    self.element_count = undefined;
    self.element_bytes = undefined;
    self.byte_size = undefined;

}

/**
 * @returns {Struct.OnnxRunOptions}
 */
function OnnxRunOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 629643771;

    self.input_names = undefined;
    self.output_names = undefined;
    self.output_tensors = undefined;

}

/**
 * @returns {Struct.OnnxResult}
 */
function OnnxResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 86685711;

    self.run = undefined;
    self.session = undefined;
    self.success = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.outputs = undefined;
    self.output_names = undefined;
    self.wait_ms = undefined;
    self.run_ms = undefined;

}

/**
 * @returns {Struct.OnnxStats}
 */
function OnnxStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 468043741;

    self.sessions = undefined;
    self.tensors = undefined;
    self.tensor_bytes = undefined;
    self.runs = undefined;

}

/**
 * @returns {Struct.OnnxImageOptions}
 */
function OnnxImageOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2426349359;

    self.width = undefined;
    self.height = undefined;
    self.fit = undefined;
    self.layout = undefined;
    self.channels = undefined;
    self.tensor_type = undefined;
    self.scale = undefined;
    self.mean_value = undefined;
    self.deviation = undefined;
    self.pad_colour = undefined;
    self.source_x = undefined;
    self.source_y = undefined;
    self.source_width = undefined;
    self.source_height = undefined;
    self.smooth = undefined;

}

/**
 * @returns {Struct.OnnxPictureOptions}
 */
function OnnxPictureOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2911891186;

    self.width = undefined;
    self.height = undefined;
    self.layout = undefined;
    self.channels = undefined;
    self.scale = undefined;
    self.mean_value = undefined;
    self.deviation = undefined;
    self.stretch_range = undefined;
    self.invert = undefined;
    self.palette = undefined;
    self.only_alpha = undefined;
    self.index = undefined;

}

/**
 * @returns {Struct.OnnxImageFit}
 */
function OnnxImageFit() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1370126058;

    self.scale_x = undefined;
    self.scale_y = undefined;
    self.offset_x = undefined;
    self.offset_y = undefined;

}

/**
 * @returns {Struct.OnnxAudioOptions}
 */
function OnnxAudioOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2900627550;

    self.sample_rate = undefined;
    self.channels = undefined;
    self.sample_type = undefined;
    self.target_rate = undefined;
    self.length = undefined;
    self.normalize = undefined;
    self.flat = undefined;

}

/**
 * @returns {Struct.OnnxMelOptions}
 */
function OnnxMelOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 199391022;

    self.sample_rate = undefined;
    self.fft_size = undefined;
    self.window_size = undefined;
    self.hop_size = undefined;
    self.mel_count = undefined;
    self.low_hz = undefined;
    self.high_hz = undefined;
    self.mel_scale = undefined;
    self.area_norm = undefined;
    self.spectrum_power = undefined;
    self.logarithm = undefined;
    self.log_floor = undefined;
    self.center = undefined;
    self.time_first = undefined;
    self.mfcc_count = undefined;

}

/**
 * @returns {Struct.OnnxRange}
 */
function OnnxRange() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2722997107;

    self.minimum = undefined;
    self.maximum = undefined;
    self.average = undefined;
    self.minimum_index = undefined;
    self.maximum_index = undefined;

}

/**
 * @returns {Struct.OnnxTopK}
 */
function OnnxTopK() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 544570574;

    self.indices = undefined;
    self.values = undefined;

}

/**
 * @returns {Struct.OnnxBoxOptions}
 */
function OnnxBoxOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3482569863;

    self.box_format = undefined;
    self.score_threshold = undefined;
    self.overlap_threshold = undefined;
    self.max_boxes = undefined;
    self.classes_first = undefined;
    self.any_class = undefined;

}

/**
 * @returns {Struct.OnnxBox}
 */
function OnnxBox() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2400486163;

    self.left = undefined;
    self.top = undefined;
    self.box_width = undefined;
    self.box_height = undefined;
    self.confidence = undefined;
    self.class_index = undefined;
    self.box_index = undefined;

}

/**
 * @returns {Struct.OnnxBoxes}
 */
function OnnxBoxes() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4026272931;

    self.boxes = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __OnnxSessionOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxSessionOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxSessionOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: accelerator, type: optional<Float64>
        if (is_undefined(self.accelerator))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.accelerator)) show_error($"{_where} :: self.accelerator expected number", true);
            buffer_write(_buffer, buffer_f64, self.accelerator);
        }

        // field: allow_fallback, type: optional<Bool>
        if (is_undefined(self.allow_fallback))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.allow_fallback)) show_error($"{_where} :: self.allow_fallback expected bool", true);
            buffer_write(_buffer, buffer_bool, self.allow_fallback);
        }

        // field: threads, type: optional<Float64>
        if (is_undefined(self.threads))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
            buffer_write(_buffer, buffer_f64, self.threads);
        }

        // field: warm_up, type: optional<Bool>
        if (is_undefined(self.warm_up))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.warm_up)) show_error($"{_where} :: self.warm_up expected bool", true);
            buffer_write(_buffer, buffer_bool, self.warm_up);
        }

        // field: dimension_names, type: optional<String[]>
        if (is_undefined(self.dimension_names))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.dimension_names)) show_error($"{_where} :: self.dimension_names expected array", true);
            var __length__ = array_length(self.dimension_names);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.dimension_names[_i])) show_error($"{_where} :: self.dimension_names[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.dimension_names[_i]));
                buffer_write(_buffer, buffer_string, self.dimension_names[_i]);
            }
        }

        // field: dimension_values, type: optional<Float64[]>
        if (is_undefined(self.dimension_values))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.dimension_values)) show_error($"{_where} :: self.dimension_values expected array", true);
            var __length__ = array_length(self.dimension_values);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_numeric(self.dimension_values[_i])) show_error($"{_where} :: self.dimension_values[_i] expected number", true);
                buffer_write(_buffer, buffer_f64, self.dimension_values[_i]);
            }
        }

    }
}

/**
 * @func __OnnxSessionOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxSessionOptions}
 * @ignore
 */
function __OnnxSessionOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxSessionOptions();
    with (_inst)
    {
        // field: accelerator, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.accelerator = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.accelerator = undefined;
        }

        // field: allow_fallback, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.allow_fallback = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.allow_fallback = undefined;
        }

        // field: threads, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.threads = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.threads = undefined;
        }

        // field: warm_up, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.warm_up = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.warm_up = undefined;
        }

        // field: dimension_names, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.dimension_names = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.dimension_names[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.dimension_names = undefined;
        }

        // field: dimension_values, type: optional<Float64[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.dimension_values = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.dimension_values[_i] = buffer_read(_buffer, buffer_f64);
            }
        }
        else
        {
            self.dimension_values = undefined;
        }

    }

    return _inst;
}

/**
 * @func __OnnxSessionInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxSessionInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxSessionInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: session, type: Int32
        if (!is_numeric(self.session)) show_error($"{_where} :: self.session expected number", true);
        buffer_write(_buffer, buffer_s32, self.session);

        // field: ready, type: Bool
        if (!is_bool(self.ready)) show_error($"{_where} :: self.ready expected bool", true);
        buffer_write(_buffer, buffer_bool, self.ready);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.error_message));
        buffer_write(_buffer, buffer_string, self.error_message);

        // field: input_count, type: Int32
        if (!is_numeric(self.input_count)) show_error($"{_where} :: self.input_count expected number", true);
        buffer_write(_buffer, buffer_s32, self.input_count);

        // field: output_count, type: Int32
        if (!is_numeric(self.output_count)) show_error($"{_where} :: self.output_count expected number", true);
        buffer_write(_buffer, buffer_s32, self.output_count);

        // field: accelerator, type: Int32
        if (!is_numeric(self.accelerator)) show_error($"{_where} :: self.accelerator expected number", true);
        buffer_write(_buffer, buffer_s32, self.accelerator);

        // field: accelerator_name, type: String
        if (!is_string(self.accelerator_name)) show_error($"{_where} :: self.accelerator_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.accelerator_name));
        buffer_write(_buffer, buffer_string, self.accelerator_name);

        // field: fallback_reason, type: String
        if (!is_string(self.fallback_reason)) show_error($"{_where} :: self.fallback_reason expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.fallback_reason));
        buffer_write(_buffer, buffer_string, self.fallback_reason);

        // field: node_count, type: Int32
        if (!is_numeric(self.node_count)) show_error($"{_where} :: self.node_count expected number", true);
        buffer_write(_buffer, buffer_s32, self.node_count);

        // field: accelerated_nodes, type: Int32
        if (!is_numeric(self.accelerated_nodes)) show_error($"{_where} :: self.accelerated_nodes expected number", true);
        buffer_write(_buffer, buffer_s32, self.accelerated_nodes);

        // field: threads, type: Int32
        if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
        buffer_write(_buffer, buffer_s32, self.threads);

        // field: load_ms, type: Float64
        if (!is_numeric(self.load_ms)) show_error($"{_where} :: self.load_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.load_ms);

        // field: warm_up_ms, type: Float64
        if (!is_numeric(self.warm_up_ms)) show_error($"{_where} :: self.warm_up_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.warm_up_ms);

        // field: producer, type: String
        if (!is_string(self.producer)) show_error($"{_where} :: self.producer expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.producer));
        buffer_write(_buffer, buffer_string, self.producer);

        // field: graph_name, type: String
        if (!is_string(self.graph_name)) show_error($"{_where} :: self.graph_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.graph_name));
        buffer_write(_buffer, buffer_string, self.graph_name);

        // field: description, type: String
        if (!is_string(self.description)) show_error($"{_where} :: self.description expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.description));
        buffer_write(_buffer, buffer_string, self.description);

        // field: model_version, type: Float64
        if (!is_numeric(self.model_version)) show_error($"{_where} :: self.model_version expected number", true);
        buffer_write(_buffer, buffer_f64, self.model_version);

        // field: metadata_keys, type: String[]
        if (!is_array(self.metadata_keys)) show_error($"{_where} :: self.metadata_keys expected array", true);
        var __length__ = array_length(self.metadata_keys);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.metadata_keys[_i])) show_error($"{_where} :: self.metadata_keys[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.metadata_keys[_i]));
            buffer_write(_buffer, buffer_string, self.metadata_keys[_i]);
        }

    }
}

/**
 * @func __OnnxSessionInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxSessionInfo}
 * @ignore
 */
function __OnnxSessionInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxSessionInfo();
    with (_inst)
    {
        // field: session, type: Int32
        self.session = buffer_read(_buffer, buffer_s32);

        // field: ready, type: Bool
        self.ready = bool(buffer_read(_buffer, buffer_bool));

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: input_count, type: Int32
        self.input_count = buffer_read(_buffer, buffer_s32);

        // field: output_count, type: Int32
        self.output_count = buffer_read(_buffer, buffer_s32);

        // field: accelerator, type: Int32
        self.accelerator = buffer_read(_buffer, buffer_s32);

        // field: accelerator_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.accelerator_name = buffer_read(_buffer, buffer_string);

        // field: fallback_reason, type: String
        buffer_read(_buffer, buffer_u32);
        self.fallback_reason = buffer_read(_buffer, buffer_string);

        // field: node_count, type: Int32
        self.node_count = buffer_read(_buffer, buffer_s32);

        // field: accelerated_nodes, type: Int32
        self.accelerated_nodes = buffer_read(_buffer, buffer_s32);

        // field: threads, type: Int32
        self.threads = buffer_read(_buffer, buffer_s32);

        // field: load_ms, type: Float64
        self.load_ms = buffer_read(_buffer, buffer_f64);

        // field: warm_up_ms, type: Float64
        self.warm_up_ms = buffer_read(_buffer, buffer_f64);

        // field: producer, type: String
        buffer_read(_buffer, buffer_u32);
        self.producer = buffer_read(_buffer, buffer_string);

        // field: graph_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.graph_name = buffer_read(_buffer, buffer_string);

        // field: description, type: String
        buffer_read(_buffer, buffer_u32);
        self.description = buffer_read(_buffer, buffer_string);

        // field: model_version, type: Float64
        self.model_version = buffer_read(_buffer, buffer_f64);

        // field: metadata_keys, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.metadata_keys = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.metadata_keys[_i] = buffer_read(_buffer, buffer_string);
        }

    }

    return _inst;
}

/**
 * @func __OnnxValueInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxValueInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxValueInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: found, type: Bool
        if (!is_bool(self.found)) show_error($"{_where} :: self.found expected bool", true);
        buffer_write(_buffer, buffer_bool, self.found);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: tensor_type, type: Int32
        if (!is_numeric(self.tensor_type)) show_error($"{_where} :: self.tensor_type expected number", true);
        buffer_write(_buffer, buffer_s32, self.tensor_type);

        // field: shape, type: Float64[]
        if (!is_array(self.shape)) show_error($"{_where} :: self.shape expected array", true);
        var __length__ = array_length(self.shape);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.shape[_i])) show_error($"{_where} :: self.shape[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.shape[_i]);
        }

        // field: dimension_names, type: String[]
        if (!is_array(self.dimension_names)) show_error($"{_where} :: self.dimension_names expected array", true);
        var __length__ = array_length(self.dimension_names);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.dimension_names[_i])) show_error($"{_where} :: self.dimension_names[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.dimension_names[_i]));
            buffer_write(_buffer, buffer_string, self.dimension_names[_i]);
        }

    }
}

/**
 * @func __OnnxValueInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxValueInfo}
 * @ignore
 */
function __OnnxValueInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxValueInfo();
    with (_inst)
    {
        // field: found, type: Bool
        self.found = bool(buffer_read(_buffer, buffer_bool));

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: tensor_type, type: Int32
        self.tensor_type = buffer_read(_buffer, buffer_s32);

        // field: shape, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.shape = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.shape[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: dimension_names, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.dimension_names = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.dimension_names[_i] = buffer_read(_buffer, buffer_string);
        }

    }

    return _inst;
}

/**
 * @func __OnnxSessionStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxSessionStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxSessionStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: waiting, type: Int32
        if (!is_numeric(self.waiting)) show_error($"{_where} :: self.waiting expected number", true);
        buffer_write(_buffer, buffer_s32, self.waiting);

        // field: run_count, type: Float64
        if (!is_numeric(self.run_count)) show_error($"{_where} :: self.run_count expected number", true);
        buffer_write(_buffer, buffer_f64, self.run_count);

        // field: failed_count, type: Float64
        if (!is_numeric(self.failed_count)) show_error($"{_where} :: self.failed_count expected number", true);
        buffer_write(_buffer, buffer_f64, self.failed_count);

        // field: last_ms, type: Float64
        if (!is_numeric(self.last_ms)) show_error($"{_where} :: self.last_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.last_ms);

        // field: average_ms, type: Float64
        if (!is_numeric(self.average_ms)) show_error($"{_where} :: self.average_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.average_ms);

        // field: best_ms, type: Float64
        if (!is_numeric(self.best_ms)) show_error($"{_where} :: self.best_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.best_ms);

        // field: worst_ms, type: Float64
        if (!is_numeric(self.worst_ms)) show_error($"{_where} :: self.worst_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.worst_ms);

    }
}

/**
 * @func __OnnxSessionStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxSessionStats}
 * @ignore
 */
function __OnnxSessionStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxSessionStats();
    with (_inst)
    {
        // field: waiting, type: Int32
        self.waiting = buffer_read(_buffer, buffer_s32);

        // field: run_count, type: Float64
        self.run_count = buffer_read(_buffer, buffer_f64);

        // field: failed_count, type: Float64
        self.failed_count = buffer_read(_buffer, buffer_f64);

        // field: last_ms, type: Float64
        self.last_ms = buffer_read(_buffer, buffer_f64);

        // field: average_ms, type: Float64
        self.average_ms = buffer_read(_buffer, buffer_f64);

        // field: best_ms, type: Float64
        self.best_ms = buffer_read(_buffer, buffer_f64);

        // field: worst_ms, type: Float64
        self.worst_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OnnxTensorInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxTensorInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxTensorInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: tensor, type: Int32
        if (!is_numeric(self.tensor)) show_error($"{_where} :: self.tensor expected number", true);
        buffer_write(_buffer, buffer_s32, self.tensor);

        // field: valid, type: Bool
        if (!is_bool(self.valid)) show_error($"{_where} :: self.valid expected bool", true);
        buffer_write(_buffer, buffer_bool, self.valid);

        // field: tensor_type, type: Int32
        if (!is_numeric(self.tensor_type)) show_error($"{_where} :: self.tensor_type expected number", true);
        buffer_write(_buffer, buffer_s32, self.tensor_type);

        // field: shape, type: Float64[]
        if (!is_array(self.shape)) show_error($"{_where} :: self.shape expected array", true);
        var __length__ = array_length(self.shape);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.shape[_i])) show_error($"{_where} :: self.shape[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.shape[_i]);
        }

        // field: element_count, type: Float64
        if (!is_numeric(self.element_count)) show_error($"{_where} :: self.element_count expected number", true);
        buffer_write(_buffer, buffer_f64, self.element_count);

        // field: element_bytes, type: Int32
        if (!is_numeric(self.element_bytes)) show_error($"{_where} :: self.element_bytes expected number", true);
        buffer_write(_buffer, buffer_s32, self.element_bytes);

        // field: byte_size, type: Float64
        if (!is_numeric(self.byte_size)) show_error($"{_where} :: self.byte_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.byte_size);

    }
}

/**
 * @func __OnnxTensorInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxTensorInfo}
 * @ignore
 */
function __OnnxTensorInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxTensorInfo();
    with (_inst)
    {
        // field: tensor, type: Int32
        self.tensor = buffer_read(_buffer, buffer_s32);

        // field: valid, type: Bool
        self.valid = bool(buffer_read(_buffer, buffer_bool));

        // field: tensor_type, type: Int32
        self.tensor_type = buffer_read(_buffer, buffer_s32);

        // field: shape, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.shape = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.shape[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: element_count, type: Float64
        self.element_count = buffer_read(_buffer, buffer_f64);

        // field: element_bytes, type: Int32
        self.element_bytes = buffer_read(_buffer, buffer_s32);

        // field: byte_size, type: Float64
        self.byte_size = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OnnxRunOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxRunOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxRunOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: input_names, type: optional<String[]>
        if (is_undefined(self.input_names))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.input_names)) show_error($"{_where} :: self.input_names expected array", true);
            var __length__ = array_length(self.input_names);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.input_names[_i])) show_error($"{_where} :: self.input_names[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.input_names[_i]));
                buffer_write(_buffer, buffer_string, self.input_names[_i]);
            }
        }

        // field: output_names, type: optional<String[]>
        if (is_undefined(self.output_names))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.output_names)) show_error($"{_where} :: self.output_names expected array", true);
            var __length__ = array_length(self.output_names);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.output_names[_i])) show_error($"{_where} :: self.output_names[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.output_names[_i]));
                buffer_write(_buffer, buffer_string, self.output_names[_i]);
            }
        }

        // field: output_tensors, type: optional<Int32[]>
        if (is_undefined(self.output_tensors))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.output_tensors)) show_error($"{_where} :: self.output_tensors expected array", true);
            var __length__ = array_length(self.output_tensors);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_numeric(self.output_tensors[_i])) show_error($"{_where} :: self.output_tensors[_i] expected number", true);
                buffer_write(_buffer, buffer_s32, self.output_tensors[_i]);
            }
        }

    }
}

/**
 * @func __OnnxRunOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxRunOptions}
 * @ignore
 */
function __OnnxRunOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxRunOptions();
    with (_inst)
    {
        // field: input_names, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.input_names = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.input_names[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.input_names = undefined;
        }

        // field: output_names, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.output_names = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.output_names[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.output_names = undefined;
        }

        // field: output_tensors, type: optional<Int32[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.output_tensors = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.output_tensors[_i] = buffer_read(_buffer, buffer_s32);
            }
        }
        else
        {
            self.output_tensors = undefined;
        }

    }

    return _inst;
}

/**
 * @func __OnnxResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: run, type: Int32
        if (!is_numeric(self.run)) show_error($"{_where} :: self.run expected number", true);
        buffer_write(_buffer, buffer_s32, self.run);

        // field: session, type: Int32
        if (!is_numeric(self.session)) show_error($"{_where} :: self.session expected number", true);
        buffer_write(_buffer, buffer_s32, self.session);

        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.error_message));
        buffer_write(_buffer, buffer_string, self.error_message);

        // field: outputs, type: Int32[]
        if (!is_array(self.outputs)) show_error($"{_where} :: self.outputs expected array", true);
        var __length__ = array_length(self.outputs);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.outputs[_i])) show_error($"{_where} :: self.outputs[_i] expected number", true);
            buffer_write(_buffer, buffer_s32, self.outputs[_i]);
        }

        // field: output_names, type: String[]
        if (!is_array(self.output_names)) show_error($"{_where} :: self.output_names expected array", true);
        var __length__ = array_length(self.output_names);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_string(self.output_names[_i])) show_error($"{_where} :: self.output_names[_i] expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.output_names[_i]));
            buffer_write(_buffer, buffer_string, self.output_names[_i]);
        }

        // field: wait_ms, type: Float64
        if (!is_numeric(self.wait_ms)) show_error($"{_where} :: self.wait_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.wait_ms);

        // field: run_ms, type: Float64
        if (!is_numeric(self.run_ms)) show_error($"{_where} :: self.run_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.run_ms);

    }
}

/**
 * @func __OnnxResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxResult}
 * @ignore
 */
function __OnnxResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxResult();
    with (_inst)
    {
        // field: run, type: Int32
        self.run = buffer_read(_buffer, buffer_s32);

        // field: session, type: Int32
        self.session = buffer_read(_buffer, buffer_s32);

        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: outputs, type: Int32[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.outputs = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.outputs[_i] = buffer_read(_buffer, buffer_s32);
        }

        // field: output_names, type: String[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.output_names = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            buffer_read(_buffer, buffer_u32);
            self.output_names[_i] = buffer_read(_buffer, buffer_string);
        }

        // field: wait_ms, type: Float64
        self.wait_ms = buffer_read(_buffer, buffer_f64);

        // field: run_ms, type: Float64
        self.run_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OnnxStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sessions, type: Int32
        if (!is_numeric(self.sessions)) show_error($"{_where} :: self.sessions expected number", true);
        buffer_write(_buffer, buffer_s32, self.sessions);

        // field: tensors, type: Int32
        if (!is_numeric(self.tensors)) show_error($"{_where} :: self.tensors expected number", true);
        buffer_write(_buffer, buffer_s32, self.tensors);

        // field: tensor_bytes, type: Float64
        if (!is_numeric(self.tensor_bytes)) show_error($"{_where} :: self.tensor_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.tensor_bytes);

        // field: runs, type: Int32
        if (!is_numeric(self.runs)) show_error($"{_where} :: self.runs expected number", true);
        buffer_write(_buffer, buffer_s32, self.runs);

    }
}

/**
 * @func __OnnxStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxStats}
 * @ignore
 */
function __OnnxStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxStats();
    with (_inst)
    {
        // field: sessions, type: Int32
        self.sessions = buffer_read(_buffer, buffer_s32);

        // field: tensors, type: Int32
        self.tensors = buffer_read(_buffer, buffer_s32);

        // field: tensor_bytes, type: Float64
        self.tensor_bytes = buffer_read(_buffer, buffer_f64);

        // field: runs, type: Int32
        self.runs = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __OnnxImageOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxImageOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxImageOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: width, type: optional<Float64>
        if (is_undefined(self.width))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
            buffer_write(_buffer, buffer_f64, self.width);
        }

        // field: height, type: optional<Float64>
        if (is_undefined(self.height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
            buffer_write(_buffer, buffer_f64, self.height);
        }

        // field: fit, type: optional<Float64>
        if (is_undefined(self.fit))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.fit)) show_error($"{_where} :: self.fit expected number", true);
            buffer_write(_buffer, buffer_f64, self.fit);
        }

        // field: layout, type: optional<Float64>
        if (is_undefined(self.layout))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.layout)) show_error($"{_where} :: self.layout expected number", true);
            buffer_write(_buffer, buffer_f64, self.layout);
        }

        // field: channels, type: optional<Float64>
        if (is_undefined(self.channels))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
            buffer_write(_buffer, buffer_f64, self.channels);
        }

        // field: tensor_type, type: optional<Float64>
        if (is_undefined(self.tensor_type))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.tensor_type)) show_error($"{_where} :: self.tensor_type expected number", true);
            buffer_write(_buffer, buffer_f64, self.tensor_type);
        }

        // field: scale, type: optional<Float64>
        if (is_undefined(self.scale))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.scale)) show_error($"{_where} :: self.scale expected number", true);
            buffer_write(_buffer, buffer_f64, self.scale);
        }

        // field: mean_value, type: optional<Float64[]>
        if (is_undefined(self.mean_value))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.mean_value)) show_error($"{_where} :: self.mean_value expected array", true);
            var __length__ = array_length(self.mean_value);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_numeric(self.mean_value[_i])) show_error($"{_where} :: self.mean_value[_i] expected number", true);
                buffer_write(_buffer, buffer_f64, self.mean_value[_i]);
            }
        }

        // field: deviation, type: optional<Float64[]>
        if (is_undefined(self.deviation))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.deviation)) show_error($"{_where} :: self.deviation expected array", true);
            var __length__ = array_length(self.deviation);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_numeric(self.deviation[_i])) show_error($"{_where} :: self.deviation[_i] expected number", true);
                buffer_write(_buffer, buffer_f64, self.deviation[_i]);
            }
        }

        // field: pad_colour, type: optional<Float64>
        if (is_undefined(self.pad_colour))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.pad_colour)) show_error($"{_where} :: self.pad_colour expected number", true);
            buffer_write(_buffer, buffer_f64, self.pad_colour);
        }

        // field: source_x, type: optional<Float64>
        if (is_undefined(self.source_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.source_x)) show_error($"{_where} :: self.source_x expected number", true);
            buffer_write(_buffer, buffer_f64, self.source_x);
        }

        // field: source_y, type: optional<Float64>
        if (is_undefined(self.source_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.source_y)) show_error($"{_where} :: self.source_y expected number", true);
            buffer_write(_buffer, buffer_f64, self.source_y);
        }

        // field: source_width, type: optional<Float64>
        if (is_undefined(self.source_width))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.source_width)) show_error($"{_where} :: self.source_width expected number", true);
            buffer_write(_buffer, buffer_f64, self.source_width);
        }

        // field: source_height, type: optional<Float64>
        if (is_undefined(self.source_height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.source_height)) show_error($"{_where} :: self.source_height expected number", true);
            buffer_write(_buffer, buffer_f64, self.source_height);
        }

        // field: smooth, type: optional<Bool>
        if (is_undefined(self.smooth))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.smooth)) show_error($"{_where} :: self.smooth expected bool", true);
            buffer_write(_buffer, buffer_bool, self.smooth);
        }

    }
}

/**
 * @func __OnnxImageOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxImageOptions}
 * @ignore
 */
function __OnnxImageOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxImageOptions();
    with (_inst)
    {
        // field: width, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.width = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.width = undefined;
        }

        // field: height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.height = undefined;
        }

        // field: fit, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fit = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.fit = undefined;
        }

        // field: layout, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.layout = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.layout = undefined;
        }

        // field: channels, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.channels = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.channels = undefined;
        }

        // field: tensor_type, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tensor_type = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.tensor_type = undefined;
        }

        // field: scale, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.scale = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.scale = undefined;
        }

        // field: mean_value, type: optional<Float64[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.mean_value = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.mean_value[_i] = buffer_read(_buffer, buffer_f64);
            }
        }
        else
        {
            self.mean_value = undefined;
        }

        // field: deviation, type: optional<Float64[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.deviation = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.deviation[_i] = buffer_read(_buffer, buffer_f64);
            }
        }
        else
        {
            self.deviation = undefined;
        }

        // field: pad_colour, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.pad_colour = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.pad_colour = undefined;
        }

        // field: source_x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.source_x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.source_x = undefined;
        }

        // field: source_y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.source_y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.source_y = undefined;
        }

        // field: source_width, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.source_width = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.source_width = undefined;
        }

        // field: source_height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.source_height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.source_height = undefined;
        }

        // field: smooth, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.smooth = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.smooth = undefined;
        }

    }

    return _inst;
}

/**
 * @func __OnnxPictureOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxPictureOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxPictureOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: width, type: optional<Float64>
        if (is_undefined(self.width))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
            buffer_write(_buffer, buffer_f64, self.width);
        }

        // field: height, type: optional<Float64>
        if (is_undefined(self.height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
            buffer_write(_buffer, buffer_f64, self.height);
        }

        // field: layout, type: optional<Float64>
        if (is_undefined(self.layout))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.layout)) show_error($"{_where} :: self.layout expected number", true);
            buffer_write(_buffer, buffer_f64, self.layout);
        }

        // field: channels, type: optional<Float64>
        if (is_undefined(self.channels))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
            buffer_write(_buffer, buffer_f64, self.channels);
        }

        // field: scale, type: optional<Float64>
        if (is_undefined(self.scale))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.scale)) show_error($"{_where} :: self.scale expected number", true);
            buffer_write(_buffer, buffer_f64, self.scale);
        }

        // field: mean_value, type: optional<Float64[]>
        if (is_undefined(self.mean_value))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.mean_value)) show_error($"{_where} :: self.mean_value expected array", true);
            var __length__ = array_length(self.mean_value);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_numeric(self.mean_value[_i])) show_error($"{_where} :: self.mean_value[_i] expected number", true);
                buffer_write(_buffer, buffer_f64, self.mean_value[_i]);
            }
        }

        // field: deviation, type: optional<Float64[]>
        if (is_undefined(self.deviation))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.deviation)) show_error($"{_where} :: self.deviation expected array", true);
            var __length__ = array_length(self.deviation);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_numeric(self.deviation[_i])) show_error($"{_where} :: self.deviation[_i] expected number", true);
                buffer_write(_buffer, buffer_f64, self.deviation[_i]);
            }
        }

        // field: stretch_range, type: optional<Bool>
        if (is_undefined(self.stretch_range))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.stretch_range)) show_error($"{_where} :: self.stretch_range expected bool", true);
            buffer_write(_buffer, buffer_bool, self.stretch_range);
        }

        // field: invert, type: optional<Bool>
        if (is_undefined(self.invert))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.invert)) show_error($"{_where} :: self.invert expected bool", true);
            buffer_write(_buffer, buffer_bool, self.invert);
        }

        // field: palette, type: optional<Float64>
        if (is_undefined(self.palette))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.palette)) show_error($"{_where} :: self.palette expected number", true);
            buffer_write(_buffer, buffer_f64, self.palette);
        }

        // field: only_alpha, type: optional<Bool>
        if (is_undefined(self.only_alpha))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.only_alpha)) show_error($"{_where} :: self.only_alpha expected bool", true);
            buffer_write(_buffer, buffer_bool, self.only_alpha);
        }

        // field: index, type: optional<Float64>
        if (is_undefined(self.index))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.index)) show_error($"{_where} :: self.index expected number", true);
            buffer_write(_buffer, buffer_f64, self.index);
        }

    }
}

/**
 * @func __OnnxPictureOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxPictureOptions}
 * @ignore
 */
function __OnnxPictureOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxPictureOptions();
    with (_inst)
    {
        // field: width, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.width = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.width = undefined;
        }

        // field: height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.height = undefined;
        }

        // field: layout, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.layout = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.layout = undefined;
        }

        // field: channels, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.channels = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.channels = undefined;
        }

        // field: scale, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.scale = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.scale = undefined;
        }

        // field: mean_value, type: optional<Float64[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.mean_value = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.mean_value[_i] = buffer_read(_buffer, buffer_f64);
            }
        }
        else
        {
            self.mean_value = undefined;
        }

        // field: deviation, type: optional<Float64[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.deviation = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.deviation[_i] = buffer_read(_buffer, buffer_f64);
            }
        }
        else
        {
            self.deviation = undefined;
        }

        // field: stretch_range, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.stretch_range = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.stretch_range = undefined;
        }

        // field: invert, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.invert = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.invert = undefined;
        }

        // field: palette, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.palette = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.palette = undefined;
        }

        // field: only_alpha, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.only_alpha = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.only_alpha = undefined;
        }

        // field: index, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.index = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.index = undefined;
        }

    }

    return _inst;
}

/**
 * @func __OnnxImageFit_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxImageFit} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxImageFit_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: scale_x, type: Float64
        if (!is_numeric(self.scale_x)) show_error($"{_where} :: self.scale_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.scale_x);

        // field: scale_y, type: Float64
        if (!is_numeric(self.scale_y)) show_error($"{_where} :: self.scale_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.scale_y);

        // field: offset_x, type: Float64
        if (!is_numeric(self.offset_x)) show_error($"{_where} :: self.offset_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.offset_x);

        // field: offset_y, type: Float64
        if (!is_numeric(self.offset_y)) show_error($"{_where} :: self.offset_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.offset_y);

    }
}

/**
 * @func __OnnxImageFit_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxImageFit}
 * @ignore
 */
function __OnnxImageFit_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxImageFit();
    with (_inst)
    {
        // field: scale_x, type: Float64
        self.scale_x = buffer_read(_buffer, buffer_f64);

        // field: scale_y, type: Float64
        self.scale_y = buffer_read(_buffer, buffer_f64);

        // field: offset_x, type: Float64
        self.offset_x = buffer_read(_buffer, buffer_f64);

        // field: offset_y, type: Float64
        self.offset_y = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OnnxAudioOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxAudioOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxAudioOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: optional<Float64>
        if (is_undefined(self.sample_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
            buffer_write(_buffer, buffer_f64, self.sample_rate);
        }

        // field: channels, type: optional<Float64>
        if (is_undefined(self.channels))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
            buffer_write(_buffer, buffer_f64, self.channels);
        }

        // field: sample_type, type: optional<Float64>
        if (is_undefined(self.sample_type))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_type)) show_error($"{_where} :: self.sample_type expected number", true);
            buffer_write(_buffer, buffer_f64, self.sample_type);
        }

        // field: target_rate, type: optional<Float64>
        if (is_undefined(self.target_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.target_rate)) show_error($"{_where} :: self.target_rate expected number", true);
            buffer_write(_buffer, buffer_f64, self.target_rate);
        }

        // field: length, type: optional<Float64>
        if (is_undefined(self.length))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.length)) show_error($"{_where} :: self.length expected number", true);
            buffer_write(_buffer, buffer_f64, self.length);
        }

        // field: normalize, type: optional<Bool>
        if (is_undefined(self.normalize))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.normalize)) show_error($"{_where} :: self.normalize expected bool", true);
            buffer_write(_buffer, buffer_bool, self.normalize);
        }

        // field: flat, type: optional<Bool>
        if (is_undefined(self.flat))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.flat)) show_error($"{_where} :: self.flat expected bool", true);
            buffer_write(_buffer, buffer_bool, self.flat);
        }

    }
}

/**
 * @func __OnnxAudioOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxAudioOptions}
 * @ignore
 */
function __OnnxAudioOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxAudioOptions();
    with (_inst)
    {
        // field: sample_rate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_rate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.sample_rate = undefined;
        }

        // field: channels, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.channels = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.channels = undefined;
        }

        // field: sample_type, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_type = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.sample_type = undefined;
        }

        // field: target_rate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.target_rate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.target_rate = undefined;
        }

        // field: length, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.length = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.length = undefined;
        }

        // field: normalize, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.normalize = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.normalize = undefined;
        }

        // field: flat, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.flat = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.flat = undefined;
        }

    }

    return _inst;
}

/**
 * @func __OnnxMelOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxMelOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxMelOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: optional<Float64>
        if (is_undefined(self.sample_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
            buffer_write(_buffer, buffer_f64, self.sample_rate);
        }

        // field: fft_size, type: optional<Float64>
        if (is_undefined(self.fft_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.fft_size)) show_error($"{_where} :: self.fft_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.fft_size);
        }

        // field: window_size, type: optional<Float64>
        if (is_undefined(self.window_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.window_size)) show_error($"{_where} :: self.window_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.window_size);
        }

        // field: hop_size, type: optional<Float64>
        if (is_undefined(self.hop_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.hop_size)) show_error($"{_where} :: self.hop_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.hop_size);
        }

        // field: mel_count, type: optional<Float64>
        if (is_undefined(self.mel_count))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mel_count)) show_error($"{_where} :: self.mel_count expected number", true);
            buffer_write(_buffer, buffer_f64, self.mel_count);
        }

        // field: low_hz, type: optional<Float64>
        if (is_undefined(self.low_hz))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.low_hz)) show_error($"{_where} :: self.low_hz expected number", true);
            buffer_write(_buffer, buffer_f64, self.low_hz);
        }

        // field: high_hz, type: optional<Float64>
        if (is_undefined(self.high_hz))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.high_hz)) show_error($"{_where} :: self.high_hz expected number", true);
            buffer_write(_buffer, buffer_f64, self.high_hz);
        }

        // field: mel_scale, type: optional<Float64>
        if (is_undefined(self.mel_scale))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mel_scale)) show_error($"{_where} :: self.mel_scale expected number", true);
            buffer_write(_buffer, buffer_f64, self.mel_scale);
        }

        // field: area_norm, type: optional<Bool>
        if (is_undefined(self.area_norm))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.area_norm)) show_error($"{_where} :: self.area_norm expected bool", true);
            buffer_write(_buffer, buffer_bool, self.area_norm);
        }

        // field: spectrum_power, type: optional<Float64>
        if (is_undefined(self.spectrum_power))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.spectrum_power)) show_error($"{_where} :: self.spectrum_power expected number", true);
            buffer_write(_buffer, buffer_f64, self.spectrum_power);
        }

        // field: logarithm, type: optional<Float64>
        if (is_undefined(self.logarithm))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.logarithm)) show_error($"{_where} :: self.logarithm expected number", true);
            buffer_write(_buffer, buffer_f64, self.logarithm);
        }

        // field: log_floor, type: optional<Float64>
        if (is_undefined(self.log_floor))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.log_floor)) show_error($"{_where} :: self.log_floor expected number", true);
            buffer_write(_buffer, buffer_f64, self.log_floor);
        }

        // field: center, type: optional<Bool>
        if (is_undefined(self.center))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.center)) show_error($"{_where} :: self.center expected bool", true);
            buffer_write(_buffer, buffer_bool, self.center);
        }

        // field: time_first, type: optional<Bool>
        if (is_undefined(self.time_first))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.time_first)) show_error($"{_where} :: self.time_first expected bool", true);
            buffer_write(_buffer, buffer_bool, self.time_first);
        }

        // field: mfcc_count, type: optional<Float64>
        if (is_undefined(self.mfcc_count))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mfcc_count)) show_error($"{_where} :: self.mfcc_count expected number", true);
            buffer_write(_buffer, buffer_f64, self.mfcc_count);
        }

    }
}

/**
 * @func __OnnxMelOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxMelOptions}
 * @ignore
 */
function __OnnxMelOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxMelOptions();
    with (_inst)
    {
        // field: sample_rate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_rate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.sample_rate = undefined;
        }

        // field: fft_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fft_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.fft_size = undefined;
        }

        // field: window_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.window_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.window_size = undefined;
        }

        // field: hop_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.hop_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.hop_size = undefined;
        }

        // field: mel_count, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mel_count = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.mel_count = undefined;
        }

        // field: low_hz, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.low_hz = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.low_hz = undefined;
        }

        // field: high_hz, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.high_hz = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.high_hz = undefined;
        }

        // field: mel_scale, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mel_scale = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.mel_scale = undefined;
        }

        // field: area_norm, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.area_norm = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.area_norm = undefined;
        }

        // field: spectrum_power, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.spectrum_power = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.spectrum_power = undefined;
        }

        // field: logarithm, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.logarithm = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.logarithm = undefined;
        }

        // field: log_floor, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.log_floor = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.log_floor = undefined;
        }

        // field: center, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.center = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.center = undefined;
        }

        // field: time_first, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.time_first = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.time_first = undefined;
        }

        // field: mfcc_count, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mfcc_count = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.mfcc_count = undefined;
        }

    }

    return _inst;
}

/**
 * @func __OnnxRange_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxRange} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxRange_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: minimum, type: Float64
        if (!is_numeric(self.minimum)) show_error($"{_where} :: self.minimum expected number", true);
        buffer_write(_buffer, buffer_f64, self.minimum);

        // field: maximum, type: Float64
        if (!is_numeric(self.maximum)) show_error($"{_where} :: self.maximum expected number", true);
        buffer_write(_buffer, buffer_f64, self.maximum);

        // field: average, type: Float64
        if (!is_numeric(self.average)) show_error($"{_where} :: self.average expected number", true);
        buffer_write(_buffer, buffer_f64, self.average);

        // field: minimum_index, type: Float64
        if (!is_numeric(self.minimum_index)) show_error($"{_where} :: self.minimum_index expected number", true);
        buffer_write(_buffer, buffer_f64, self.minimum_index);

        // field: maximum_index, type: Float64
        if (!is_numeric(self.maximum_index)) show_error($"{_where} :: self.maximum_index expected number", true);
        buffer_write(_buffer, buffer_f64, self.maximum_index);

    }
}

/**
 * @func __OnnxRange_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxRange}
 * @ignore
 */
function __OnnxRange_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxRange();
    with (_inst)
    {
        // field: minimum, type: Float64
        self.minimum = buffer_read(_buffer, buffer_f64);

        // field: maximum, type: Float64
        self.maximum = buffer_read(_buffer, buffer_f64);

        // field: average, type: Float64
        self.average = buffer_read(_buffer, buffer_f64);

        // field: minimum_index, type: Float64
        self.minimum_index = buffer_read(_buffer, buffer_f64);

        // field: maximum_index, type: Float64
        self.maximum_index = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OnnxTopK_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxTopK} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxTopK_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: indices, type: Float64[]
        if (!is_array(self.indices)) show_error($"{_where} :: self.indices expected array", true);
        var __length__ = array_length(self.indices);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.indices[_i])) show_error($"{_where} :: self.indices[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.indices[_i]);
        }

        // field: values, type: Float64[]
        if (!is_array(self.values)) show_error($"{_where} :: self.values expected array", true);
        var __length__ = array_length(self.values);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.values[_i])) show_error($"{_where} :: self.values[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.values[_i]);
        }

    }
}

/**
 * @func __OnnxTopK_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxTopK}
 * @ignore
 */
function __OnnxTopK_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxTopK();
    with (_inst)
    {
        // field: indices, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.indices = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.indices[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: values, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.values = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.values[_i] = buffer_read(_buffer, buffer_f64);
        }

    }

    return _inst;
}

/**
 * @func __OnnxBoxOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxBoxOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxBoxOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: box_format, type: optional<Float64>
        if (is_undefined(self.box_format))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.box_format)) show_error($"{_where} :: self.box_format expected number", true);
            buffer_write(_buffer, buffer_f64, self.box_format);
        }

        // field: score_threshold, type: optional<Float64>
        if (is_undefined(self.score_threshold))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.score_threshold)) show_error($"{_where} :: self.score_threshold expected number", true);
            buffer_write(_buffer, buffer_f64, self.score_threshold);
        }

        // field: overlap_threshold, type: optional<Float64>
        if (is_undefined(self.overlap_threshold))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.overlap_threshold)) show_error($"{_where} :: self.overlap_threshold expected number", true);
            buffer_write(_buffer, buffer_f64, self.overlap_threshold);
        }

        // field: max_boxes, type: optional<Float64>
        if (is_undefined(self.max_boxes))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_boxes)) show_error($"{_where} :: self.max_boxes expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_boxes);
        }

        // field: classes_first, type: optional<Bool>
        if (is_undefined(self.classes_first))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.classes_first)) show_error($"{_where} :: self.classes_first expected bool", true);
            buffer_write(_buffer, buffer_bool, self.classes_first);
        }

        // field: any_class, type: optional<Bool>
        if (is_undefined(self.any_class))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.any_class)) show_error($"{_where} :: self.any_class expected bool", true);
            buffer_write(_buffer, buffer_bool, self.any_class);
        }

    }
}

/**
 * @func __OnnxBoxOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxBoxOptions}
 * @ignore
 */
function __OnnxBoxOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxBoxOptions();
    with (_inst)
    {
        // field: box_format, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.box_format = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.box_format = undefined;
        }

        // field: score_threshold, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.score_threshold = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.score_threshold = undefined;
        }

        // field: overlap_threshold, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.overlap_threshold = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.overlap_threshold = undefined;
        }

        // field: max_boxes, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_boxes = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_boxes = undefined;
        }

        // field: classes_first, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.classes_first = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.classes_first = undefined;
        }

        // field: any_class, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.any_class = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.any_class = undefined;
        }

    }

    return _inst;
}

/**
 * @func __OnnxBox_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxBox} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxBox_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: left, type: Float64
        if (!is_numeric(self.left)) show_error($"{_where} :: self.left expected number", true);
        buffer_write(_buffer, buffer_f64, self.left);

        // field: top, type: Float64
        if (!is_numeric(self.top)) show_error($"{_where} :: self.top expected number", true);
        buffer_write(_buffer, buffer_f64, self.top);

        // field: box_width, type: Float64
        if (!is_numeric(self.box_width)) show_error($"{_where} :: self.box_width expected number", true);
        buffer_write(_buffer, buffer_f64, self.box_width);

        // field: box_height, type: Float64
        if (!is_numeric(self.box_height)) show_error($"{_where} :: self.box_height expected number", true);
        buffer_write(_buffer, buffer_f64, self.box_height);

        // field: confidence, type: Float64
        if (!is_numeric(self.confidence)) show_error($"{_where} :: self.confidence expected number", true);
        buffer_write(_buffer, buffer_f64, self.confidence);

        // field: class_index, type: Int32
        if (!is_numeric(self.class_index)) show_error($"{_where} :: self.class_index expected number", true);
        buffer_write(_buffer, buffer_s32, self.class_index);

        // field: box_index, type: Int32
        if (!is_numeric(self.box_index)) show_error($"{_where} :: self.box_index expected number", true);
        buffer_write(_buffer, buffer_s32, self.box_index);

    }
}

/**
 * @func __OnnxBox_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxBox}
 * @ignore
 */
function __OnnxBox_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxBox();
    with (_inst)
    {
        // field: left, type: Float64
        self.left = buffer_read(_buffer, buffer_f64);

        // field: top, type: Float64
        self.top = buffer_read(_buffer, buffer_f64);

        // field: box_width, type: Float64
        self.box_width = buffer_read(_buffer, buffer_f64);

        // field: box_height, type: Float64
        self.box_height = buffer_read(_buffer, buffer_f64);

        // field: confidence, type: Float64
        self.confidence = buffer_read(_buffer, buffer_f64);

        // field: class_index, type: Int32
        self.class_index = buffer_read(_buffer, buffer_s32);

        // field: box_index, type: Int32
        self.box_index = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __OnnxBoxes_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OnnxBoxes} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OnnxBoxes_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: boxes, type: struct OnnxBox[]
        if (!is_array(self.boxes)) show_error($"{_where} :: self.boxes expected array", true);
        var __length__ = array_length(self.boxes);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.boxes[_i].__uid != 2400486163) show_error($"{_where} :: self.boxes[_i] expected OnnxBox", true);
            __OnnxBox_encode(self.boxes[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __OnnxBoxes_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OnnxBoxes}
 * @ignore
 */
function __OnnxBoxes_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OnnxBoxes();
    with (_inst)
    {
        // field: boxes, type: struct OnnxBox[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.boxes = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.boxes[_i] = __OnnxBox_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function onnx_get_version (no wrapper is required)


// Skipping function onnx_get_runtime_version (no wrapper is required)


// Skipping function onnx_get_availability (no wrapper is required)


// Skipping function onnx_has_accelerator (no wrapper is required)


// Skipping function onnx_get_accelerator_name (no wrapper is required)


// Skipping function onnx_shutdown (no wrapper is required)


// Skipping function onnx_last_error (no wrapper is required)


/**
 * @returns {Struct.OnnxStats}
 */
function onnx_get_stats()
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_get_stats(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {String} _path
 * @param {Struct.OnnxSessionOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function onnx_session_load(_path, _options, _callback)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMONNX_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _options, type: optional<struct OnnxSessionOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2101963956) show_error($"{_GMFUNCTION_} :: _options expected OnnxSessionOptions", true);
        __OnnxSessionOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __onnx_session_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _model
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Struct.OnnxSessionOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function onnx_session_load_buffer(_model, _offset, _size, _options, _callback)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMONNX_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Buffer
    if (!buffer_exists(_model)) show_error($"{_GMFUNCTION_} :: _model expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_model), buffer_get_size(_model));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _options, type: optional<struct OnnxSessionOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2101963956) show_error($"{_GMFUNCTION_} :: _options expected OnnxSessionOptions", true);
        __OnnxSessionOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __onnx_session_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function onnx_session_free (no wrapper is required)


// Skipping function onnx_session_is_ready (no wrapper is required)


/**
 * @param {Real} _session
 * @returns {Struct.OnnxSessionInfo}
 */
function onnx_session_get_info(_session)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_session_get_info(_session, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxSessionInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _session
 * @param {Real} _index
 * @returns {Struct.OnnxValueInfo}
 */
function onnx_session_get_input(_session, _index)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_session_get_input(_session, _index, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxValueInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _session
 * @param {Real} _index
 * @returns {Struct.OnnxValueInfo}
 */
function onnx_session_get_output(_session, _index)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_session_get_output(_session, _index, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxValueInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function onnx_session_get_metadata (no wrapper is required)


/**
 * @param {Real} _session
 * @returns {Struct.OnnxSessionStats}
 */
function onnx_session_get_stats(_session)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_session_get_stats(_session, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxSessionStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _session
 * @param {Array[Real]} _inputs
 * @param {Struct.OnnxRunOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function onnx_run(_session, _inputs, _options, _callback)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMONNX_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _session, type: Int32
    if (!is_numeric(_session)) show_error($"{_GMFUNCTION_} :: _session expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _session);

    // param: _inputs, type: Int32[]
    if (!is_array(_inputs)) show_error($"{_GMFUNCTION_} :: _inputs expected array", true);
    var __length__ = array_length(_inputs);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_inputs[_i])) show_error($"{_GMFUNCTION_} :: _inputs[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _inputs[_i]);
    }

    // param: _options, type: optional<struct OnnxRunOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 629643771) show_error($"{_GMFUNCTION_} :: _options expected OnnxRunOptions", true);
        __OnnxRunOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __onnx_run(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function onnx_run_cancel (no wrapper is required)


// Skipping function onnx_session_cancel (no wrapper is required)


// Skipping function onnx_run_is_active (no wrapper is required)


/**
 * @param {Real} _tensor_type
 * @param {Array[Real]} _shape
 * @returns {Real}
 */
function onnx_tensor_create(_tensor_type, _shape)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor_type, type: Int32
    if (!is_numeric(_tensor_type)) show_error($"{_GMFUNCTION_} :: _tensor_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor_type);

    // param: _shape, type: Float64[]
    if (!is_array(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected array", true);
    var __length__ = array_length(_shape);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_shape[_i])) show_error($"{_GMFUNCTION_} :: _shape[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _shape[_i]);
    }

    var __return_value__ = __onnx_tensor_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function onnx_tensor_free (no wrapper is required)


// Skipping function onnx_tensor_free_all (no wrapper is required)


// Skipping function onnx_tensor_is_valid (no wrapper is required)


/**
 * @param {Real} _tensor
 * @returns {Struct.OnnxTensorInfo}
 */
function onnx_tensor_get_info(_tensor)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_tensor_get_info(_tensor, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxTensorInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _tensor
 * @param {Real} _first
 * @param {Real} _count
 * @param {Id.Buffer} _source
 * @param {Real} _offset
 * @param {Real} _source_type
 * @returns {Real}
 */
function onnx_tensor_write(_tensor, _first, _count, _source, _offset, _source_type)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor, type: Int32
    if (!is_numeric(_tensor)) show_error($"{_GMFUNCTION_} :: _tensor expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor);

    // param: _first, type: Float64
    if (!is_numeric(_first)) show_error($"{_GMFUNCTION_} :: _first expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _first);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _source, type: Buffer
    if (!buffer_exists(_source)) show_error($"{_GMFUNCTION_} :: _source expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_source), buffer_get_size(_source));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _source_type, type: Int32
    if (!is_numeric(_source_type)) show_error($"{_GMFUNCTION_} :: _source_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _source_type);

    var __return_value__ = __onnx_tensor_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _tensor
 * @param {Real} _first
 * @param {Real} _count
 * @param {Id.Buffer} _target
 * @param {Real} _offset
 * @param {Real} _target_type
 * @returns {Real}
 */
function onnx_tensor_read(_tensor, _first, _count, _target, _offset, _target_type)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor, type: Int32
    if (!is_numeric(_tensor)) show_error($"{_GMFUNCTION_} :: _tensor expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor);

    // param: _first, type: Float64
    if (!is_numeric(_first)) show_error($"{_GMFUNCTION_} :: _first expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _first);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _target, type: Buffer
    if (!buffer_exists(_target)) show_error($"{_GMFUNCTION_} :: _target expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_target), buffer_get_size(_target));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _target_type, type: Int32
    if (!is_numeric(_target_type)) show_error($"{_GMFUNCTION_} :: _target_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _target_type);

    var __return_value__ = __onnx_tensor_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function onnx_tensor_get (no wrapper is required)


// Skipping function onnx_tensor_set (no wrapper is required)


// Skipping function onnx_tensor_fill (no wrapper is required)


/**
 * @param {Real} _tensor
 * @param {Array[Real]} _shape
 * @returns {Real}
 */
function onnx_tensor_reshape(_tensor, _shape)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor, type: Int32
    if (!is_numeric(_tensor)) show_error($"{_GMFUNCTION_} :: _tensor expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor);

    // param: _shape, type: Float64[]
    if (!is_array(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected array", true);
    var __length__ = array_length(_shape);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_shape[_i])) show_error($"{_GMFUNCTION_} :: _shape[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _shape[_i]);
    }

    var __return_value__ = __onnx_tensor_reshape(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function onnx_tensor_slice (no wrapper is required)


/**
 * @param {Real} _tensor
 * @param {Array[Real]} _axes
 * @returns {Real}
 */
function onnx_tensor_transpose(_tensor, _axes)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor, type: Int32
    if (!is_numeric(_tensor)) show_error($"{_GMFUNCTION_} :: _tensor expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor);

    // param: _axes, type: Int32[]
    if (!is_array(_axes)) show_error($"{_GMFUNCTION_} :: _axes expected array", true);
    var __length__ = array_length(_axes);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_axes[_i])) show_error($"{_GMFUNCTION_} :: _axes[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _axes[_i]);
    }

    var __return_value__ = __onnx_tensor_transpose(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function onnx_tensor_convert (no wrapper is required)


// Skipping function onnx_tensor_softmax (no wrapper is required)


// Skipping function onnx_tensor_sigmoid (no wrapper is required)


// Skipping function onnx_tensor_scale (no wrapper is required)


// Skipping function onnx_tensor_argmax (no wrapper is required)


/**
 * @param {Real} _tensor
 * @returns {Struct.OnnxRange}
 */
function onnx_tensor_get_range(_tensor)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_tensor_get_range(_tensor, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxRange_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _tensor
 * @param {Real} _count
 * @returns {Struct.OnnxTopK}
 */
function onnx_tensor_top_k(_tensor, _count)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_tensor_top_k(_tensor, _count, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxTopK_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _boxes
 * @param {Real} _scores
 * @param {Struct.OnnxBoxOptions} _options
 * @returns {Struct.OnnxBoxes}
 */
function onnx_nms(_boxes, _scores, _options)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _boxes, type: Int32
    if (!is_numeric(_boxes)) show_error($"{_GMFUNCTION_} :: _boxes expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _boxes);

    // param: _scores, type: Int32
    if (!is_numeric(_scores)) show_error($"{_GMFUNCTION_} :: _scores expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _scores);

    // param: _options, type: optional<struct OnnxBoxOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3482569863) show_error($"{_GMFUNCTION_} :: _options expected OnnxBoxOptions", true);
        __OnnxBoxOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_nms(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxBoxes_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Id.Buffer} _pixels
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Struct.OnnxImageOptions} _options
 * @returns {Real}
 */
function onnx_tensor_from_image(_pixels, _offset, _width, _height, _options)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _pixels, type: Buffer
    if (!buffer_exists(_pixels)) show_error($"{_GMFUNCTION_} :: _pixels expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_pixels), buffer_get_size(_pixels));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _options, type: optional<struct OnnxImageOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2426349359) show_error($"{_GMFUNCTION_} :: _options expected OnnxImageOptions", true);
        __OnnxImageOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __onnx_tensor_from_image(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _tensor
 * @param {Id.Buffer} _pixels
 * @param {Real} _offset
 * @param {Struct.OnnxPictureOptions} _options
 * @returns {Real}
 */
function onnx_tensor_to_image(_tensor, _pixels, _offset, _options)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor, type: Int32
    if (!is_numeric(_tensor)) show_error($"{_GMFUNCTION_} :: _tensor expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor);

    // param: _pixels, type: Buffer
    if (!buffer_exists(_pixels)) show_error($"{_GMFUNCTION_} :: _pixels expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_pixels), buffer_get_size(_pixels));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _options, type: optional<struct OnnxPictureOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2911891186) show_error($"{_GMFUNCTION_} :: _options expected OnnxPictureOptions", true);
        __OnnxPictureOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __onnx_tensor_to_image(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _model_width
 * @param {Real} _model_height
 * @param {Real} _fit
 * @returns {Struct.OnnxImageFit}
 */
function onnx_image_get_fit(_width, _height, _model_width, _model_height, _fit)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _model_width, type: Float64
    if (!is_numeric(_model_width)) show_error($"{_GMFUNCTION_} :: _model_width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _model_width);

    // param: _model_height, type: Float64
    if (!is_numeric(_model_height)) show_error($"{_GMFUNCTION_} :: _model_height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _model_height);

    // param: _fit, type: Int32
    if (!is_numeric(_fit)) show_error($"{_GMFUNCTION_} :: _fit expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _fit);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __onnx_image_get_fit(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OnnxImageFit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Id.Buffer} _samples
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Struct.OnnxAudioOptions} _options
 * @returns {Real}
 */
function onnx_tensor_from_audio(_samples, _offset, _size, _options)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _samples, type: Buffer
    if (!buffer_exists(_samples)) show_error($"{_GMFUNCTION_} :: _samples expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_samples), buffer_get_size(_samples));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _options, type: optional<struct OnnxAudioOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2900627550) show_error($"{_GMFUNCTION_} :: _options expected OnnxAudioOptions", true);
        __OnnxAudioOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __onnx_tensor_from_audio(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _file
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Struct.OnnxAudioOptions} _options
 * @returns {Real}
 */
function onnx_tensor_from_wav(_file, _offset, _size, _options)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _file, type: Buffer
    if (!buffer_exists(_file)) show_error($"{_GMFUNCTION_} :: _file expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_file), buffer_get_size(_file));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _options, type: optional<struct OnnxAudioOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2900627550) show_error($"{_GMFUNCTION_} :: _options expected OnnxAudioOptions", true);
        __OnnxAudioOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __onnx_tensor_from_wav(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _tensor
 * @param {Id.Buffer} _samples
 * @param {Real} _offset
 * @returns {Real}
 */
function onnx_tensor_to_audio(_tensor, _samples, _offset)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor, type: Int32
    if (!is_numeric(_tensor)) show_error($"{_GMFUNCTION_} :: _tensor expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor);

    // param: _samples, type: Buffer
    if (!buffer_exists(_samples)) show_error($"{_GMFUNCTION_} :: _samples expected Id.Buffer", true);
    __GMONNX_queue_buffer(buffer_get_address(_samples), buffer_get_size(_samples));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __onnx_tensor_to_audio(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _tensor
 * @param {Struct.OnnxMelOptions} _options
 * @returns {Real}
 */
function onnx_tensor_mel(_tensor, _options)
{
    var __available__ = __GMONNX_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tensor, type: Int32
    if (!is_numeric(_tensor)) show_error($"{_GMFUNCTION_} :: _tensor expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tensor);

    // param: _options, type: optional<struct OnnxMelOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 199391022) show_error($"{_GMFUNCTION_} :: _options expected OnnxMelOptions", true);
        __OnnxMelOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __onnx_tensor_mel(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMONNX_get_decoders()
{
    static __decoders__ = [
        __OnnxSessionOptions_decode,
        __OnnxSessionInfo_decode,
        __OnnxValueInfo_decode,
        __OnnxSessionStats_decode,
        __OnnxTensorInfo_decode,
        __OnnxRunOptions_decode,
        __OnnxResult_decode,
        __OnnxStats_decode,
        __OnnxImageOptions_decode,
        __OnnxPictureOptions_decode,
        __OnnxImageFit_decode,
        __OnnxAudioOptions_decode,
        __OnnxMelOptions_decode,
        __OnnxRange_decode,
        __OnnxTopK_decode,
        __OnnxBoxOptions_decode,
        __OnnxBox_decode,
        __OnnxBoxes_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMONNX_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMONNX_invocation_handler, __GMONNX_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMONNX_is_available()
{
    static __available__ = extension_exists("GMONNX");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export OnnxStatus, OnnxType, OnnxAccelerator, OnnxLayout, OnnxChannels, OnnxFit, OnnxPalette, OnnxBoxFormat, OnnxMelScale, OnnxLogarithm, OnnxSessionOptions, OnnxSessionInfo, OnnxValueInfo, OnnxSessionStats, OnnxTensorInfo, OnnxRunOptions, OnnxResult, OnnxStats, OnnxImageOptions, OnnxPictureOptions, OnnxImageFit, OnnxAudioOptions, OnnxMelOptions, OnnxRange, OnnxTopK, OnnxBoxOptions, OnnxBox, OnnxBoxes, onnx_get_stats, onnx_session_load, onnx_session_load_buffer, onnx_session_get_info, onnx_session_get_input, onnx_session_get_output, onnx_session_get_stats, onnx_run, onnx_tensor_create, onnx_tensor_get_info, onnx_tensor_write, onnx_tensor_read, onnx_tensor_reshape, onnx_tensor_transpose, onnx_tensor_get_range, onnx_tensor_top_k, onnx_nms, onnx_tensor_from_image, onnx_tensor_to_image, onnx_image_get_fit, onnx_tensor_from_audio, onnx_tensor_from_wav, onnx_tensor_to_audio, onnx_tensor_mel
