/// The widest of `_sizes` (small to large) that the graphics card draws 30 times a second: measured once, at the start. _draw(width) draws the scene on a
/// surface that wide and returns the surface; reading a point of it makes the graphics card finish
function onnx_best_width(_sizes, _draw)
{
    surface_getpixel(_draw(320), 2, 2);             // the first picture also makes the shader ready
    var _t0 = get_timer(), _s = -1;
    repeat (4) _s = _draw(480);
    surface_getpixel(_s, 2, 2);
    var _ms = (get_timer() - _t0) / 4000, _best = _sizes[0];
    for (var _i = 1; _i < array_length(_sizes); _i++) if (_ms * sqr(_sizes[_i] / 480) < 32) _best = _sizes[_i];
    return _best;
}

/// The page "Painted game": a 3D scene (worked out by the shader shd_onnx_sea), and a network that repaints it again and again while it moves.
/// Two networks: the painter knows four styles and any mix of them; the small one, for slow devices, knows two
function OnnxPageStyle() constructor
{
    static failed = function(_i) { if (!_i.ready) onnx_log("a painter could not start: " + _i.error_message); };
    painter = onnx_session_load("onnx/painter.onnx", undefined, failed);
    small = onnx_session_load("onnx/style.onnx", undefined, failed);
    use_small = global.onnx_autotest;                  // the autotest measures the small one first, as ever
    names = ["Van Gogh", "Hokusai", "Stained glass", "Neon"];
    wide = 0;          // how many pixels wide the game is drawn; 0: not measured yet
    game = -1;         // the picture of the game
    input = -1;        // the same, as small as the network gets it
    painted = -1;
    painted_style = -1;
    busy = false;
    gone = false;
    style = 0;         // 0 to 3: the four styles; between two of them, a mix
    small_style = 0;
    size = 1;          // which of `sizes`
    sizes = [[320, 180], [480, 272], [640, 360]];
    split = 0;         // left of this (0 to 1) the game is shown as it is
    clock = 0;
    count = 0;
    total = 0;
    brightest = 0;
    since = 0;
    per_second = 0;
    shot = 0;
    shot_at = 0;
    film = environment_get_variable("GMONNX_SHOW") != "" && os_browser == browser_not_a_browser ? 0 : -1;
    if (film >= 0) { size = 2; use_small = false; }

    static session = function() { return use_small ? small : painter; };

    static update = function()
    {
        if (film >= 0) { clock = film / 30; return; }
        clock += delta_time / 1000000;
        since += delta_time / 1000000;
        if (since > 1)
        {
            per_second = count / since;
            count = 0;
            since = 0;
        }
        if (global.onnx_autotest)
        {
            var _st = onnx_session_get_info(session());
            if (!_st.ready && _st.status != OnnxStatus.NotReady)
            {
                onnx_check(use_small ? "style.onnx" : "painter.onnx", false, _st.error_message);
                onnx_autotest_next();
                clock = -1000;
            }
        }
    };

    /// How much of each style, together 1
    static weights = function()
    {
        var _w = [0, 0, 0, 0], _a = clamp(floor(style), 0, 3), _f = clamp(style, 0, 3) - _a;
        _w[_a] = 1 - _f;
        if (_f > 0) _w[_a + 1] = _f;
        return _w;
    };

    static ask = function()
    {
        var _image = onnx_tensor_from_surface(input), _style = use_small ? onnx_tensor_from_array([small_style]) : onnx_tensor_from_array(weights(), [1, 4]);
        busy = true;
        var _me = self;
        onnx_run(session(), [_image, _style], undefined, method({ page: _me, asked: use_small ? 10 + small_style : style }, function(_r)
        {
            with (page)
            {
                busy = false;
                if (_r.success && !gone)
                {
                    painted = onnx_tensor_to_surface(_r.outputs[0], painted);
                    painted_style = other.asked;
                    count++;
                    total++;
brightest = onnx_tensor_get_range(_r.outputs[0]).maximum;
                    if (global.onnx_autotest && total == 1) onnx_check("a painted picture", brightest > 0.5);
                }
                else if (!_r.success && !gone) onnx_log("painting failed: " + _r.error_message);
            }
            onnx_result_free(_r);
        }));
        onnx_tensor_free(_image);
        onnx_tensor_free(_style);
    };

    /// The game itself: its picture goes to the surface `game`, a smaller copy to `input`
    static draw_game = function()
    {
        if (wide == 0) wide = film >= 0 ? 1280 : onnx_best_width([480, 640, 800, 960], method(self, function(_p) { wide = _p; draw_game(); return game; }));
        var _w = wide, _h = _w * 9 / 16, _s = use_small ? sizes[0] : sizes[size];
        if (surface_exists(game) && surface_get_width(game) != _w) surface_free(game);
        if (!surface_exists(game)) game = surface_create(_w, _h);
        if (surface_exists(input) && surface_get_width(input) != _s[0]) surface_free(input);
        if (!surface_exists(input)) input = surface_create(_s[0], _s[1]);
        var _t = clock;
        surface_set_target(game);
        shader_set(shd_onnx_sea);
        shader_set_uniform_f(shader_get_uniform(shd_onnx_sea, "u_view"), 16 / 9, 40 + _t, 0.38 * sin(_t * 0.16 + 0.4), 10.5 - 3 * sin(_t * 0.13));
        shader_set_uniform_f(shader_get_uniform(shd_onnx_sea, "u_sky"), 0.36 + 0.22 * cos(_t * 0.11), 0.95 + 0.25 * sin(_t * 0.19), -2.5 + 3.5 * sin(_t * 0.07), 1.7 + 0.8 * sin(_t * 0.12));
        gpu_set_blendenable(false);
        draw_primitive_begin_texture(pr_trianglestrip, -1);
        draw_vertex_texture(0, 0, 0, 0);
        draw_vertex_texture(_w, 0, 1, 0);
        draw_vertex_texture(0, _h, 0, 1);
        draw_vertex_texture(_w, _h, 1, 1);
        draw_primitive_end();
        shader_reset();
        surface_reset_target();
        surface_set_target(input);
        gpu_set_tex_filter(true);
        draw_surface_stretched(game, 0, 0, _s[0], _s[1]);
        gpu_set_tex_filter(false);
        gpu_set_blendenable(true);
        surface_reset_target();
    };

    /// The painting, and the game as it is left of `split`
    static show = function(_x, _y, _w, _h)
    {
        gpu_set_tex_filter(true);
        draw_surface_stretched(surface_exists(painted) ? painted : game, _x, _y, _w, _h);
        if (split > 0)
        {
            var _gw = surface_get_width(game), _gh = surface_get_height(game);
            draw_surface_part_ext(game, 0, 0, _gw * split, _gh, _x, _y, _w / _gw, _h / _gh, c_white, 1);
            draw_set_colour(c_white);
            if (split < 1) draw_line_width(_x + _w * split, _y, _x + _w * split, _y + _h, 3);
        }
        gpu_set_tex_filter(false);
    };

    static draw = function()
    {
        if (film >= 0) { draw_film(); return; }
        draw_game();
        if (!busy && onnx_session_is_ready(session()) && clock > 0) ask();
        onnx_text(20, 14, "Painted game", c_white);
        onnx_text(20, 40, "A game in 3D, and a network that paints it again and again while it runs on. Drag across the picture to see the game itself.", c_ltgray);
        onnx_demo_status(20, 66, session());
        show(20, 100, 960, 540);
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (device_mouse_check_button(0, mb_left) && point_in_rectangle(_mx, _my, 0, 100, 990, 640)) split = clamp((_mx - 20) / 960, 0, 1);
        if (use_small) small_style = onnx_slider(1000, 120, 250, "Oil paint ... neon", small_style, 0, 1);
        else
        {
            for (var _i = 0; _i < 4; _i++) if (onnx_button(1000, 104 + _i * 46, 250, 38, names[_i])) style = _i;
            style = onnx_slider(1000, 310, 250, "A mix of two", style, 0, 3);
            if (onnx_button(1000, 372, 250, 38, "Size: " + string(sizes[size][0]) + " x " + string(sizes[size][1]))) size = (size + 1) mod 3;
        }
        if (onnx_button(1000, 420, 250, 38, use_small ? "Small network" : "Large network"))
        {
            use_small = !use_small;
        }
        onnx_text(1000, 474, string_format(per_second, 1, 1) + " paintings a second", c_ltgray);

        if (!onnx_autotest_runs() || !surface_exists(painted)) return;
        // shots 0 and 1: the small network; 2 to 5: the painter's four styles
        if ((shot == 0 && clock > 2) || (shot == 1 && clock > 6) || (shot >= 2 && painted_style == shot - 2 && clock > shot_at + 0.5))
        {
            onnx_screenshot("style" + string(shot));
            if (shot >= 2) onnx_check("painted as " + names[shot - 2], brightest > 0.5);
            if (shot == 0)
            {
                var _t0 = get_timer();
                repeat (10) draw_game();
                surface_getpixel(game, 5, 5);           // makes the graphics card finish
                onnx_log("the game itself: " + string((get_timer() - _t0) / 10000) + " ms a picture of " + string(surface_get_width(game)) + " x " + string(surface_get_height(game)));
            }
            if (shot == 1) onnx_log("style: " + string(onnx_session_get_stats(small).average_ms) + " ms per picture of 320 x 180");
            shot++;
            shot_at = clock;
            if (shot == 1) small_style = 1;
            else if (shot < 6) { use_small = false; style = shot - 2; }
            else
            {
                onnx_log("painter: " + string(onnx_session_get_stats(painter).average_ms) + " ms per picture of 480 x 272");
                onnx_autotest_next();
                clock = -1000;
            }
        }
    };

    /// GMONNX_SHOW=1: 30 pictures a second into the folder show, every one of them painted
    static draw_film = function()
    {
        static ease = function(_t) { _t = clamp(_t, 0, 1); return _t * _t * (3 - 2 * _t); };
        var _t = film / 30;
        style = ease((_t - 8) / 1.2) + ease((_t - 13) / 1.2) + ease((_t - 18) / 1.2);
        split = 1 - ease((_t - 2.6) / 1.8) + ease((_t - 23.6) / 1.6);
        if (!busy && painted_style == -1 && onnx_session_is_ready(painter))
        {
            draw_game();
            ask();
        }
        if (busy || painted_style == -1) return;            // wait for the painting of this very picture
        show(0, 0, 1280, 720);
        var _near = round(style), _name = split > 0.98 ? "The game" : names[_near], _sure = split > 0.98 ? 1 : 1 - 2.4 * abs(style - _near);
        draw_set_font(global.onnx_font_big);
        var _seen = clamp(_sure, 0, 1) * (abs(split - 0.5) < 0.48 ? 0 : 1);
        draw_set_alpha(0.55 * _seen);
        draw_set_colour(c_black);
        draw_roundrect_ext(20, 632, split < 0.02 ? 610 : 170, 704, 14, 14, false);
        draw_set_alpha(_seen);
        onnx_text(34, 640, _name, c_white);
        draw_set_font(global.onnx_font);
        if (split < 0.02) onnx_text(34, 676, "painted by a network of 1.3 MB: " + string(sizes[size][0]) + " x " + string(sizes[size][1]) + ", " + string(round(onnx_session_get_stats(painter).average_ms)) + " ms a picture", c_ltgray);
        draw_set_alpha(1);
        screen_save("show/" + string_replace_all(string_format(film, 4, 0), " ", "0") + ".png");
        painted_style = -1;
        film++;
        if (film > 26 * 30) game_end();
    };

    static destroy = function()
    {
        gone = true;
        onnx_session_free(painter);
        onnx_session_free(small);
        if (surface_exists(game)) surface_free(game);
        if (surface_exists(input)) surface_free(input);
        if (surface_exists(painted)) surface_free(painted);
    };
}
