// GMONNX demo: files, pictures and sounds, GUI helpers, the log and the autotest switches.

// ---------------------------------------------------------------------------------------------------------------------
// Files and sounds
// ---------------------------------------------------------------------------------------------------------------------

/// Reads an included file: _callback(buffer), or -1 when it isn't there. At once, or in a browser when it has arrived. Delete the buffer
function onnx_demo_read(_path, _callback)
{
    if (os_browser == browser_not_a_browser)
    {
        _callback(file_exists(_path) ? buffer_load(_path) : -1);
        return;
    }
    var _b = buffer_create(1, buffer_grow, 1);
    array_push(global.onnx_reading, { number: buffer_load_async(_b, _path, 0, -1), buffer: _b, callback: _callback });
}

/// obj_onnx_app's Save/Load event
function onnx_demo_read_event()
{
    for (var _i = 0; _i < array_length(global.onnx_reading); _i++)
    {
        var _r = global.onnx_reading[_i];
        if (_r.number != async_load[? "id"]) continue;
        array_delete(global.onnx_reading, _i, 1);
        if (!async_load[? "status"])
        {
            buffer_delete(_r.buffer);
            _r.buffer = -1;
        }
        _r.callback(_r.buffer);
        return;
    }
}

/// A recording: plays it and gives it to a listener at the same time, as a microphone would
function OnnxDemoSound(_name) constructor
{
    name = _name;
    samples = 0;
    pcm = -1;       // 16-bit samples
    rate = 16000;
    sound = -1;
    voice = -1;
    time = 0;
    sent = 0;
    playing = false;

    onnx_demo_read("onnx/sounds/" + _name + ".wav", method(self, function(_b)
    {
        if (_b < 0) return;
        var _t = onnx_tensor_from_wav(_b, 0, buffer_get_size(_b), undefined);
        buffer_delete(_b);
        if (_t < 0) return;
        samples = onnx_tensor_get_info(_t).element_count;
        pcm = buffer_create(samples * 2, buffer_fixed, 2);
        onnx_tensor_to_audio(_t, pcm, 0);
        buffer_set_used_size(pcm, samples * 2);
        onnx_tensor_free(_t);
        sound = audio_create_buffer_sound(pcm, buffer_s16, rate, 0, samples * 2, audio_mono);
    }));

    static start = function()
    {
        stop();
        if (sound < 0) return;
        voice = audio_play_sound(sound, 10, false);
        time = 0;
        sent = 0;
        playing = true;
    };

    static stop = function()
    {
        if (voice >= 0) audio_stop_sound(voice);
        voice = -1;
        playing = false;
    };

    /// Every frame. After the end it goes on with silence for a second
    static feed = function(_listener)
    {
        if (!playing) return;
        time += min(delta_time / 1000000, 0.1);
        var _to = min(floor(time * rate), samples);
        if (_to > sent) _listener.push(pcm, sent * 2, (_to - sent) * 2, rate);
        sent = _to;
        if (time * rate > samples) _listener.push(onnx_demo_silence(), 0, 2 * max(1, floor(rate * delta_time / 1000000)), rate);
        if (time * rate > samples + rate) playing = false;
    };

    static destroy = function()
    {
        stop();
        if (sound >= 0) audio_free_buffer_sound(sound);
        sound = -1;     // its buffer stays: GameMaker can still hold it for a moment, and the demo is small
    };
}

/// @ignore
function onnx_demo_silence()
{
    static _b = -1;
    if (_b < 0)
    {
        _b = buffer_create(32000, buffer_fixed, 2);
        buffer_fill(_b, 0, buffer_u8, 0, 32000);
    }
    return _b;
}

/// The microphone, for the pages that listen. Only after a press on its button
function onnx_demo_microphone_start(_listener)
{
    if (audio_get_recorder_count() <= 0) return false;
    if (os_type == os_android && os_check_permission("android.permission.RECORD_AUDIO") != os_permission_granted)
    {
        os_request_permission("android.permission.RECORD_AUDIO");
        return false;
    }
    global.onnx_recorder = audio_start_recording(0);
    if (global.onnx_recorder < 0) return false;
    global.onnx_recorder_to = _listener;
    var _about = audio_get_recorder_info(0);
    global.onnx_recorder_rate = _about[? "sample_rate"] ?? 16000;
    ds_map_destroy(_about);
    return true;
}

function onnx_demo_microphone_stop()
{
    if (global.onnx_recorder >= 0) audio_stop_recording(global.onnx_recorder);
    global.onnx_recorder = -1;
    global.onnx_recorder_to = undefined;
}

/// obj_onnx_app's Audio Recording event
function onnx_demo_microphone_event()
{
    if (global.onnx_recorder_to == undefined || async_load[? "channel_index"] != 0) return;
    global.onnx_recorder_to.push(async_load[? "buffer_id"], 0, async_load[? "data_len"], global.onnx_recorder_rate);
}

// ---------------------------------------------------------------------------------------------------------------------
// Drawing
// ---------------------------------------------------------------------------------------------------------------------

/// A line about how a model runs: where, and how long
function onnx_demo_status(_x, _y, _session)
{
    var _i = onnx_session_get_info(_session);
    if (_i.status == OnnxStatus.NotReady) onnx_text(_x, _y, "loading the model...", c_ltgray);
    else if (!_i.ready) onnx_text(_x, _y, _i.error_message, c_yellow);
    else
    {
        var _s = onnx_session_get_stats(_session);
        onnx_text(_x, _y, _i.accelerator_name + ", " + string(_i.threads) + (_i.threads == 1 ? " thread, " : " threads, ") + string_format(_s.average_ms, 1, 2) + " ms per run, " + string(_s.run_count) + " runs", c_ltgray);
    }
}

/// A bar from 0 to 1
function onnx_demo_bar(_x, _y, _w, _h, _value, _col)
{
    draw_set_colour(make_colour_rgb(40, 44, 52));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 6, 6, false);
    if (_value > 0.01)
    {
        draw_set_colour(_col);
        draw_roundrect_ext(_x, _y, _x + max(8, _w * _value), _y + _h, 6, 6, false);
    }
    draw_set_colour(c_white);
}

// ---------------------------------------------------------------------------------------------------------------------
// GUI
// ---------------------------------------------------------------------------------------------------------------------

/// Draws text with a dark shadow
function onnx_text(_x, _y, _str, _col = c_white)
{
    draw_set_colour(c_black);
    draw_text(_x + 1, _y + 1, _str);
    draw_set_colour(_col);
    draw_text(_x, _y, _str);
    draw_set_colour(c_white);
}

/// A button in GUI space; returns true when it is clicked this frame
function onnx_button(_x, _y, _w, _h, _label, _selected = false)
{
    var _over = point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    draw_set_colour(_selected ? make_colour_rgb(60, 120, 200) : (_over ? make_colour_rgb(70, 76, 90) : make_colour_rgb(40, 44, 52)));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 10, 10, false);
    draw_set_colour(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_x + _w / 2, _y + _h / 2, _label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    return _over && mouse_check_button_pressed(mb_left);
}

/// A slider in GUI space; returns the value
function onnx_slider(_x, _y, _w, _label, _value, _min, _max)
{
    onnx_text(_x, _y, _label + "  " + string_format(_value, 1, 2), c_ltgray);
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    draw_set_colour(make_colour_rgb(40, 44, 52));
    draw_roundrect_ext(_x, _y + 30, _x + _w, _y + 38, 8, 8, false);
    if (mouse_check_button(mb_left) && point_in_rectangle(_mx, _my, _x - 12, _y + 20, _x + _w + 12, _y + 48))
        _value = round(lerp(_min, _max, clamp((_mx - _x) / _w, 0, 1)) * 20) / 20;
    draw_set_colour(make_colour_rgb(90, 160, 250));
    draw_circle(_x + (_value - _min) / (_max - _min) * _w, _y + 34, 10, false);
    draw_set_colour(c_white);
    return _value;
}

// ---------------------------------------------------------------------------------------------------------------------
// Autotest
// ---------------------------------------------------------------------------------------------------------------------

function onnx_log(_str)
{
    show_debug_message("GMONNX " + _str);
    array_push(global.onnx_log_lines, _str);
    if (os_browser != browser_not_a_browser) return;  // there the test script reads the console
    var _name = "gmonnx_autotest_log.txt", _f = array_length(global.onnx_log_lines) == 1 ? file_text_open_write(_name) : file_text_open_append(_name);
    if (_f < 0) return;
    file_text_write_string(_f, _str);
    file_text_writeln(_f);
    file_text_close(_f);
}

function onnx_screenshot(_tag)
{
    // in a browser the test script takes the picture when it sees the line in the console
    if (os_browser == browser_not_a_browser) screen_save("gmonnx_autotest_" + _tag + ".png");
    else global.onnx_hold = current_time + 8000;
    onnx_log("screenshot " + _tag);
}

/// False while a browser is being photographed
function onnx_autotest_runs() { return global.onnx_autotest && !global.onnx_next && global.onnx_hold <= current_time; }

/// Autotest: the self-test, then every page (each takes a screenshot and calls this again), then ends
function onnx_autotest_next()
{
    global.onnx_next = global.onnx_hold > current_time;    // a browser is being photographed: obj_onnx_app calls this again
    if (global.onnx_next) return;
    global.onnx_auto_index++;
    if (global.onnx_auto_index < array_length(global.onnx_pages))
    {
        global.onnx_page = global.onnx_auto_index;
        if (room == rm_onnx_page) room_restart();
        else room_goto(rm_onnx_page);
        return;
    }
    global.onnx_autotest = false;    // browsers go on, and Android needs a moment to close
    onnx_log("done RESULT=" + (global.onnx_failed == 0 ? "PASS" : "FAIL") + " passed=" + string(global.onnx_passed) + " failed=" + string(global.onnx_failed));
    if (os_browser == browser_not_a_browser) game_end();
}

function onnx_check(_name, _cond, _detail = "")
{
    if (_cond)
    {
        global.onnx_passed++;
        onnx_log("PASS " + _name);
    }
    else
    {
        global.onnx_failed++;
        onnx_log("FAIL " + _name + (_detail != "" ? ": " + string(_detail) : ""));
    }
    return _cond;
}

function onnx_check_eq(_name, _got, _want)
{
    return onnx_check(_name, _got == _want, "got " + string(_got) + ", want " + string(_want));
}

function onnx_check_near(_name, _got, _want, _tol)
{
    return onnx_check(_name, is_numeric(_got) && abs(_got - _want) <= _tol, "got " + string(_got) + ", want " + string(_want) + " +- " + string(_tol));
}
