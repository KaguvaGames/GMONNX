// GMONNX: helpers in GML on top of the onnx_* functions. Copy this script with the extension.

// ---------------------------------------------------------------------------------------------------------------------
// Options from plain structs: onnx_session_load(path, onnx_session_options({ warm_up: true }), callback)
// The functions of this script take plain structs directly
// ---------------------------------------------------------------------------------------------------------------------

/// @param {Struct} _fields fields of OnnxSessionOptions
function onnx_session_options(_fields) { return __onnx_fill(new OnnxSessionOptions(), _fields); }

/// @param {Struct} _fields fields of OnnxRunOptions
function onnx_run_options(_fields) { return __onnx_fill(new OnnxRunOptions(), _fields); }

/// @param {Struct} _fields fields of OnnxImageOptions
function onnx_image_options(_fields) { return __onnx_fill(new OnnxImageOptions(), _fields); }

/// @param {Struct} _fields fields of OnnxPictureOptions
function onnx_picture_options(_fields) { return __onnx_fill(new OnnxPictureOptions(), _fields); }

/// @param {Struct} _fields fields of OnnxAudioOptions
function onnx_audio_options(_fields) { return __onnx_fill(new OnnxAudioOptions(), _fields); }

/// @param {Struct} _fields fields of OnnxMelOptions
function onnx_mel_options(_fields) { return __onnx_fill(new OnnxMelOptions(), _fields); }

/// @param {Struct} _fields fields of OnnxBoxOptions
function onnx_box_options(_fields) { return __onnx_fill(new OnnxBoxOptions(), _fields); }

/// @ignore
function __onnx_fill(_options, _fields)
{
    if (is_undefined(_fields) || instanceof(_fields) == instanceof(_options)) return _fields;
    var _names = variable_struct_get_names(_fields);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        if (!variable_struct_exists(_options, _names[_i])) show_error("GMONNX: " + instanceof(_options) + " has no field called " + _names[_i], true);
        variable_struct_set(_options, _names[_i], variable_struct_get(_fields, _names[_i]));
    }
    return _options;
}

// ---------------------------------------------------------------------------------------------------------------------
// Running
// ---------------------------------------------------------------------------------------------------------------------

/// Runs a model with its inputs by name: onnx_run_named(session, { image: tensor, size: other }, function(_result) { ... })
/// @param {Real} _session
/// @param {Struct} _inputs a struct: name of the input -> tensor
/// @param {Function} _callback gets an OnnxResult
/// @param {Struct} _options fields of OnnxRunOptions
/// @returns {Real} the run, or a negative OnnxStatus
function onnx_run_named(_session, _inputs, _callback, _options = undefined)
{
    var _o = is_undefined(_options) ? new OnnxRunOptions() : onnx_run_options(_options), _tensors = [];
    _o.input_names = variable_struct_get_names(_inputs);
    for (var _i = 0; _i < array_length(_o.input_names); _i++) array_push(_tensors, variable_struct_get(_inputs, _o.input_names[_i]));
    return onnx_run(_session, _tensors, _o, _callback);
}

/// The output tensor with a name, or 0
/// @param {Struct.OnnxResult} _result
/// @param {String} _name
function onnx_result_get(_result, _name)
{
    for (var _i = 0; _i < array_length(_result.output_names); _i++) if (_result.output_names[_i] == _name) return _result.outputs[_i];
    return 0;
}

/// Frees all output tensors of a result
/// @param {Struct.OnnxResult} _result
function onnx_result_free(_result)
{
    for (var _i = 0; _i < array_length(_result.outputs); _i++) if (_result.outputs[_i] > 0) onnx_tensor_free(_result.outputs[_i]);
    _result.outputs = [];
}

// ---------------------------------------------------------------------------------------------------------------------
// Tensors from and to arrays and buffers
// ---------------------------------------------------------------------------------------------------------------------

/// A new tensor with the numbers of an array, row after row
/// @param {Array<Real>} _array
/// @param {Array<Real>} _shape default: [length of the array]
/// @param {Real} _type an OnnxType
/// @returns {Real} the tensor, or a negative OnnxStatus
function onnx_tensor_from_array(_array, _shape = undefined, _type = OnnxType.Float32)
{
    var _n = array_length(_array), _t = onnx_tensor_create(_type, _shape ?? [_n]);
    if (_t < 0 || _n == 0) return _t;
    var _b = buffer_create(_n * 8, buffer_fixed, 8);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_f64, _array[_i]);
    var _status = onnx_tensor_write(_t, 0, _n, _b, 0, OnnxType.Float64);
    buffer_delete(_b);
    if (_status == OnnxStatus.Ok) return _t;
    onnx_tensor_free(_t);
    return _status;
}

/// Puts the numbers of an array into a tensor that exists, from element _first on. Returns OnnxStatus
/// @param {Real} _tensor
/// @param {Array<Real>} _array
/// @param {Real} _first
function onnx_tensor_set_array(_tensor, _array, _first = 0)
{
    var _n = array_length(_array);
    if (_n == 0) return OnnxStatus.Ok;
    var _b = buffer_create(_n * 8, buffer_fixed, 8);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_f64, _array[_i]);
    var _status = onnx_tensor_write(_tensor, _first, _n, _b, 0, OnnxType.Float64);
    buffer_delete(_b);
    return _status;
}

/// The numbers of a tensor in an array, row after row
/// @param {Real} _tensor
/// @param {Real} _first the first element
/// @param {Real} _count how many; default: the rest
/// @returns {Array<Real>}
function onnx_tensor_to_array(_tensor, _first = 0, _count = undefined)
{
    var _n = _count ?? onnx_tensor_get_info(_tensor).element_count - _first;
    if (_n <= 0) return [];
    var _b = buffer_create(_n * 8, buffer_fixed, 8), _got = max(0, onnx_tensor_read(_tensor, _first, _n, _b, 0, OnnxType.Float64)), _a = array_create(_got);
    buffer_set_used_size(_b, _n * 8);
    for (var _i = 0; _i < _got; _i++) _a[_i] = buffer_read(_b, buffer_f64);
    buffer_delete(_b);
    return _a;
}

/// A new tensor from the start of a buffer (or from _offset on). _source_type is what the buffer holds; default: the same as _type
/// @param {Id.Buffer} _buffer
/// @param {Array<Real>} _shape
/// @param {Real} _type an OnnxType
/// @param {Real} _source_type an OnnxType
/// @param {Real} _offset in bytes
/// @returns {Real} the tensor, or a negative OnnxStatus
function onnx_tensor_from_buffer(_buffer, _shape, _type = OnnxType.Float32, _source_type = undefined, _offset = 0)
{
    var _t = onnx_tensor_create(_type, _shape);
    if (_t < 0) return _t;
    var _status = onnx_tensor_write(_t, 0, onnx_tensor_get_info(_t).element_count, _buffer, _offset, _source_type ?? _type);
    if (_status == OnnxStatus.Ok) return _t;
    onnx_tensor_free(_t);
    return _status;
}

/// The numbers of a tensor in a new buffer, or -1. Delete it with buffer_delete
/// @param {Real} _tensor
/// @param {Real} _type what the buffer shall hold (OnnxType); default: the tensor's own type
/// @returns {Id.Buffer}
function onnx_tensor_to_buffer(_tensor, _type = undefined)
{
    var _info = onnx_tensor_get_info(_tensor);
    if (!_info.valid || _info.element_count == 0) return -1;
    var _to = _type ?? _info.tensor_type, _bytes = _info.element_count * onnx_type_get_size(_to), _b = buffer_create(max(1, _bytes), buffer_fixed, 1);
    if (onnx_tensor_read(_tensor, 0, _info.element_count, _b, 0, _to) < 0)
    {
        buffer_delete(_b);
        return -1;
    }
    buffer_set_used_size(_b, _bytes);
    return _b;
}

/// Bytes per number of an OnnxType
/// @param {Real} _type
function onnx_type_get_size(_type)
{
    switch (_type)
    {
        case OnnxType.Uint8: case OnnxType.Int8: case OnnxType.Bool: return 1;
        case OnnxType.Uint16: case OnnxType.Int16: case OnnxType.Float16: return 2;
        case OnnxType.Float32: case OnnxType.Int32: case OnnxType.Uint32: return 4;
        case OnnxType.Float64: case OnnxType.Int64: case OnnxType.Uint64: return 8;
    }
    return 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Pictures
// ---------------------------------------------------------------------------------------------------------------------

/// A new tensor from a surface. Reading a surface makes the processor wait for the graphics card: once per run, not per frame
/// @param {Id.Surface} _surface
/// @param {Struct} _options fields of OnnxImageOptions
/// @returns {Real} the tensor, or a negative OnnxStatus
function onnx_tensor_from_surface(_surface, _options = undefined)
{
    if (!surface_exists(_surface)) return OnnxStatus.InvalidArgument;
    var _w = surface_get_width(_surface), _h = surface_get_height(_surface), _b = buffer_create(_w * _h * 4, buffer_fixed, 1);
    buffer_get_surface(_b, _surface, 0);
    var _t = onnx_tensor_from_image(_b, 0, _w, _h, onnx_image_options(_options));
    buffer_delete(_b);
    return _t;
}

/// A new tensor from a frame of a sprite. Call it in a Draw event, or anywhere that drawing to a surface works
/// @param {Asset.GMSprite} _sprite
/// @param {Real} _frame
/// @param {Struct} _options fields of OnnxImageOptions
/// @returns {Real} the tensor, or a negative OnnxStatus
function onnx_tensor_from_sprite(_sprite, _frame = 0, _options = undefined)
{
    var _s = onnx_surface_from_sprite(_sprite, _frame), _t = onnx_tensor_from_surface(_s, _options);
    surface_free(_s);
    return _t;
}

/// A new surface with a frame of a sprite in its own size, see-through parts included
/// @param {Asset.GMSprite} _sprite
/// @param {Real} _frame
/// @returns {Id.Surface}
function onnx_surface_from_sprite(_sprite, _frame = 0)
{
    var _s = surface_create(sprite_get_width(_sprite), sprite_get_height(_sprite));
    surface_set_target(_s);
    draw_clear_alpha(c_black, 0);
    gpu_set_blendmode_ext(bm_one, bm_zero);
    draw_sprite(_sprite, _frame, sprite_get_xoffset(_sprite), sprite_get_yoffset(_sprite));
    gpu_set_blendmode(bm_normal);
    surface_reset_target();
    return _s;
}

/// Draws a tensor into a surface and returns it. A surface of another size (or -1) is replaced by a new one:
///     surf = onnx_tensor_to_surface(tensor, surf, { palette: OnnxPalette.Heat, stretch_range: true });
/// @param {Real} _tensor
/// @param {Id.Surface} _surface or -1
/// @param {Struct} _options fields of OnnxPictureOptions
/// @returns {Id.Surface}
function onnx_tensor_to_surface(_tensor, _surface = -1, _options = undefined)
{
    var _o = onnx_picture_options(_options), _size = __onnx_picture_size(_tensor, _o);
    if (_size == undefined) return _surface;
    var _b = buffer_create(_size.w * _size.h * 4, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 0, _size.w * _size.h * 4);
    if (onnx_tensor_to_image(_tensor, _b, 0, _o) == OnnxStatus.Ok)
    {
        if (surface_exists(_surface) && (surface_get_width(_surface) != _size.w || surface_get_height(_surface) != _size.h)) surface_free(_surface);
        if (!surface_exists(_surface)) _surface = surface_create(_size.w, _size.h);
        buffer_set_surface(_b, _surface, 0);
    }
    buffer_delete(_b);
    return _surface;
}

/// Cuts out: the tensor (one number per pixel, 0 to 1) says how solid the pixels of the surface are. Its colours stay
/// @param {Real} _tensor
/// @param {Id.Surface} _surface
/// @param {Struct} _options fields of OnnxPictureOptions, such as the fit that the tensor was made with
/// @returns {Real} OnnxStatus
function onnx_tensor_to_alpha(_tensor, _surface, _options = undefined)
{
    if (!surface_exists(_surface)) return OnnxStatus.InvalidArgument;
    var _o = is_undefined(_options) ? new OnnxPictureOptions() : onnx_picture_options(_options);
    _o.width = surface_get_width(_surface);
    _o.height = surface_get_height(_surface);
    _o.only_alpha = true;
    var _b = buffer_create(_o.width * _o.height * 4, buffer_fixed, 1);
    buffer_get_surface(_b, _surface, 0);
    var _status = onnx_tensor_to_image(_tensor, _b, 0, _o);
    if (_status == OnnxStatus.Ok) buffer_set_surface(_b, _surface, 0);
    buffer_delete(_b);
    return _status;
}

/// Turns a box in the model's pixels into a box in the picture's, after onnx_tensor_from_image with an OnnxFit
/// @param {Struct.OnnxBox} _box is changed
/// @param {Struct.OnnxImageFit} _fit from onnx_image_get_fit
function onnx_box_to_picture(_box, _fit)
{
    _box.left = (_box.left - _fit.offset_x) / _fit.scale_x;
    _box.top = (_box.top - _fit.offset_y) / _fit.scale_y;
    _box.box_width /= _fit.scale_x;
    _box.box_height /= _fit.scale_y;
    return _box;
}

/// @ignore
function __onnx_picture_size(_tensor, _options)
{
    var _shape = onnx_tensor_get_info(_tensor).shape ?? [], _n = array_length(_shape), _last = false;
    if (_n < 2) return undefined;
    if (!is_undefined(_options) && _options.layout == OnnxLayout.PlanesLast) _last = _n == 4 || (_n == 3 && (_shape[2] == 1 || _shape[2] == 3 || _shape[2] == 4));
    var _w = _shape[_last ? _n - 2 : _n - 1], _h = _shape[_last ? _n - 3 : _n - 2];
    if (!is_undefined(_options))
    {
        _w = _options.width ?? _w;
        _h = _options.height ?? _h;
    }
    return _w > 0 && _h > 0 ? { w: _w, h: _h } : undefined;
}

// ---------------------------------------------------------------------------------------------------------------------
// Sound that keeps coming
// ---------------------------------------------------------------------------------------------------------------------

/// Keeps the last moments of a sound that keeps coming, for models that listen: a wake word, a clap, a whistle.
///
///     listener = new OnnxListener(1, 16000);                          // the last second, at the rate of the model
///     listener.push(buffer, 0, size, 44100);                          // whenever sound arrives, 16-bit samples
///     if (listener.ready(0.25)) tensor = listener.get_tensor();       // a quarter of a second later: [1, 16000]
///     listener.destroy();
///
/// For GameMaker's microphone, push async_load[? "buffer_id"] with async_load[? "data_len"] in the Audio Recording event.
/// @param {Real} _seconds how much the model wants to hear
/// @param {Real} _model_rate samples per second that the model wants
function OnnxListener(_seconds, _model_rate) constructor
{
    seconds = _seconds;
    model_rate = _model_rate;
    rate = 0;          // of what comes in
    heard = 0;         // samples since the start
    __size = 0;        // samples in the window
    __buffer = -1;     // the window twice, side by side: there is always a place where all of it lies in one piece
    __at = 0;
    __asked = 0;

    /// 16-bit samples, one channel
    /// @param {Id.Buffer} _source
    /// @param {Real} _offset in bytes
    /// @param {Real} _bytes
    /// @param {Real} _rate samples per second
    static push = function(_source, _offset, _bytes, _rate)
    {
        if (_rate != rate) __restart(_rate);
        var _n = _bytes div 2;
        if (_n > __size)  // only the end fits
        {
            heard += _n - __size;
            _offset += (_n - __size) * 2;
            _n = __size;
        }
        var _done = 0;
        while (_done < _n)  // twice at most
        {
            var _part = min(_n - _done, __size - __at);
            if (os_browser == browser_not_a_browser)
            {
                buffer_copy(_source, _offset + _done * 2, _part * 2, __buffer, __at * 2);
                buffer_copy(_source, _offset + _done * 2, _part * 2, __buffer, (__at + __size) * 2);
            }
            else
            {
                // In a browser buffer_copy goes on past the size it was given and would write over other sound: so first into a
                // buffer that is just large enough, and from there one by one
                var _piece = buffer_create(_part * 2, buffer_fixed, 2);
                buffer_copy(_source, _offset + _done * 2, _part * 2, _piece, 0);
                for (var _i = 0; _i < _part; _i++)
                {
                    var _sample = buffer_peek(_piece, _i * 2, buffer_s16);
                    buffer_poke(__buffer, (__at + _i) * 2, buffer_s16, _sample);
                    buffer_poke(__buffer, (__at + __size + _i) * 2, buffer_s16, _sample);
                }
                buffer_delete(_piece);
            }
            __at = (__at + _part) mod __size;
            _done += _part;
        }
        heard += _n;
    };

    /// true: at least _every seconds of new sound since it was true the last time
    /// @param {Real} _every
    static ready = function(_every)
    {
        if (rate == 0 || heard - __asked < _every * rate) return false;
        __asked = heard;
        return true;
    };

    /// A new tensor [1, samples] with the last moments, silence before the start. Free it
    static get_tensor = function()
    {
        var _n = round(seconds * model_rate);
        if (rate == 0) return onnx_tensor_create(OnnxType.Float32, [1, _n]);
        return onnx_tensor_from_audio(__buffer, __at * 2, __size * 2, onnx_audio_options({ sample_rate: rate, target_rate: model_rate, length: _n }));
    };

    /// Forgets what it has heard
    static clear = function()
    {
        if (__buffer >= 0) buffer_fill(__buffer, 0, buffer_u8, 0, __size * 4);
        heard = 0;
        __asked = 0;
    };

    static destroy = function()
    {
        if (__buffer >= 0) buffer_delete(__buffer);
        __buffer = -1;
        rate = 0;
    };

    static __restart = function(_rate)
    {
        destroy();
        rate = _rate;
        __size = ceil(seconds * rate);
        __buffer = buffer_create(__size * 4, buffer_fixed, 2);
        __at = 0;
        clear();
    };
}
