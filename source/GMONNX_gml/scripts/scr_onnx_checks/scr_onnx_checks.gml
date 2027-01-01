// The self-test: every function of GMONNX, against numbers that Python's ONNX Runtime, Pillow, torchaudio and ONNX operators
// made from the same inputs (tools/py/make_tests.py).

/// A step is a method. One that waits for callbacks calls expect(n); each callback calls arrived()
function OnnxChecks() constructor
{
    step = 0;
    done = false;
    waiting = 0;
    since = current_time;
    started = current_time;
    data = -1;             // cases.bin
    cases = undefined;     // cases.json
    slowest_frame = 0;
    watch_frames = false;

    // functions of their own, below, that run as methods of this struct
    steps = [
        onnx_step_library, onnx_step_tensors, onnx_step_tensor_errors, onnx_step_read_cases, onnx_step_helpers, onnx_step_tools,
        onnx_step_listener, onnx_step_reference_models, onnx_step_session_facts, onnx_step_wrong_models, onnx_step_wrong_runs, onnx_step_choices,
        onnx_step_cancelling, onnx_step_freeing, onnx_step_side_by_side, onnx_step_accelerators, onnx_step_benchmark, onnx_step_restart
    ];

    static update = function()
    {
        if (watch_frames) slowest_frame = max(slowest_frame, delta_time / 1000);
        if (waiting > 0)
        {
            if (current_time - since < 120000) return;
            onnx_check("step " + string(step) + " answers in time", false, string(waiting) + " callbacks are missing");
            waiting = 0;
        }
        if (step >= array_length(steps))
        {
            if (!done) onnx_log("self-test took " + string((current_time - started) / 1000) + " s");
            done = true;
            return;
        }
        since = current_time;
        var _f = method(self, steps[step++]);
        _f();
    };

    static expect = function(_n = 1) { waiting += _n; };
    static arrived = function()
    {
        waiting--;
        since = current_time;
    };

    // -----------------------------------------------------------------------------------------------------------------
    /// A tensor with the numbers of a case
    static load_case = function(_c) { return onnx_tensor_from_buffer(data, _c.dims, _c.kind, _c.kind, _c.at); };

    /// Compares a tensor with a case: the shape, the range of all numbers, and up to 4000 numbers one by one
    static same = function(_name, _tensor, _case, _tolerance, _relative = 0, _check_kind = true)
    {
        var _i = onnx_tensor_get_info(_tensor), _w = load_case(_case), _why = "", _worst = 0;
        if (!_i.valid) _why = "there is no tensor: " + onnx_last_error();
        else if (_check_kind && _i.tensor_type != _case.kind) _why = "type " + string(_i.tensor_type) + ", want " + string(_case.kind);
        else if (!array_equals(_i.shape, _case.dims)) _why = "shape " + string(_i.shape) + ", want " + string(_case.dims);
        else
        {
            var _a = onnx_tensor_get_range(_tensor), _b = onnx_tensor_get_range(_w);
            if (abs(_a.average - _b.average) > _tolerance + _relative * max(abs(_b.maximum), abs(_b.minimum))) _why = "average " + string(_a.average) + ", want " + string(_b.average);
            var _n = _case.total, _step = max(1, ceil(_n / 4000)), _got = onnx_tensor_to_array(_tensor), _want = onnx_tensor_to_array(_w);
            if (_step > 1 && _n mod _step == 0) _step++;
            for (var _k = 0; _k < _n; _k += _step)
            {
                var _off = abs(_got[_k] - _want[_k]);
                if (is_nan(_off) || _off > _tolerance + _relative * abs(_want[_k]))
                {
                    if (_why == "") _why = "number " + string(_k) + " is " + string_format(_got[_k], 1, 7) + ", want " + string_format(_want[_k], 1, 7);
                }
                else _worst = max(_worst, _off);
            }
        }
        if (_w > 0) onnx_tensor_free(_w);
        return onnx_check(_name, _why == "", _why);
    };

    static without_tolerance = function(_o)
    {
        var _c = {}, _names = variable_struct_get_names(_o);
        for (var _i = 0; _i < array_length(_names); _i++) if (_names[_i] != "tol") _c[$ _names[_i]] = _o[$ _names[_i]];
        return _c;
    };

    static check_boxes = function(_name, _o, _r)
    {
        var _b = load_case(_r.boxes), _s = load_case(_r.scores), _w = load_case(_r.want), _corners = load_case(_r.corners);
        var _found = onnx_nms(_b, _s, onnx_box_options({ box_format: _o.box_format, score_threshold: _o.score, overlap_threshold: _o.overlap, max_boxes: _o.most, classes_first: _o.classes_first })).boxes;
        var _want = onnx_tensor_to_array(_w), _c = onnx_tensor_to_array(_corners), _wrong = 0, _places = 0;
        for (var _i = 0; _i < min(array_length(_found), array_length(_want) div 2); _i++)
        {
            var _x = _found[_i], _at = _x.box_index * 4;
            if (_x.class_index != _want[_i * 2] || _x.box_index != _want[_i * 2 + 1]) _wrong++;
            if (abs(_x.left - _c[_at]) + abs(_x.top - _c[_at + 1]) + abs(_x.left + _x.box_width - _c[_at + 2]) + abs(_x.top + _x.box_height - _c[_at + 3]) > 0.01) _places++;
        }
        onnx_check(_name, array_length(_found) == array_length(_want) div 2 && _wrong == 0 && _places == 0, string(array_length(_found)) + " boxes, " + string(_wrong) + " wrong, " + string(_places) + " in a wrong place");
        onnx_tensor_free(_b);
        onnx_tensor_free(_s);
        onnx_tensor_free(_w);
        onnx_tensor_free(_corners);
    };

}

// ---------------------------------------------------------------------------------------------------------------------
// The steps
// ---------------------------------------------------------------------------------------------------------------------

function onnx_step_library()
{
    onnx_check("version", string_count(".", onnx_get_version()) == 2);
    onnx_check_eq("availability", onnx_get_availability(), OnnxStatus.Ok);
    onnx_check("ONNX Runtime 1.23.2", string_pos("1.23.2", onnx_get_runtime_version()) == 1, onnx_get_runtime_version() + " " + onnx_last_error());
    onnx_check("the processor is always there", onnx_has_accelerator(OnnxAccelerator.Processor));
    onnx_check("no such accelerator", !onnx_has_accelerator(99));
    onnx_check_eq("name of an accelerator", onnx_get_accelerator_name(OnnxAccelerator.CoreML), "Core ML");
    onnx_check_eq("name of none", onnx_get_accelerator_name(99), "");
    var _has = "";
    for (var _a = OnnxAccelerator.CoreML; _a <= OnnxAccelerator.WebGPU; _a++) if (onnx_has_accelerator(_a)) _has += " " + onnx_get_accelerator_name(_a);
    onnx_log("accelerators in this build:" + (_has == "" ? " none" : _has) + (onnx_has_accelerator(OnnxAccelerator.Hardware) ? "; Hardware is one of them" : "; Hardware means the processor"));
}

function onnx_step_tensors()
{
    var _before = onnx_get_stats(), _t = onnx_tensor_create(OnnxType.Float32, [2, 3]), _i = onnx_tensor_get_info(_t);
    onnx_check("create", _t > 0, onnx_last_error());
    onnx_check("info", _i.valid && _i.tensor_type == OnnxType.Float32 && array_equals(_i.shape, [2, 3]) && _i.element_count == 6 && _i.element_bytes == 4 && _i.byte_size == 24);
    onnx_check("new tensors are full of zeros", array_equals(onnx_tensor_to_array(_t), [0, 0, 0, 0, 0, 0]));
    onnx_check_eq("set", onnx_tensor_set(_t, 4, 2.5), OnnxStatus.Ok);
    onnx_check_eq("get", onnx_tensor_get(_t, 4), 2.5);
    onnx_check_eq("fill", onnx_tensor_fill(_t, -3), OnnxStatus.Ok);
    onnx_check("fill reaches the end", array_equals(onnx_tensor_to_array(_t), [-3, -3, -3, -3, -3, -3]));
    onnx_check_eq("reshape with -1", onnx_tensor_reshape(_t, [3, -1]), OnnxStatus.Ok);
    onnx_check("reshaped", array_equals(onnx_tensor_get_info(_t).shape, [3, 2]));
    onnx_check_eq("reshape to another size", onnx_tensor_reshape(_t, [4, 2]), OnnxStatus.ShapeMismatch);
    var _stats = onnx_get_stats();
    onnx_check("stats", _stats.tensors == _before.tensors + 1 && _stats.tensor_bytes >= _before.tensor_bytes + 24);
    onnx_check_eq("free", onnx_tensor_free(_t), OnnxStatus.Ok);
    onnx_check("freed", !onnx_tensor_is_valid(_t) && onnx_tensor_free(_t) == OnnxStatus.InvalidHandle);
    // conversions: rounded, and held inside the range of the type
    var _a = [0, 1.4, 1.6, -1.6, 300, -300, 70000, 5000000000], _types = [OnnxType.Uint8, OnnxType.Int8, OnnxType.Uint16, OnnxType.Int16, OnnxType.Int32, OnnxType.Uint32, OnnxType.Int64, OnnxType.Bool];
    var _want = [[0, 1, 2, 0, 255, 0, 255, 255], [0, 1, 2, -2, 127, -128, 127, 127], [0, 1, 2, 0, 300, 0, 65535, 65535], [0, 1, 2, -2, 300, -300, 32767, 32767],
        [0, 1, 2, -2, 300, -300, 70000, 2147483647], [0, 1, 2, 0, 300, 0, 70000, 4294967295], [0, 1, 2, -2, 300, -300, 70000, 5000000000], [0, 1, 1, 1, 1, 1, 1, 1]];
    for (var _k = 0; _k < array_length(_types); _k++)
    {
        var _c = onnx_tensor_from_array(_a, undefined, _types[_k]), _got = onnx_tensor_to_array(_c);
        // one by one: in a browser array_equals finds 5000000000 (an int64 there) different from the same real
        var _same = array_length(_got) == array_length(_want[_k]);
        for (var _j = 0; _same && _j < array_length(_got); _j++) _same = real(_got[_j]) == real(_want[_k][_j]);
        onnx_check("numbers as type " + string(_types[_k]), _same, _got);
        onnx_tensor_free(_c);
    }
    // a buffer with an offset
    var _b = buffer_create(64, buffer_fixed, 1), _f = onnx_tensor_create(OnnxType.Float32, [4]);
    buffer_seek(_b, buffer_seek_start, 3);
    for (var _k = 0; _k < 3; _k++) buffer_write(_b, buffer_s16, 100 * _k - 100);
    onnx_check_eq("write from a buffer", onnx_tensor_write(_f, 1, 3, _b, 3, OnnxType.Int16), OnnxStatus.Ok);
    onnx_check("written", array_equals(onnx_tensor_to_array(_f), [0, -100, 0, 100]));
    onnx_check_eq("read into a buffer", onnx_tensor_read(_f, 1, 2, _b, 21, OnnxType.Float32), 2);
    buffer_set_used_size(_b, 64);
    onnx_check_eq("read numbers", buffer_peek(_b, 21, buffer_f32), -100);
    onnx_check_eq("a buffer that is too small", onnx_tensor_read(_f, 0, 4, _b, 50, OnnxType.Float32), OnnxStatus.BufferTooSmall);
    buffer_delete(_b);
    // more than the 65,535 numbers that an array can have in an extension call
    var _big = array_create(100000);
    for (var _k = 0; _k < 100000; _k++) _big[_k] = _k;
    var _long = onnx_tensor_from_array(_big, [100, 1000]), _r = onnx_tensor_get_range(_long);
    onnx_check("a long array", _r.minimum == 0 && _r.maximum == 99999 && _r.maximum_index == 99999 && abs(_r.average - 49999.5) < 0.01, _r);
    onnx_tensor_free(_long);
    onnx_tensor_free(_f);
    onnx_check_eq("everything was freed", onnx_get_stats().tensors, _before.tensors);
}

function onnx_step_tensor_errors()
{
    onnx_check_eq("a shape with -1", onnx_tensor_create(OnnxType.Float32, [2, -1]), OnnxStatus.InvalidArgument);
    onnx_check("the error has words", string_length(onnx_last_error()) > 10, onnx_last_error());
    onnx_check_eq("a type that is none", onnx_tensor_create(8, [2]), OnnxStatus.InvalidArgument);
    onnx_check("a shape that is too large", onnx_tensor_create(OnnxType.Float32, [100000, 100000]) < 0);
    onnx_check_eq("info of no tensor", onnx_tensor_get_info(12345678).valid, false);
    onnx_check_eq("fill no tensor", onnx_tensor_fill(12345678, 1), OnnxStatus.InvalidHandle);
    onnx_check_eq("softmax of no tensor", onnx_tensor_softmax(12345678, -1), OnnxStatus.InvalidHandle);
    var _t = onnx_tensor_create(OnnxType.Int32, [2, 3]);
    onnx_check_eq("softmax of whole numbers", onnx_tensor_softmax(_t, -1), OnnxStatus.TypeMismatch);
    onnx_check_eq("an axis that is not there", onnx_tensor_argmax(_t, 2), OnnxStatus.OutOfRange);
    onnx_check_eq("set past the end", onnx_tensor_set(_t, 6, 1), OnnxStatus.OutOfRange);
    onnx_check_eq("slice along an axis that is not there", onnx_tensor_slice(_t, -3, 0, 1), OnnxStatus.OutOfRange);
    onnx_check("slice past the end", onnx_tensor_slice(_t, 1, 2, 2) < 0);
    onnx_check("transpose with an axis twice", onnx_tensor_transpose(_t, [0, 0]) < 0);
    onnx_check_eq("an empty top", array_length(onnx_tensor_top_k(_t, 0).indices), 0);
    onnx_check_eq("boxes with wrong shapes", array_length(onnx_nms(_t, _t, undefined).boxes), 0);
    onnx_tensor_free(_t);
    // an empty tensor is a tensor
    var _e = onnx_tensor_create(OnnxType.Float32, [0, 4]);
    onnx_check("an empty tensor", _e > 0 && onnx_tensor_get_info(_e).element_count == 0 && array_length(onnx_tensor_to_array(_e)) == 0);
    onnx_tensor_free(_e);
    var _s = onnx_tensor_create(OnnxType.Float32, []);
    onnx_check_eq("a single number has no shape", onnx_tensor_get_info(_s).element_count, 1);
    onnx_tensor_free(_s);
}

function onnx_step_read_cases()
{
    // both files with one way for every platform: an HTML5 game fetches them
    expect(2);
    onnx_demo_read("onnx/tests/cases.json", method(self, function(_b)
    {
        if (onnx_check("cases.json", _b >= 0))
        {
            cases = json_parse(buffer_read(_b, buffer_text));
            buffer_delete(_b);
        }
        arrived();
    }));
    onnx_demo_read("onnx/tests/cases.bin", method(self, function(_b)
    {
        onnx_check("cases.bin", _b >= 0);
        data = _b;
        arrived();
    }));
}

function onnx_step_helpers()
{
    if (cases == undefined || data < 0) return;
    var _left = onnx_get_stats().tensors;
    for (var _i = 0; _i < array_length(cases.helpers); _i++)
    {
        onnx_check_helper(self, _i);
    }
    onnx_check_eq("the helpers left nothing behind", onnx_get_stats().tensors, _left);
    // sound back into samples
    var _s = onnx_tensor_from_array([0, 0.5, -0.5, 1, -1, 2, -2]), _b = buffer_create(16, buffer_fixed, 1), _got = [];
    onnx_check_eq("to audio", onnx_tensor_to_audio(_s, _b, 1), 7);
    buffer_set_used_size(_b, 16);
    buffer_seek(_b, buffer_seek_start, 1);
    repeat (7) array_push(_got, buffer_read(_b, buffer_s16));
    onnx_check("samples", _got[0] == 0 && abs(_got[1] - 16384) <= 1 && _got[3] == 32767 && _got[5] == 32767 && _got[6] == -32768, _got);
    buffer_delete(_b);
    onnx_tensor_free(_s);
    // a sound made after another one was freed: in browsers every second one was silent (see tools/web/bridge.js)
    static _pcm = buffer_create(3200, buffer_fixed, 2);     // it stays: GameMaker can still hold it for a moment
    buffer_set_used_size(_pcm, 3200);
    for (var _i = 0; _i < 6; _i++)
    {
        var _sound = audio_create_buffer_sound(_pcm, buffer_s16, 16000, 0, 3200, audio_mono);
        onnx_check("sound " + string(_i + 1) + " after a freed one", audio_exists(_sound), _sound);
        audio_free_buffer_sound(_sound);
    }
    var _f = onnx_image_get_fit(200, 100, 64, 64, OnnxFit.Contain);
    onnx_check("fit of a picture", _f.scale_x == 0.32 && _f.scale_y == 0.32 && _f.offset_x == 0 && _f.offset_y == 16, _f);
    var _box = onnx_box_to_picture({ left: 32, top: 32, box_width: 16, box_height: 8 }, _f);
    onnx_check("a box back in the picture", _box.left == 100 && _box.top == 50 && _box.box_width == 50 && _box.box_height == 25, _box);
    onnx_check_eq("a wav file that is none", onnx_tensor_from_wav(data, 0, 2000, undefined), OnnxStatus.LoadFailed);
}

function onnx_step_tools()
{
    // a surface into a tensor and back: the same colours
    var _s = surface_create(40, 30);
    surface_set_target(_s);
    draw_clear(make_colour_rgb(200, 100, 50));
    draw_set_colour(make_colour_rgb(10, 20, 250));
    draw_rectangle(0, 0, 19, 29, false);
    draw_set_colour(c_white);
    surface_reset_target();
    var _t = onnx_tensor_from_surface(_s, { scale: 1 }), _i = onnx_tensor_get_info(_t);
    onnx_check("a tensor from a surface", array_equals(_i.shape, [1, 3, 30, 40]), _i.shape);
    onnx_check("its planes", onnx_tensor_get(_t, 5) == 10 && onnx_tensor_get(_t, 35) == 200 && onnx_tensor_get(_t, 2400 + 5) == 250 && onnx_tensor_get(_t, 2400 + 35) == 50);
    var _back = onnx_tensor_to_surface(_t, -1, { scale: 1 });
    onnx_check("a surface from a tensor", surface_get_width(_back) == 40 && surface_get_height(_back) == 30);
    var _l = surface_getpixel(_back, 5, 15), _r = surface_getpixel(_back, 35, 15);
    onnx_check("its colours", colour_get_red(_l) == 10 && colour_get_blue(_l) == 250 && colour_get_red(_r) == 200 && colour_get_green(_r) == 100, string(_l) + " " + string(_r));
    // cut out
    var _mask = onnx_tensor_from_array([1, 0], [1, 2]);
    onnx_check_eq("cut out", onnx_tensor_to_alpha(_mask, _back, { scale: 255 }), OnnxStatus.Ok);
    var _b = buffer_create(40 * 30 * 4, buffer_fixed, 1);
    buffer_get_surface(_b, _back, 0);
    onnx_check("solid on one side", buffer_peek(_b, 4 * 5 + 3, buffer_u8) > 250 && buffer_peek(_b, 4 * 35 + 3, buffer_u8) < 5 && buffer_peek(_b, 4 * 5 + 2, buffer_u8) == 250);
    buffer_delete(_b);
    onnx_tensor_free(_mask);
    onnx_tensor_free(_t);
    surface_free(_s);
    surface_free(_back);
    onnx_check_eq("a surface that is none", onnx_tensor_from_surface(-1), OnnxStatus.InvalidArgument);
}

function onnx_step_listener()
{
    var _l = new OnnxListener(0.5, 1000), _b = buffer_create(600, buffer_fixed, 2), _n = 0, _t = 0;
    repeat (7)  // 7 x 300 samples at 1000 per second
    {
        buffer_seek(_b, buffer_seek_start, 0);
        repeat (300) buffer_write(_b, buffer_s16, _n++);
        _l.push(_b, 0, 600, 1000);
    }
    onnx_check("a listener hears", _l.ready(1) && !_l.ready(0.1));
    _t = _l.get_tensor();
    var _a = onnx_tensor_to_array(_t), _good = array_length(_a) == 500;
    var _wrong = "";
    for (var _i = 0; _good && _i < 500; _i++)
    {
        _good = abs(_a[_i] * 32768 - (1600 + _i)) < 0.01;
        if (!_good) _wrong = string(_i) + " is " + string(_a[_i] * 32768);
    }
    onnx_check("the last moments in order", _good, string(array_length(_a)) + " samples, " + _wrong);
    onnx_tensor_free(_t);
    _l.clear();
    _t = _l.get_tensor();
    onnx_check_eq("forgotten", onnx_tensor_get_range(_t).maximum, 0);
    onnx_tensor_free(_t);
    _l.destroy();
    buffer_delete(_b);
}

/// Every model of make_tests.py, with its inputs, against the outputs of Python's ONNX Runtime
function onnx_step_reference_models()
{
    var _me = self;    // inside a struct literal, self is the new struct
    if (cases == undefined || data < 0) return;
    left = onnx_get_stats().tensors;
    models = {};
    for (var _i = 0; _i < array_length(cases.models); _i++)
    {
        var _c = cases.models[_i], _in = [], _names = [];
        if (!variable_struct_exists(models, _c.file)) models[$ _c.file] = onnx_session_load("onnx/tests/" + _c.file + ".onnx", undefined, function(_i) {});
        for (var _k = 0; _k < array_length(_c.ins); _k++)
        {
            array_push(_in, load_case(_c.ins[_k]));
            array_push(_names, _c.ins[_k].name);
        }
        // asked before the model has loaded: the run waits for it. The inputs are freed at once
        expect();
        var _run = onnx_run(models[$ _c.file], _in, onnx_run_options({ input_names: _names }), method({ me: _me, which: _c }, function(_r)
        {
            onnx_check("run " + which.file, _r.success && array_length(_r.outputs) == array_length(which.outs), _r.error_message);
            for (var _k = 0; _k < array_length(_r.outputs); _k++)
            {
                onnx_check_eq(which.file + ": name of output " + string(_k), _r.output_names[_k], which.outs[_k].name);
                me.same(which.file + ": " + _r.output_names[_k], _r.outputs[_k], which.outs[_k], which.file == "types" && which.outs[_k].name != "total" ? 0 : 0.00002, 0.00002);
            }
            onnx_result_free(_r);
            me.arrived();
        }));
        onnx_check("ask for " + _c.file, _run > 0 && onnx_run_is_active(_run), onnx_last_error());
        for (var _k = 0; _k < array_length(_in); _k++) onnx_tensor_free(_in[_k]);
    }
}

function onnx_step_session_facts()
{
    if (cases == undefined) return;
    onnx_check_eq("the runs left nothing behind", onnx_get_stats().tensors, left);
    var _s = models.basics, _i = onnx_session_get_info(_s);
    onnx_check("ready", onnx_session_is_ready(_s) && _i.ready && _i.status == OnnxStatus.Ok);
    onnx_check("inputs and outputs", _i.input_count == 1 && _i.output_count == 1);
    onnx_check_eq("producer", _i.producer, "GMONNX tools");
    onnx_check_eq("graph", _i.graph_name, "double_plus_one");
    onnx_check_eq("description", _i.description, "y = 2 x + 1");
    onnx_check_eq("model version", _i.model_version, 42);
    onnx_check("metadata keys", array_equals(_i.metadata_keys, ["author", "empty", "labels"]), _i.metadata_keys);
    onnx_check_eq("metadata", onnx_session_get_metadata(_s, "labels"), "cat,dog,ñandú");
    onnx_check_eq("metadata that is not there", onnx_session_get_metadata(_s, "nothing"), "");
    onnx_check("accelerator", _i.accelerator == OnnxAccelerator.Processor && _i.accelerator_name == "Processor" && _i.fallback_reason == "");
    onnx_check("threads and time", _i.threads >= 1 && _i.load_ms > 0, _i);
    var _v = onnx_session_get_input(_s, 0);
    onnx_check("an input", _v.found && _v.name == "x" && _v.tensor_type == OnnxType.Float32 && array_equals(_v.shape, [-1, 3]) && array_equals(_v.dimension_names, ["batch", ""]), _v);
    onnx_check("an input that is not there", !onnx_session_get_input(_s, 1).found);
    _v = onnx_session_get_output(models.several, 3);
    onnx_check("an output", _v.found && _v.name == "size" && _v.tensor_type == OnnxType.Int64 && array_equals(_v.shape, [2]), _v);
    var _types = onnx_session_get_info(models.types), _good = _types.input_count == 12 && _types.output_count == 13, _want = [1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13];
    for (var _k = 0; _k < 12; _k++) if (onnx_session_get_input(models.types, _k).tensor_type != _want[_k]) _good = false;
    onnx_check("every type by its number", _good);
    var _st = onnx_session_get_stats(_s);
    onnx_check("times of the runs", _st.run_count == 2 && _st.failed_count == 0 && _st.waiting == 0 && _st.best_ms <= _st.average_ms && _st.average_ms <= _st.worst_ms && _st.worst_ms > 0, _st);
    onnx_check_eq("no such session", onnx_session_get_info(99999).status, OnnxStatus.InvalidHandle);
    onnx_check("no such session is not ready", !onnx_session_is_ready(99999));
    if (os_browser == browser_not_a_browser) onnx_log("net.onnx: " + string(onnx_session_get_info(models.net).node_count) + " steps after optimising, " + string(_i.threads) + " threads");
    // a model with an output that is text: the rest of it works
    text_model = onnx_session_load("onnx/tests/text.onnx", undefined, method(self, function(_i)
    {
        onnx_check("a model with text", _i.ready && onnx_session_get_output(_i.session, 0).tensor_type == OnnxType.Unknown && onnx_session_get_output(_i.session, 1).tensor_type == OnnxType.Float32, _i.error_message);
        arrived();
    }));
    var _x = onnx_tensor_from_array([1, 2, 3]);
    expect(3);
    onnx_run(text_model, [_x], undefined, method(self, function(_r)
    {
        onnx_check("only the outputs with numbers", _r.success && array_equals(_r.output_names, ["minus"]) && array_equals(onnx_tensor_to_array(_r.outputs[0]), [-1, -2, -3]), _r.error_message);
        onnx_result_free(_r);
        arrived();
    }));
    onnx_run(text_model, [_x], onnx_run_options({ output_names: ["labels"] }), method(self, function(_r)
    {
        onnx_check_eq("asking for the text", _r.status, OnnxStatus.NotSupported);
        onnx_session_free(_r.session);
        arrived();
    }));
    onnx_tensor_free(_x);
}

function onnx_step_wrong_models()
{
    expect(3);
    var _s = onnx_session_load("onnx/tests/nothing_here.onnx", undefined, method(self, function(_i)
    {
        onnx_check("a file that is not there", !_i.ready && _i.status == OnnxStatus.FileNotFound && string_length(_i.error_message) > 5, _i.error_message);
        // a run after the model has failed
        var _x = onnx_tensor_from_array([1, 2, 3], [1, 3]);
        onnx_run(_i.session, [_x], undefined, method(self, function(_r)
        {
            onnx_check("a run of it", !_r.success && _r.status == OnnxStatus.FileNotFound && array_length(_r.outputs) == 0, _r.error_message);
            onnx_session_free(_r.session);
            arrived();
        }));
        onnx_tensor_free(_x);
        arrived();
    }));
    onnx_check("a session that loads is not ready", _s > 0 && !onnx_session_is_ready(_s) && onnx_session_get_info(_s).status == OnnxStatus.NotReady);
    var _b = buffer_create(5000, buffer_fixed, 1);
    for (var _i = 0; _i < 5000; _i++) buffer_write(_b, buffer_u8, (_i * 37) & 255);
    onnx_session_load_buffer(_b, 0, 5000, undefined, method(self, function(_i)
    {
        onnx_check("a damaged model", !_i.ready && _i.status == OnnxStatus.LoadFailed && _i.error_message != "", _i.error_message);
        onnx_session_free(_i.session);
        arrived();
    }));
    onnx_check_eq("a model past the buffer's end", onnx_session_load_buffer(_b, 4000, 2000, undefined, function() {}), OnnxStatus.BufferTooSmall);
    buffer_delete(_b);
    onnx_check_eq("no path", onnx_session_load("", undefined, function() {}), OnnxStatus.InvalidArgument);
    onnx_check_eq("free no session", onnx_session_free(99999), OnnxStatus.InvalidHandle);
}

function onnx_step_wrong_runs()
{
    var _me = self;    // inside a struct literal, self is the new struct
    if (cases == undefined) return;
    var _good = onnx_tensor_create(OnnxType.Float32, [2, 3]), _shape = onnx_tensor_create(OnnxType.Float32, [2, 4]), _type = onnx_tensor_create(OnnxType.Int32, [2, 3]);
    var _try = function(_name, _inputs, _options, _status)
    {
        var _me = self;
        expect();
        var _run = onnx_run(models.basics, _inputs, _options, method({ me: _me, name_: _name, want: _status }, function(_r)
        {
            onnx_check(name_, _r.status == want && _r.error_message != "" && array_length(_r.outputs) == 0, string(_r.status) + " " + _r.error_message);
            me.arrived();
        }));
        if (_run < 0) onnx_check(_name, false, onnx_last_error());
    };
    _try("a wrong shape", [_shape], undefined, OnnxStatus.ShapeMismatch);
    _try("a wrong type", [_type], undefined, OnnxStatus.TypeMismatch);
    _try("too many tensors", [_good, _good], undefined, OnnxStatus.InvalidArgument);
    _try("an input that is not there", [_good], onnx_run_options({ input_names: ["nothing"] }), OnnxStatus.InvalidArgument);
    _try("an output that is not there", [_good], onnx_run_options({ output_names: ["nothing"] }), OnnxStatus.InvalidArgument);
    onnx_check_eq("a tensor that was freed", onnx_run(models.basics, [12345678], undefined, function() {}), OnnxStatus.InvalidHandle);
    onnx_check_eq("a session that was freed", onnx_run(99999, [_good], undefined, function() {}), OnnxStatus.InvalidHandle);
    onnx_check_eq("names that are too many", onnx_run(models.basics, [_good], onnx_run_options({ input_names: ["x", "y"] }), function() {}), OnnxStatus.InvalidArgument);
    onnx_check_eq("cancel no run", onnx_run_cancel(12345678), OnnxStatus.InvalidHandle);
    onnx_tensor_free(_good);
    onnx_tensor_free(_shape);
    onnx_tensor_free(_type);
}

function onnx_step_choices()
{
    if (cases == undefined) return;
    var _a = onnx_tensor_from_array([1, 2, 3, 4], [2, 2]), _b = onnx_tensor_from_array([10, 20, 30, 40], [2, 2]);
    mine = onnx_tensor_create(OnnxType.Float32, [1]);
    expect(3);
    onnx_run_named(models.several, { b: _b, a: _a }, method(self, function(_r)
    {
        onnx_check("outputs in my order", _r.success && array_equals(_r.output_names, ["product", "sum"]), _r.error_message);
        onnx_check("into my tensor", _r.outputs[1] == mine && array_equals(onnx_tensor_to_array(mine), [11, 22, 33, 44]) && array_equals(onnx_tensor_get_info(mine).shape, [2, 2]));
        onnx_check("product", array_equals(onnx_tensor_to_array(onnx_result_get(_r, "product")), [50, 110, 110, 250]));
        onnx_check_eq("no such output", onnx_result_get(_r, "nothing"), 0);
        onnx_result_free(_r);
        onnx_check("a result is freed once", !onnx_tensor_is_valid(mine) && array_length(_r.outputs) == 0);
        arrived();
    }), { output_names: ["product", "sum"], output_tensors: [0, mine] });
    // a run keeps what its inputs held when it was asked
    onnx_run(models.several, [_a, _b], undefined, method(self, function(_r)
    {
        onnx_check("later changes don't matter", array_equals(onnx_tensor_to_array(_r.outputs[0]), [11, 22, 33, 44]), onnx_tensor_to_array(_r.outputs[0]));
        onnx_result_free(_r);
        arrived();
    }));
    onnx_tensor_fill(_a, 1000);
    onnx_check_eq("the change is there", onnx_tensor_get(_a, 3), 1000);
    onnx_tensor_free(_a);
    onnx_tensor_free(_b);
    // fixed sizes and a first run
    onnx_session_load("onnx/tests/several.onnx", onnx_session_options({ dimension_names: ["rows", "columns"], dimension_values: [2, 8], warm_up: true, threads: 2 }), method(self, function(_i)
    {
        onnx_check("fixed sizes", _i.ready, _i.error_message);
        onnx_log("several.onnx: loaded in " + string(_i.load_ms) + " ms, first run " + string(_i.warm_up_ms) + " ms, input shape " + string(onnx_session_get_input(_i.session, 0).shape));
        onnx_check("warmed up", _i.warm_up_ms > 0, _i.warm_up_ms);
        onnx_check_eq("the first run doesn't count", onnx_session_get_stats(_i.session).run_count, 0);
        if (os_browser == browser_not_a_browser) onnx_check_eq("two threads", _i.threads, 2);
        onnx_session_free(_i.session);
        arrived();
    }));
    onnx_check_eq("sizes without names", onnx_session_load("onnx/tests/several.onnx", onnx_session_options({ dimension_values: [2] }), function() {}), OnnxStatus.InvalidArgument);
    onnx_check_eq("an accelerator that is none", onnx_session_load("onnx/tests/several.onnx", onnx_session_options({ accelerator: 55 }), function() {}), OnnxStatus.InvalidArgument);
}

/// A run of a minute, cancelled; the game never waits
function onnx_step_cancelling()
{
    if (cases == undefined) return;
    var _web = os_browser != browser_not_a_browser;  // a browser can't stop a run: it has to be a shorter one
    var _rounds = onnx_tensor_from_array([_web ? 20000 : 100000000], [], OnnxType.Int64), _m = onnx_tensor_create(OnnxType.Float32, [128, 128]);
    onnx_tensor_fill(_m, 0.01);
    expect(2);
    slowest_frame = 0;
    watch_frames = true;
    calls = 0;
    long_session = onnx_session_load("onnx/tests/long.onnx", undefined, function() {});
    var _told = method(self, function(_r)
    {
        calls++;
        onnx_check_eq("cancelled", _r.status, OnnxStatus.Cancelled);
        onnx_check_eq("without outputs", array_length(_r.outputs), 0);
        arrived();
    });
    long_run = onnx_run(long_session, [_rounds, _m], undefined, _told);
    onnx_run(long_session, [_rounds, _m], undefined, _told);
    onnx_tensor_free(_rounds);
    onnx_tensor_free(_m);
    call_later(1, time_source_units_seconds, method(self, function()
    {
        onnx_check("still working after a second", onnx_run_is_active(long_run));
        onnx_check_eq("two are on their way", onnx_session_get_stats(long_session).waiting, 2);
        onnx_check_eq("cancel one", onnx_run_cancel(long_run), OnnxStatus.Ok);
        onnx_check("it is over", !onnx_run_is_active(long_run) && onnx_run_cancel(long_run) == OnnxStatus.InvalidHandle);
        onnx_check_eq("cancel the rest", onnx_session_cancel(long_session), OnnxStatus.Ok);
        onnx_check_eq("nothing is on its way", onnx_session_get_stats(long_session).waiting, 0);
        since = current_time;
    }));
}

/// The session works again after that, and can be freed in the middle of a run
function onnx_step_freeing()
{
    if (cases == undefined) return;
    watch_frames = false;
    onnx_check_eq("each callback came once", calls, 2);
    onnx_log("slowest frame during the long run: " + string(slowest_frame) + " ms");
    expect(2);
    var _short = onnx_tensor_from_array([3], [], OnnxType.Int64), _m = onnx_tensor_create(OnnxType.Float32, [128, 128]);
    after_cancel = current_time;
    onnx_run(long_session, [_short, _m], undefined, method(self, function(_r)
    {
        onnx_check("runs again after cancelling", _r.success, _r.error_message);
        onnx_log("the next run had its answer " + string(current_time - after_cancel) + " ms later");
        onnx_result_free(_r);
        var _rounds = onnx_tensor_from_array([os_browser == browser_not_a_browser ? 100000000 : 2000], [], OnnxType.Int64), _m = onnx_tensor_create(OnnxType.Float32, [128, 128]);
        onnx_run(long_session, [_rounds, _m], undefined, method(self, function(_r)
        {
            onnx_check_eq("a run of a freed session", _r.status, OnnxStatus.Cancelled);
            arrived();
        }));
        onnx_tensor_free(_rounds);
        onnx_tensor_free(_m);
        call_later(0.3, time_source_units_seconds, method(self, function()
        {
            onnx_check_eq("free a session that works", onnx_session_free(long_session), OnnxStatus.Ok);
        }));
        arrived();
    }));
    onnx_tensor_free(_short);
    onnx_tensor_free(_m);
    // freed while it loads: its callback comes too
    expect();
    var _s = onnx_session_load("onnx/tests/net.onnx", undefined, method(self, function(_i)
    {
        onnx_check("freed while it loads", !_i.ready && _i.status == OnnxStatus.Cancelled, _i.status);
        arrived();
    }));
    onnx_session_free(_s);
}

/// Four sessions of the same model at once, each with ten runs in a row
function onnx_step_side_by_side()
{
    var _me = self;    // inside a struct literal, self is the new struct
    if (cases == undefined) return;
    four = [];
    order = [0, 0, 0, 0];
    repeat (4) array_push(four, onnx_session_load("onnx/tests/basics.onnx", onnx_session_options({ threads: 1 }), function() {}));
    for (var _k = 0; _k < 10; _k++)
    {
        for (var _s = 0; _s < 4; _s++)
        {
            var _x = onnx_tensor_from_array([_s, _k, 1], [1, 3]);
            expect();
            onnx_run(four[_s], [_x], undefined, method({ me: _me, s: _s, k: _k }, function(_r)
            {
                var _y = _r.success ? onnx_tensor_to_array(_r.outputs[0]) : [];
                if (array_equals(_y, [s * 2 + 1, k * 2 + 1, 3]) && me.order[s] == k) me.order[s]++;
                onnx_result_free(_r);
                me.arrived();
            }));
            onnx_tensor_free(_x);
        }
    }
}

function onnx_step_accelerators()
{
    var _me = self;    // inside a struct literal, self is the new struct
    if (cases == undefined) return;
    onnx_check("40 runs in 4 sessions, in order", array_equals(order, [10, 10, 10, 10]), order);
    for (var _i = 0; _i < 4; _i++) onnx_session_free(four[_i]);
    var _case = undefined;
    for (var _i = 0; _i < array_length(cases.models); _i++) if (cases.models[_i].file == "net") _case = cases.models[_i];
    for (var _a = 0; _a <= OnnxAccelerator.WebGPU; _a++)
    {
        if (onnx_get_accelerator_name(_a) == "") continue;
        expect(2);
        var _s = onnx_session_load("onnx/tests/net.onnx", onnx_session_options({ accelerator: _a }), method({ me: _me, asked: _a }, function(_i)
        {
            var _n = onnx_get_accelerator_name(asked);
            onnx_log(_n + " -> " + _i.accelerator_name + ", " + string(_i.accelerated_nodes) + " of " + string(_i.node_count) + " steps, loaded in " + string(_i.load_ms) + " ms" + (_i.fallback_reason == "" ? "" : " (" + _i.fallback_reason + ")"));
            onnx_check(_n + " loads", _i.ready, _i.error_message);
            onnx_check(_n + " says what it does", (asked < 10 && onnx_has_accelerator(asked)) || _i.accelerator == asked || _i.fallback_reason != "");
            me.arrived();
        }));
        var _x = load_case(_case.ins[0]);
        onnx_run(_s, [_x], undefined, method({ me: _me, asked: _a, which: _case }, function(_r)
        {
            me.same(onnx_get_accelerator_name(asked) + " has the same result", _r.success ? _r.outputs[0] : 0, which.outs[0], 0.002);
            onnx_result_free(_r);
            onnx_session_free(_r.session);
            me.arrived();
        }));
        onnx_tensor_free(_x);
    }
    // without a way back
    var _missing = OnnxAccelerator.CoreML;
    while (onnx_has_accelerator(_missing)) _missing++;
    expect();
    onnx_session_load("onnx/tests/net.onnx", onnx_session_options({ accelerator: _missing, allow_fallback: false }), method(self, function(_i)
    {
        onnx_check("no accelerator, no fallback", !_i.ready && _i.status == OnnxStatus.LoadFailed && _i.error_message != "", _i.error_message);
        onnx_session_free(_i.session);
        arrived();
    }));
}

/// Times of a network of 5 convolutions on a picture of 128 x 128, on everything this device has
function onnx_step_benchmark()
{
    var _me = self;    // inside a struct literal, self is the new struct
    if (cases == undefined) return;
    var _in = undefined;
    for (var _i = 0; _i < array_length(cases.models); _i++) if (cases.models[_i].file == "benchmark") _in = cases.models[_i].ins[0];
    for (var _a = 0; _a <= OnnxAccelerator.WebGPU; _a++)
    {
        if (!onnx_has_accelerator(_a) || _a == OnnxAccelerator.Hardware || _a == OnnxAccelerator.Fastest) continue;
        var _threads = _a == OnnxAccelerator.Processor ? [1, 0] : [0];
        for (var _k = 0; _k < array_length(_threads); _k++)
        {
            var _s = onnx_session_load("onnx/tests/benchmark.onnx", onnx_session_options({ accelerator: _a, warm_up: true, threads: _threads[_k] }), function() {}), _x = load_case(_in);
            for (var _i = 0; _i < 20; _i++)
            {
                expect();
                onnx_run(_s, [_x], undefined, method({ me: _me, last: _i == 19 }, function(_r)
                {
                    onnx_result_free(_r);
                    if (last)
                    {
                        var _i = onnx_session_get_info(_r.session), _t = onnx_session_get_stats(_r.session);
                        onnx_check("benchmark", _t.run_count == 20, _r.error_message);
                        onnx_log("benchmark: " + _i.accelerator_name + ", " + string(_i.threads) + " threads: " + string_format(_t.average_ms, 1, 2) + " ms per run, best " + string_format(_t.best_ms, 1, 2));
                        onnx_session_free(_r.session);
                    }
                    me.arrived();
                }));
            }
            onnx_tensor_free(_x);
        }
    }
}

function onnx_step_restart()
{
    expect();
    var _x = onnx_tensor_from_array([1, 2, 3], [1, 3]);
    onnx_check_eq("shut down", onnx_shutdown(), OnnxStatus.Ok);
    var _st = onnx_get_stats();
    onnx_check("nothing is left", _st.sessions == 0 && _st.tensors == 0 && _st.runs == 0 && _st.tensor_bytes == 0 && !onnx_tensor_is_valid(_x), _st);
    _x = onnx_tensor_from_array([1, 2, 3], [1, 3]);
    onnx_run(onnx_session_load("onnx/tests/basics.onnx", undefined, function() {}), [_x], undefined, method(self, function(_r)
    {
        onnx_check("works again after it", _r.success && array_equals(onnx_tensor_to_array(_r.outputs[0]), [3, 5, 7]), _r.error_message);
        onnx_result_free(_r);
        onnx_session_free(_r.session);
        arrived();
    }));
    onnx_tensor_free(_x);
    if (data >= 0) buffer_delete(data);
    data = -1;
}

/// One case of cases.json
/// @ignore
function onnx_check_helper(_me, _i)
{
    var _c = _me.cases.helpers[_i], _o = _c.options, _r = _c.arrays, _t = 0, _name = _c.what + " " + string(_i), _tol = _o[$ "tol"] ?? 0;
    switch (_c.what)
    {
        case "softmax":
            _t = _me.load_case(_r.given);
            onnx_tensor_softmax(_t, _o.axis);
            _me.same(_name, _t, _r.want, 0.000001);
            break;
        case "sigmoid":
            _t = _me.load_case(_r.given);
            onnx_tensor_sigmoid(_t);
            _me.same(_name, _t, _r.want, 0.000001);
            break;
        case "argmax":
            var _x = _me.load_case(_r.given);
            _t = onnx_tensor_argmax(_x, _o.axis);
            _me.same(_name, _t, _r.want, 0);
            onnx_tensor_free(_x);
            break;
        case "transpose":
            var _x = _me.load_case(_r.given);
            _t = onnx_tensor_transpose(_x, _o.axes);
            _me.same(_name, _t, _r.want, 0);
            onnx_tensor_free(_x);
            break;
        case "slice":
            var _x = _me.load_case(_r.given);
            _t = onnx_tensor_slice(_x, _o.axis, _o.start, _o.length);
            _me.same(_name, _t, _r.want, 0);
            onnx_tensor_free(_x);
            break;
        case "half":
            // to half precision: the same bits as numpy
            var _x = _me.load_case(_r.given), _b = -1;
            _t = onnx_tensor_convert(_x, OnnxType.Float16);
            _b = onnx_tensor_to_buffer(_t);
            var _bits = onnx_tensor_from_buffer(_b, _r.want.dims, OnnxType.Uint16);
            _me.same(_name, _bits, _r.want, 0);
            onnx_tensor_free(_bits);
            onnx_tensor_free(_x);
            buffer_delete(_b);
            break;
        case "top_k":
            _t = _me.load_case(_r.given);
            var _k = onnx_tensor_top_k(_t, _o.k), _v = onnx_tensor_from_array(_k.values), _n = onnx_tensor_from_array(_k.indices, undefined, OnnxType.Int32);
            _me.same(_name + " numbers", _v, _r.values, 0);
            _me.same(_name + " places", _n, _r.indices, 0);
            onnx_tensor_free(_v);
            onnx_tensor_free(_n);
            break;
        case "nms": _me.check_boxes(_name, _o, _r); break;
        case "from_image":
            _t = onnx_tensor_from_image(_me.data, _r.pixels.at, _r.pixels.dims[1], _r.pixels.dims[0], onnx_image_options(_me.without_tolerance(_o)));
            _me.same(_name, _t, _r.want, _tol);
            break;
        case "to_image":
            var _x = _me.load_case(_r.given), _w = _r.want.dims[1], _h = _r.want.dims[0], _b = buffer_create(_w * _h * 4, buffer_fixed, 1);
            onnx_check_eq(_name + " works", onnx_tensor_to_image(_x, _b, 0, onnx_picture_options(_o)), OnnxStatus.Ok);
            _t = onnx_tensor_from_buffer(_b, [_h, _w, 4], OnnxType.Uint8);
            _me.same(_name, _t, _r.want, 1);
            onnx_tensor_free(_x);
            buffer_delete(_b);
            break;
        case "from_audio":
            _t = onnx_tensor_from_audio(_me.data, _r.samples.at, _r.samples.total * 2, onnx_audio_options(_me.without_tolerance(_o)));
            _me.same(_name, _t, _r.want, _tol);
            break;
        case "from_wav":
            _t = onnx_tensor_from_wav(_me.data, _r.samples.at, _r.samples.total, undefined);
            _me.same(_name, _t, _r.want, _tol);
            break;
        case "mel":
            var _x = _me.load_case(_r.given);
            _t = onnx_tensor_mel(_x, onnx_mel_options(_me.without_tolerance(_o)));
            _me.same(_name, _t, _r.want, _tol, 0.0001);
            onnx_tensor_free(_x);
            break;
    }
    if (_t > 0) onnx_tensor_free(_t);
}
