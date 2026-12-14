// GMONNX demo: the pages of the menu. A page is a struct with update(), draw() and destroy().

#macro ONNX_WORLD_W 1240
#macro ONNX_WORLD_H 560

function onnx_pages_init()
{
    global.onnx_pages = [
        { title: "Creatures", info: "A tiny network is the brain of 60 creatures: they swim to the food and around the rocks", make: function() { var _p = new OnnxPageCreatures(); _p.settle(); return _p; } },
        { title: "Cut-out and depth", info: "What in a picture is a thing, and how far away everything is: new backgrounds, fog", make: function() { return new OnnxPagePictures(false); } },
        { title: "Photos", info: "The same with two well-known models, for real pictures", make: function() { return new OnnxPagePictures(true); } },
        { title: "Painted game", info: "A network repaints a running game: oil paint or neon", make: function() { return new OnnxPageStyle(); } },
        { title: "What was that sound?", info: "Clap, whistle, bell, siren, laser, explosion, coin or knock", make: function() { return new OnnxPageSounds(); } },
        { title: "Open sesame", info: "A door that waits for the magic words", make: function() { return new OnnxPageWake(); } },
    ];
}

// ---------------------------------------------------------------------------------------------------------------------
// Creatures. The same world as tools/py/train_creature.py: change both together
// ---------------------------------------------------------------------------------------------------------------------

function OnnxPageCreatures() constructor
{
    brain = onnx_session_load("onnx/creature.onnx", onnx_session_options({ threads: 1 }), function(_i) { if (!_i.ready) onnx_log("creature.onnx: " + _i.error_message); });
    count = 60;
    feelers = [-75, -45, -20, 0, 20, 45, 75];
    rocks = [[170, 130, 48], [400, 300, 56], [650, 110, 42], [880, 260, 55], [1080, 120, 40], [190, 430, 50], [620, 430, 52], [1010, 450, 48], [430, 70, 30]];
    food = [];
    creatures = [];
    meals = 0;
    bumps = 0;
    clock = 0;
    left = 0;
    busy = false;
    followed = 0;
    bubbles = [];
    senses = onnx_tensor_create(OnnxType.Float32, [count, 12]);
    actions = onnx_tensor_create(OnnxType.Float32, [count, 2]);
    data = buffer_create(count * 12 * 4, buffer_fixed, 4);
    answer = buffer_create(count * 2 * 4, buffer_fixed, 4);
    buffer_fill(answer, 0, buffer_f32, 0, count * 8);
    runs_per_second = 0;

    static free_spot = function(_room)
    {
        var _x = 0, _y = 0;
        repeat (50)
        {
            _x = 30 + random(ONNX_WORLD_W - 60);
            _y = 30 + random(ONNX_WORLD_H - 60);
            var _good = true;
            for (var _r = 0; _good && _r < array_length(rocks); _r++) _good = point_distance(_x, _y, rocks[_r][0], rocks[_r][1]) > rocks[_r][2] + _room;
            if (_good) break;
        }
        return [_x, _y];
    };

    static settle = function()
    {
        repeat (16) array_push(food, free_spot(26));
        var _colours = [make_colour_rgb(255, 150, 70), make_colour_rgb(255, 205, 80), make_colour_rgb(240, 100, 110), make_colour_rgb(120, 220, 200), make_colour_rgb(190, 150, 250)];
        for (var _i = 0; _i < count; _i++)
        {
            var _p = free_spot(26);
            array_push(creatures, { x: _p[0], y: _p[1], angle: random(360), swim: random(100), turn: 0, colour: _colours[_i mod 5], old_x: _p[0], old_y: _p[1], phase: random(10), feel: array_create(7, 1), target: 0, seen_x: 0, seen_y: 0 });
        }
        repeat (30) array_push(bubbles, [random(ONNX_WORLD_W), random(ONNX_WORLD_H), 2 + random(4)]);
    };

    static think = function()
    {
        // what they feel and see goes in as one table, and the network answers for all of them at once
        buffer_seek(data, buffer_seek_start, 0);
        var _rocks = array_length(rocks);
        for (var _i = 0; _i < count; _i++)
        {
            var _c = creatures[_i], _px = _c.x, _py = _c.y;
            for (var _f = 0; _f < 7; _f++)
            {
                var _a = _c.angle + feelers[_f], _dx = dcos(_a), _dy = dsin(_a), _far = 140;
                for (var _r = 0; _r < _rocks; _r++)
                {
                    var _k = rocks[_r], _tx = _k[0] - _px, _ty = _k[1] - _py, _along = _dx * _tx + _dy * _ty;
                    if (_along <= 0) continue;
                    var _in = sqr(_k[2] + 9) - (_tx * _tx + _ty * _ty - _along * _along);
                    if (_in > 0) _far = min(_far, max(0, _along - sqrt(_in)));
                }
                if (abs(_dx) > 0.0001) _far = min(_far, max(0, (_dx > 0 ? ONNX_WORLD_W - 9 - _px : 9 - _px) / _dx));
                if (abs(_dy) > 0.0001) _far = min(_far, max(0, (_dy > 0 ? ONNX_WORLD_H - 9 - _py : 9 - _py) / _dy));
                _c.feel[_f] = _far / 140;
                buffer_write(data, buffer_f32, _far / 140);
            }
            var _best = 0, _near = 1000000;
            for (var _k = 0; _k < array_length(food); _k++)
            {
                var _d = point_distance(_px, _py, food[_k][0], food[_k][1]);
                if (_d < _near) { _near = _d; _best = _k; }
            }
            _c.seen_x = food[_best][0];
            _c.seen_y = food[_best][1];
            var _cos = dcos(_c.angle), _sin = dsin(_c.angle), _tx = (food[_best][0] - _px) / max(1, _near), _ty = (food[_best][1] - _py) / max(1, _near);
            buffer_write(data, buffer_f32, _tx * _cos + _ty * _sin);
            buffer_write(data, buffer_f32, -_tx * _sin + _ty * _cos);
            buffer_write(data, buffer_f32, exp(-_near / 200));
            buffer_write(data, buffer_f32, _c.swim / 160);
            buffer_write(data, buffer_f32, _c.turn / 4);
        }
        onnx_tensor_write(senses, 0, count * 12, data, 0, OnnxType.Float32);
        busy = true;
        onnx_run(brain, [senses], onnx_run_options({ output_tensors: [actions] }), method(self, function(_r)
        {
            busy = false;
            if (_r.success && onnx_tensor_is_valid(actions)) onnx_tensor_read(actions, 0, count * 2, answer, 0, OnnxType.Float32);
        }));
    };

    /// A thirtieth of a second
    static step = function()
    {
        for (var _i = 0; _i < count; _i++)
        {
            var _c = creatures[_i], _turn = buffer_peek(answer, _i * 8, buffer_f32), _go = buffer_peek(answer, _i * 8 + 4, buffer_f32);
            _c.old_x = _c.x;
            _c.old_y = _c.y;
            _c.turn += (_turn * 4 - _c.turn) * 0.35;
            _c.swim += ((_go * 0.5 + 0.5) * 160 - _c.swim) * 0.12;
            _c.angle += radtodeg(_c.turn) / 30;
            _c.phase += 0.15 + _c.swim * 0.004;
            _c.x += dcos(_c.angle) * _c.swim / 30;
            _c.y += dsin(_c.angle) * _c.swim / 30;
            var _hit = false;
            for (var _r = 0; _r < array_length(rocks); _r++)
            {
                var _k = rocks[_r], _d = max(0.01, point_distance(_c.x, _c.y, _k[0], _k[1])), _deep = _k[2] + 9 - _d;
                if (_deep <= 0) continue;
                _c.x += (_c.x - _k[0]) / _d * _deep;
                _c.y += (_c.y - _k[1]) / _d * _deep;
                _hit = true;
            }
            var _x = clamp(_c.x, 9, ONNX_WORLD_W - 9), _y = clamp(_c.y, 9, ONNX_WORLD_H - 9);
            if (_hit || _x != _c.x || _y != _c.y)
            {
                _c.swim *= 0.6;
                bumps++;
            }
            _c.x = _x;
            _c.y = _y;
            for (var _k = array_length(food) - 1; _k >= 0; _k--)
            {
                if (point_distance(_x, _y, food[_k][0], food[_k][1]) >= 20) continue;
                meals++;
                if (array_length(food) > 16) array_delete(food, _k, 1);
                else food[_k] = free_spot(26);
            }
        }
    };

    static update = function()
    {
        if (!onnx_session_is_ready(brain))
        {
            if (global.onnx_autotest && onnx_session_get_info(brain).status != OnnxStatus.NotReady)
            {
                onnx_check("creature.onnx", false, onnx_session_get_info(brain).error_message);
                onnx_autotest_next();
            }
            return;
        }
        left += min(delta_time / 1000000, 0.1);
        while (left >= 1 / 30)
        {
            left -= 1 / 30;
            clock += 1 / 30;
            step();
            if (!busy) think();
        }
        for (var _i = 0; _i < array_length(bubbles); _i++)
        {
            bubbles[_i][1] -= bubbles[_i][2] * 0.2;
            if (bubbles[_i][1] < 0) bubbles[_i] = [random(ONNX_WORLD_W), ONNX_WORLD_H, 2 + random(4)];
        }
        var _mx = device_mouse_x_to_gui(0) - 20, _my = device_mouse_y_to_gui(0) - 100;
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(_mx, _my, 10, 10, ONNX_WORLD_W - 10, ONNX_WORLD_H - 10) && array_length(food) < 60) array_push(food, [_mx, _my]);
        if (global.onnx_autotest && clock > 10)
        {
            onnx_screenshot("creatures");
            onnx_check("the creatures find food", meals >= 60, string(meals) + " meals in " + string(clock) + " s");
            onnx_log("creatures: " + string(meals) + " meals, " + string(bumps / count) + " steps in a rock each, " + string(onnx_session_get_stats(brain).average_ms) + " ms per run for " + string(count));
            onnx_autotest_next();
            clock = -1000;
        }
    };

    static draw = function()
    {
        var _ox = 20, _oy = 100;
        onnx_text(20, 14, "Creatures", c_white);
        onnx_text(20, 40, "Seven feelers, the way to the food, 12 numbers in, 2 numbers out: turn and swim. Press to drop food.", c_ltgray);
        onnx_demo_status(20, 66, brain);
        onnx_text(900, 66, string(meals) + " meals", c_white);
        draw_rectangle_colour(_ox, _oy, _ox + ONNX_WORLD_W, _oy + ONNX_WORLD_H, make_colour_rgb(24, 92, 120), make_colour_rgb(24, 92, 120), make_colour_rgb(10, 34, 64), make_colour_rgb(10, 34, 64), false);
        draw_set_alpha(0.12);
        for (var _i = 0; _i < array_length(bubbles); _i++) draw_circle(_ox + bubbles[_i][0], _oy + bubbles[_i][1], bubbles[_i][2], false);
        draw_set_alpha(1);
        for (var _i = 0; _i < array_length(rocks); _i++)
        {
            var _r = rocks[_i], _x = _ox + _r[0], _y = _oy + _r[1], _s = _r[2];
            draw_set_alpha(0.25);
            draw_circle_colour(_x + 5, _y + 8, _s + 2, c_black, c_black, false);
            draw_set_alpha(1);
            draw_circle_colour(_x, _y, _s, make_colour_rgb(112, 120, 128), make_colour_rgb(62, 70, 84), false);
            draw_circle_colour(_x - _s * 0.3, _y - _s * 0.35, _s * 0.42, make_colour_rgb(150, 158, 160), make_colour_rgb(104, 112, 121), false);
            draw_circle_colour(_x + _s * 0.35, _y + _s * 0.3, _s * 0.16, make_colour_rgb(58, 66, 80), make_colour_rgb(74, 82, 94), false);
        }
        for (var _i = 0; _i < array_length(food); _i++)
        {
            var _x = _ox + food[_i][0], _y = _oy + food[_i][1] + sin(clock * 2 + _i) * 2;
            draw_set_alpha(0.25);
            draw_circle_colour(_x, _y, 11, c_lime, c_lime, false);
            draw_set_alpha(1);
            draw_circle_colour(_x, _y, 5, make_colour_rgb(235, 255, 190), make_colour_rgb(150, 230, 90), false);
        }
        // the feelers of one of them
        var _c = creatures[followed], _t = left * 30, _fx = _ox + lerp(_c.old_x, _c.x, _t), _fy = _oy + lerp(_c.old_y, _c.y, _t);
        for (var _f = 0; _f < 7; _f++)
        {
            var _far = _c.feel[_f] * 140 + 9;
            draw_set_colour(merge_colour(c_red, c_aqua, _c.feel[_f]));
            draw_set_alpha(0.6);
            draw_line_width(_fx, _fy, _fx + dcos(_c.angle + feelers[_f]) * _far, _fy + dsin(_c.angle + feelers[_f]) * _far, 1.5);
        }
        draw_set_colour(c_lime);
        draw_line_width(_fx, _fy, _ox + _c.seen_x, _oy + _c.seen_y, 1);
        draw_set_alpha(1);
        for (var _i = 0; _i < count; _i++)
        {
            _c = creatures[_i];
            draw_creature(_ox + lerp(_c.old_x, _c.x, _t), _oy + lerp(_c.old_y, _c.y, _t), _c);
        }
        draw_set_colour(c_white);
    };

    static draw_creature = function(_x, _y, _c)
    {
        var _cos = dcos(_c.angle), _sin = dsin(_c.angle), _bend = sin(_c.phase * 2) * 4 - _c.turn * 1.5, _dark = merge_colour(_c.colour, c_black, 0.3);
        // tail, body, fins and eyes: (ahead, right) turned by the angle
        var _ax = _x - _cos * 8, _ay = _y - _sin * 8, _bx = _x - _cos * 18 - _sin * _bend, _by = _y - _sin * 18 + _cos * _bend;
        draw_triangle_colour(_ax, _ay, _bx - _sin * 6, _by + _cos * 6, _bx + _sin * 6, _by - _cos * 6, _c.colour, _dark, _dark, false);
        draw_triangle_colour(_x + _cos * 3, _y + _sin * 3, _x - _cos * 5 - _sin * 12, _y - _sin * 5 + _cos * 12, _x - _cos * 5 + _sin * 12, _y - _sin * 5 - _cos * 12, _dark, _dark, _dark, false);
        draw_primitive_begin(pr_trianglefan);
        draw_vertex_colour(_x + _cos * 2, _y + _sin * 2, merge_colour(_c.colour, c_white, 0.35), 1);
        for (var _k = 0; _k <= 14; _k++)
        {
            var _u = dcos(_k / 14 * 360) * 12, _v = dsin(_k / 14 * 360) * 7;
            draw_vertex_colour(_x + _cos * _u - _sin * _v, _y + _sin * _u + _cos * _v, _c.colour, 1);
        }
        draw_primitive_end();
        for (var _k = -1; _k <= 1; _k += 2)
        {
            var _ex = _x + _cos * 7 - _sin * 3.6 * _k, _ey = _y + _sin * 7 + _cos * 3.6 * _k;
            draw_circle_colour(_ex, _ey, 2.4, c_white, c_white, false);
            draw_circle_colour(_ex + _cos, _ey + _sin, 1.2, c_black, c_black, false);
        }
    };

    static destroy = function()
    {
        onnx_session_free(brain);
        onnx_tensor_free(senses);
        onnx_tensor_free(actions);
        buffer_delete(data);
        buffer_delete(answer);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// Cut-out and depth
// ---------------------------------------------------------------------------------------------------------------------

/// _photos: false for our own small models and made-up pictures, true for U2-Net-p and Depth Anything V2 Small (tools/fetch_models.py)
function OnnxPagePictures(_photos) constructor
{
    photos = _photos;
    files = photos ? ["onnx/extra/u2netp.onnx", "onnx/extra/depth_anything_v2_small.onnx"] : ["onnx/cutout.onnx", "onnx/depth.onnx"];
    // both photo models learned with the mean and deviation of the ImageNet pictures
    cut_input = photos ? { width: 320, height: 320, mean_value: [0.485, 0.456, 0.406], deviation: [0.229, 0.224, 0.225] } : { width: 128, height: 128 };
    depth_input = photos ? { width: 252, height: 252, mean_value: [0.485, 0.456, 0.406], deviation: [0.229, 0.224, 0.225] } : cut_input;
    // in a browser the graphics card cuts out up to 16 times faster. The depth model has 8-bit numbers: the processor is faster with those
    var _card = photos && os_browser != browser_not_a_browser ? onnx_session_options({ accelerator: OnnxAccelerator.WebGPU }) : undefined;
    cutter = onnx_session_load(files[0], _card, function(_i) { if (!_i.ready) onnx_log("cut-out model: " + _i.error_message); });
    measurer = onnx_session_load(files[1], undefined, function(_i) { if (!_i.ready) onnx_log("depth model: " + _i.error_message); });
    pictures = [];     // { sprite, frame }
    if (photos) for (var _i = 0; _i < 3; _i++) array_push(pictures, { sprite: sprite_add("onnx/photos/photo" + string(_i) + ".jpg", 1, false, false, 0, 0), frame: 0 });
    else
    {
        var _strip = sprite_add("onnx/pictures.png", 6, false, false, 0, 0);
        for (var _i = 0; _i < 6; _i++) array_push(pictures, { sprite: _strip, frame: _i });
    }
    frames = array_length(pictures);
    expected = undefined;
    if (photos && global.onnx_autotest) onnx_demo_read("onnx/photos/expected.json", method(self, function(_b)
    {
        if (_b < 0) return;
        expected = json_parse(buffer_read(_b, buffer_text));
        buffer_delete(_b);
    }));
    mask = 0;          // the tensor of the cut-out
    own = -1;          // a picture from the player's disk
    frame = 0;
    asked = -1;        // what the surfaces show
    waiting = 0;
    fog = 0.6;
    clock = 0;
    cut = -1;
    depth = -1;
    mist = -1;
    nearness = 0;      // the tensor
    part = 0;          // how much of the picture was cut out
    shot = 0;

    static shown = function() { return own >= 0 ? { sprite: own, frame: 0 } : pictures[frame]; };

    static ask = function()
    {
        var _p = shown(), _source = onnx_surface_from_sprite(_p.sprite, _p.frame);
        waiting = 2;
        asked = frame;
        var _t = onnx_tensor_from_surface(_source, cut_input), _t2 = onnx_tensor_from_surface(_source, depth_input);
        if (surface_exists(cut)) surface_free(cut);
        cut = _source;
        onnx_run(cutter, [_t], undefined, method(self, function(_r)
        {
            waiting--;
            if (!_r.success) return;
            if (mask > 0) onnx_tensor_free(mask);
            mask = _r.outputs[0];
            // U2-Net-p gives seven masks: the first is the good one
            for (var _i = 1; _i < array_length(_r.outputs); _i++) onnx_tensor_free(_r.outputs[_i]);
            // from the model's size up to the picture's, with a soft edge
            if (surface_exists(cut)) onnx_tensor_to_alpha(mask, cut, undefined);
            part = onnx_tensor_get_range(mask).average;
        }));
        onnx_run(measurer, [_t2], undefined, method(self, function(_r)
        {
            waiting--;
            if (!_r.success) return;
            if (nearness > 0) onnx_tensor_free(nearness);
            nearness = _r.outputs[0];
            depth = onnx_tensor_to_surface(nearness, depth, { width: 256, height: 256, palette: OnnxPalette.Heat, stretch_range: true });
            make_mist();
        }));
        onnx_tensor_free(_t);
        onnx_tensor_free(_t2);
    };

    /// White where it is far away
    static make_mist = function()
    {
        if (nearness <= 0) return;
        if (!surface_exists(mist)) mist = surface_create(256, 256);
        surface_set_target(mist);
        draw_clear(make_colour_rgb(206, 220, 232));
        surface_reset_target();
        // solid = fog - nearness * k. Our model says 0 (far) to 1 (near); Depth Anything has another range for every picture
        var _r = photos ? onnx_tensor_get_range(nearness) : { minimum: 0, maximum: 1 }, _k = 2.2 / max(0.001, _r.maximum - _r.minimum);
        onnx_tensor_to_alpha(nearness, mist, { scale: -255, mean_value: [-fog * 1.5 - _r.minimum * _k], deviation: [_k] });
    };

    static update = function()
    {
        clock += delta_time / 1000000;
        if (!global.onnx_autotest) return;
        var _why = broken();
        if (_why == undefined) return;
        if (photos) onnx_log("SKIP Photos: " + _why);    // they are a separate download
        else onnx_check("the models of this page", false, _why);
        onnx_autotest_next();
    };

    /// Why a model can't be used, or undefined
    static broken = function()
    {
        var _all = [cutter, measurer];
        for (var _i = 0; _i < 2; _i++)
        {
            var _m = onnx_session_get_info(_all[_i]);
            if (_m.status != OnnxStatus.Ok && _m.status != OnnxStatus.NotReady) return _m.error_message;
        }
        return undefined;
    };

    static draw = function()
    {
        onnx_text(20, 14, photos ? "Photos" : "Cut-out and depth", c_white);
        onnx_text(20, 40, photos ? "U2-Net-p cuts out, Depth Anything V2 Small measures how far away everything is" : "Two small networks that learned from made-up scenes like these. The next page has models for photos.", c_ltgray);
        onnx_demo_status(20, 66, cutter);
        if (photos && broken() != undefined)
        {
            onnx_text(20, 110, "These two models are a separate download: run tools/fetch_models.py, then tools/gen_project.py", c_white);
            return;
        }
        if (photos) onnx_demo_status(644, 66, measurer);
        for (var _i = 0; _i < frames; _i++) if (sprite_get_width(pictures[_i].sprite) < 100) return;  // a browser is still fetching it
        if (waiting == 0 && asked != frame) ask();
        if (waiting > 0) onnx_text(20, 630, "Looking at the picture. Slow devices can need half a minute for a photo...", c_ltgray);
        if (!surface_exists(depth) || !surface_exists(cut) || !surface_exists(mist))
        {
            if (waiting == 0 && onnx_session_is_ready(cutter) && onnx_session_is_ready(measurer)) asked = -1;  // surfaces can be lost
            return;
        }
        // in its own shape inside 296 x 310
        var _p = shown(), _sprite = _p.sprite, _f = _p.frame, _y = 130, _k = min(296 / sprite_get_width(_sprite), 310 / sprite_get_height(_sprite));
        var _w = sprite_get_width(_sprite) * _k, _h = sprite_get_height(_sprite) * _k;
        var _x = [20, 332, 644, 956], _names = ["The picture", "Cut out, somewhere else", "Nearness", "Fog that knows how far"];
        for (var _i = 0; _i < 4; _i++) onnx_text(_x[_i], _y - 28, _names[_i], c_ltgray);
        draw_sprite_stretched(_sprite, _f, _x[0], _y, _w, _h);
        draw_place(_x[1], _y, _w, _h);
        draw_surface_stretched(cut, _x[1], _y, _w, _h);
        draw_surface_stretched(depth, _x[2], _y, _w, _h);
        draw_sprite_stretched(_sprite, _f, _x[3], _y, _w, _h);
        draw_surface_stretched(mist, _x[3], _y, _w, _h);
        // all pictures to choose from
        for (var _i = 0; _i < frames; _i++)
        {
            var _px = 20 + _i * 110;
            var _q = pictures[_i], _qs = 100 / max(sprite_get_width(_q.sprite), sprite_get_height(_q.sprite)), _qw = sprite_get_width(_q.sprite) * _qs, _qh = sprite_get_height(_q.sprite) * _qs;
            draw_sprite_stretched(_q.sprite, _q.frame, _px + (100 - _qw) / 2, 500 + (100 - _qh) / 2, _qw, _qh);
            if (_i == frame && own < 0)
            {
                draw_set_colour(c_aqua);
                for (var _k = 0; _k < 3; _k++) draw_rectangle(_px - _k, 500 - _k, _px + 100 + _k, 600 + _k, true);
                draw_set_colour(c_white);
            }
            if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _px, 500, _px + 100, 600) && waiting == 0)
            {
                drop_own();
                frame = _i;
                asked = -1;
            }
        }
        var _fog = onnx_slider(956, 450, 296, "Fog", fog, 0, 2);
        if (_fog != fog)
        {
            fog = _fog;
            make_mist();
        }
        if ((os_type == os_windows || os_type == os_macosx || os_type == os_linux) && os_browser == browser_not_a_browser && onnx_button(700, 525, 220, 50, "Open a picture") && waiting == 0)
        {
            var _file = get_open_filename("Pictures|*.png;*.jpg;*.jpeg", "");
            if (_file != "")
            {
                drop_own();
                own = sprite_add(_file, 1, false, false, 0, 0);
                asked = -1;
            }
        }
        if (onnx_autotest_runs() && waiting == 0 && asked == frame && (!photos || expected != undefined)) test();
    };

    static test = function()
    {
        shot++;
        var _name = photos ? "photo" : "picture";
        if (shot == 4)
        {
            onnx_screenshot((photos ? "photos" : "pictures") + string(frame));
            var _r = onnx_tensor_get_range(nearness);
            onnx_check(_name + " " + string(frame) + " has something to cut out", part > 0.03 && part < 0.8, part);
            onnx_check(_name + " " + string(frame) + " has near and far", photos ? _r.maximum - _r.minimum > 1 : _r.maximum > 0.4 && _r.minimum < 0.15, _r);
            if (photos)
            {
                var _want = expected.photos[frame];
                compare("photo " + string(frame) + " cut out as in Python", mask, _want.cut, { minimum: 0, maximum: 1 });
                compare("photo " + string(frame) + " measured as in Python", nearness, _want.near, _r);
            }
        }
        if (shot == 8)
        {
            shot = 0;
            frame++;
            if (frame < 3) return;
            if (photos) onnx_log("photos: " + onnx_session_get_info(cutter).accelerator_name + " " + onnx_session_get_info(cutter).fallback_reason + " cut-out " + string(onnx_session_get_stats(cutter).average_ms) + " ms (best " + string(onnx_session_get_stats(cutter).best_ms) + "), depth " + string(onnx_session_get_stats(measurer).average_ms) + " ms (best " + string(onnx_session_get_stats(measurer).best_ms) + ") per picture");
            frame = 2;
            onnx_autotest_next();
        }
    };

    /// Pixels on a grid against those that Python's ONNX Runtime found: resizing differs a little at edges, so their average counts
    static compare = function(_name, _tensor, _want, _range)
    {
        var _shape = onnx_tensor_get_info(_tensor).shape, _size = _shape[array_length(_shape) - 1], _n = expected.grid, _off = 0;
        for (var _i = 0; _i < _n * _n; _i++)
        {
            var _px = floor((_i % _n + 0.5) * _size / _n), _py = floor((floor(_i / _n) + 0.5) * _size / _n);
            _off += abs((onnx_tensor_get(_tensor, _py * _size + _px) - _range.minimum) / (_range.maximum - _range.minimum) - _want[_i]);
        }
        _off /= _n * _n;
        onnx_log(_name + ": " + string_format(_off * 100, 1, 2) + "% off");
        onnx_check(_name, _off < 0.02, _off);
    };

    static drop_own = function()
    {
        if (own >= 0) sprite_delete(own);
        own = -1;
    };

    /// Another world behind the cut-out
    static draw_place = function(_x, _y, _w, _h)
    {
        draw_rectangle_colour(_x, _y, _x + _w, _y + _h, make_colour_rgb(40, 20, 80), make_colour_rgb(40, 20, 80), make_colour_rgb(255, 130, 110), make_colour_rgb(255, 130, 110), false);
        draw_circle_colour(_x + _w * 0.7, _y + _h * 0.42, min(_w, _h) * 0.17, make_colour_rgb(255, 240, 190), make_colour_rgb(255, 200, 130), false);
        for (var _l = 0; _l < 3; _l++)
        {
            draw_set_colour(merge_colour(make_colour_rgb(150, 70, 110), make_colour_rgb(40, 22, 60), _l / 2));
            draw_primitive_begin(pr_trianglestrip);
            for (var _k = 0; _k <= 32; _k++)
            {
                var _u = _k / 32, _v = 0.58 + _l * 0.12 + 0.06 * sin(_u * (5 + _l * 3) + clock * (0.2 + _l * 0.25) + _l * 2) + 0.025 * sin(_u * 19 + clock * (0.4 + _l * 0.5));
                draw_vertex(_x + _u * _w, _y + _v * _h);
                draw_vertex(_x + _u * _w, _y + _h);
            }
            draw_primitive_end();
        }
        draw_set_colour(c_white);
    };

    static destroy = function()
    {
        onnx_session_free(cutter);
        onnx_session_free(measurer);
        if (nearness > 0) onnx_tensor_free(nearness);
        if (mask > 0) onnx_tensor_free(mask);
        if (surface_exists(cut)) surface_free(cut);
        if (surface_exists(depth)) surface_free(depth);
        if (surface_exists(mist)) surface_free(mist);
        drop_own();
        for (var _i = 0; _i < (photos ? frames : 1); _i++) sprite_delete(pictures[_i].sprite);
        waiting = 99;
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// Painted game
// ---------------------------------------------------------------------------------------------------------------------

function OnnxPageStyle() constructor
{
    painter = onnx_session_load("onnx/style.onnx", undefined, function(_i) { if (!_i.ready) onnx_log("style.onnx: " + _i.error_message); });
    w = 320;
    h = 180;
    game = -1;         // the picture of the game
    painted = -1;
    busy = false;
    gone = false;
    style = 0;
    clock = 0;
    count = 0;
    since = 0;
    per_second = 0;
    shot = 0;

    static update = function()
    {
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
            var _st = onnx_session_get_info(painter);
            if (!_st.ready && _st.status != OnnxStatus.NotReady)
            {
                onnx_check("style.onnx", false, _st.error_message);
                onnx_autotest_next();
                clock = -1000;
            }
            if (shot == 1 && clock > 3) style = 1;
        }
    };

    static ask = function()
    {
        var _image = onnx_tensor_from_surface(game), _style = onnx_tensor_from_array([style]);
        busy = true;
        onnx_run(painter, [_image, _style], undefined, method(self, function(_r)
        {
            busy = false;
            if (_r.success && !gone)
            {
                painted = onnx_tensor_to_surface(_r.outputs[0], painted);
                count++;
                if (global.onnx_autotest && count == 1) onnx_check("a painted picture", onnx_tensor_get_range(_r.outputs[0]).maximum > 0.5);
            }
            onnx_result_free(_r);
        }));
        onnx_tensor_free(_image);
        onnx_tensor_free(_style);
    };

    static draw = function()
    {
        if (!surface_exists(game)) game = surface_create(w, h);
        surface_set_target(game);
        draw_game();
        surface_reset_target();
        if (!busy && onnx_session_is_ready(painter) && clock > 0) ask();
        onnx_text(20, 14, "Painted game", c_white);
        onnx_text(20, 40, "The small picture is the game, 320 x 180. The network paints it again and again while the game runs on.", c_ltgray);
        onnx_demo_status(20, 66, painter);
        gpu_set_tex_filter(true);
        if (surface_exists(painted)) draw_surface_stretched(painted, 20, 100, 960, 540);
        draw_surface_stretched(game, 1000, 100, 260, 146);
        gpu_set_tex_filter(false);
        onnx_text(1000, 262, string_format(per_second, 1, 1) + " paintings a second", c_ltgray);
        style = onnx_slider(1000, 320, 250, "Oil paint ... neon", style, 0, 1);
        if (onnx_autotest_runs() && surface_exists(painted) && ((shot == 0 && clock > 2) || (shot == 1 && clock > 6)))
        {
            onnx_screenshot("style" + string(shot));
            shot++;
            if (shot == 2)
            {
                onnx_log("style: " + string(onnx_session_get_stats(painter).average_ms) + " ms per picture of 320 x 180");
                onnx_autotest_next();
                clock = -1000;
            }
        }
    };

    /// A small game of its own: a ball that rolls over hills
    static draw_game = function()
    {
        draw_rectangle_colour(0, 0, w, h, make_colour_rgb(90, 170, 235), make_colour_rgb(90, 170, 235), make_colour_rgb(215, 238, 250), make_colour_rgb(215, 238, 250), false);
        draw_circle_colour(250, 38, 17, make_colour_rgb(255, 250, 210), make_colour_rgb(255, 225, 120), false);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 4; _i++)
        {
            var _cx = ((_i * 103 - clock * 7) mod 412 + 412) mod 412 - 40, _cy = 30 + (_i * 37) mod 40;
            draw_ellipse(_cx - 24, _cy - 6, _cx + 24, _cy + 8, false);
            draw_ellipse(_cx - 12, _cy - 13, _cx + 12, _cy + 5, false);
        }
        var _go = [10, 24, 60], _cols = [make_colour_rgb(128, 168, 190), make_colour_rgb(84, 150, 110), make_colour_rgb(70, 170, 70)];
        for (var _l = 0; _l < 3; _l++)
        {
            draw_set_colour(_cols[_l]);
            draw_primitive_begin(pr_trianglestrip);
            for (var _k = 0; _k <= 64; _k++)
            {
                draw_vertex(_k * 5, hill(_l, _k * 5 + clock * _go[_l]));
                draw_vertex(_k * 5, h);
            }
            draw_primitive_end();
            if (_l == 1)
            {
                for (var _t = 0; _t < 7; _t++)  // trees
                {
                    var _wx = floor(clock * 24 / 60) * 60 + _t * 60 + 20, _tx = _wx - clock * 24, _ty = hill(1, _wx);
                    draw_set_colour(make_colour_rgb(96, 66, 46));
                    draw_rectangle(_tx - 2, _ty - 12, _tx + 2, _ty + 2, false);
                    draw_circle_colour(_tx, _ty - 20, 11, make_colour_rgb(110, 190, 90), make_colour_rgb(44, 120, 70), false);
                }
            }
        }
        for (var _t = 0; _t < 5; _t++)  // coins
        {
            var _wx = floor(clock * 60 / 80) * 80 + _t * 80 + 70, _tx = _wx - clock * 60;
            if (_tx > 108) draw_circle_colour(_tx, hill(2, _wx) - 16, 6, make_colour_rgb(255, 240, 140), make_colour_rgb(240, 170, 30), false);
        }
        var _bx = 100, _by = hill(2, 100 + clock * 60) - 14, _a = clock * 60 / 14;
        draw_circle_colour(_bx, _by, 14, make_colour_rgb(250, 90, 80), make_colour_rgb(190, 40, 50), false);
        draw_set_colour(c_white);
        draw_line_width(_bx - cos(_a) * 12, _by - sin(_a) * 12, _bx + cos(_a) * 12, _by + sin(_a) * 12, 4);
        draw_set_colour(c_white);
    };

    static hill = function(_layer, _x)
    {
        if (_layer == 0) return 92 + 14 * sin(_x * 0.018) + 6 * sin(_x * 0.047);
        if (_layer == 1) return 116 + 11 * sin(_x * 0.022 + 1) + 4 * sin(_x * 0.06);
        return 146 + 12 * sin(_x * 0.021 + 2) + 4 * sin(_x * 0.05);
    };

    static destroy = function()
    {
        gone = true;
        onnx_session_free(painter);
        if (surface_exists(game)) surface_free(game);
        if (surface_exists(painted)) surface_free(painted);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// What was that sound?
// ---------------------------------------------------------------------------------------------------------------------

function OnnxPageSounds() constructor
{
    ears = onnx_session_load("onnx/sounds.onnx", onnx_session_options({ threads: 1 }), method(self, function(_i)
    {
        if (_i.ready) names = string_split(onnx_session_get_metadata(_i.session, "labels"), ",");
        else onnx_log("sounds.onnx: " + _i.error_message);
    }));
    names = [];
    files = ["clap", "whistle", "bell", "siren", "laser", "explosion", "coin", "knock"];
    sounds = [];
    for (var _i = 0; _i < array_length(files); _i++) array_push(sounds, new OnnxDemoSound(files[_i]));
    listener = new OnnxListener(1, 16000);
    chances = array_create(9, 0);
    shown = array_create(9, 0);
    heard = "";
    heard_for = 0;
    history = [];
    busy = false;
    gone = false;
    microphone = false;
    picture = -1;
    test_index = -1;
    best = array_create(8, 0);
    shot = 0;
    since = 0;

    static update = function()
    {
        for (var _i = 0; _i < 8; _i++) sounds[_i].feed(listener);
        for (var _i = 0; _i < 9; _i++) shown[_i] += (chances[_i] - shown[_i]) * (1 - power(0.0001, delta_time / 1000000));
        heard_for = max(0, heard_for - delta_time / 1000000);
        if (!busy && onnx_session_is_ready(ears) && listener.ready(0.1)) ask();
        if (global.onnx_autotest) test();
    };

    static ask = function()
    {
        var _second = listener.get_tensor(), _mel = onnx_tensor_mel(_second, onnx_mel_options({ hop_size: 256 }));
        picture = onnx_tensor_to_surface(_mel, picture, { palette: OnnxPalette.Heat, mean_value: [0.75], deviation: [0.055] });
        busy = true;
        onnx_run(ears, [_mel], undefined, method(self, function(_r)
        {
            busy = false;
            if (_r.success && !gone)
            {
                chances = onnx_tensor_to_array(_r.outputs[0]);
                var _top = onnx_tensor_top_k(_r.outputs[0], 1);
                if (_top.indices[0] < 8 && _top.values[0] > 0.8)
                {
                    if (heard != names[_top.indices[0]] || heard_for <= 0)
                    {
                        array_insert(history, 0, names[_top.indices[0]]);
                        if (array_length(history) > 10) array_pop(history);
                    }
                    heard = names[_top.indices[0]];
                    heard_for = 1;
                }
                for (var _i = 0; _i < 8; _i++) if (sounds[_i].playing) best[_i] = max(best[_i], chances[_i]);
            }
            onnx_result_free(_r);
        }));
        onnx_tensor_free(_second);
        onnx_tensor_free(_mel);
    };

    static test = function()
    {
        var _st = onnx_session_get_info(ears);
        if (_st.status == OnnxStatus.NotReady || sounds[7].sound < 0)
        {
            since = current_time;
            return;
        }
        if (test_index >= 0 && sounds[test_index].playing)
        {
            if (test_index == 2 && sounds[2].time > 0.9 && shot == 0)
            {
                onnx_screenshot("sounds");
                shot = 1;
            }
            return;
        }
        if (test_index >= 0) onnx_check("hears a " + files[test_index], best[test_index] > 0.8, best[test_index]);
        test_index++;
        listener.clear();
        if (test_index < 8) sounds[test_index].start();
        else
        {
            onnx_log("sounds: " + string(onnx_session_get_stats(ears).average_ms) + " ms per run");
            test_index = -1000;
            onnx_autotest_next();
        }
    };

    static draw = function()
    {
        onnx_text(20, 14, "What was that sound?", c_white);
        onnx_text(20, 40, "The last second becomes a picture of its pitches, and a small network says what it was, ten times a second.", c_ltgray);
        onnx_demo_status(20, 66, ears);
        for (var _i = 0; _i < 8; _i++) if (onnx_button(20, 120 + _i * 58, 190, 46, files[_i], sounds[_i].playing)) sounds[_i].start();
        for (var _i = 0; _i < array_length(names); _i++)
        {
            var _y = 124 + _i * 58;
            if (_i == 8) onnx_text(240, _y + 8, "nothing", c_gray);
            onnx_demo_bar(_i == 8 ? 330 : 240, _y + 8, _i == 8 ? 290 : 380, 22, shown[_i], _i == 8 ? c_gray : merge_colour(make_colour_rgb(70, 110, 190), make_colour_rgb(110, 230, 140), shown[_i]));
        }
        onnx_text(680, 120, "The last second", c_ltgray);
        if (surface_exists(picture)) draw_surface_ext(picture, 680, 150 + 240, 560 / surface_get_width(picture), -240 / surface_get_height(picture), 0, c_white, 1);
        draw_set_font(global.onnx_font_big);
        draw_set_alpha(max(0.25, min(1, heard_for * 2)));
        onnx_text(680, 420, heard == "" ? "..." : heard + "!", c_white);
        draw_set_alpha(1);
        draw_set_font(global.onnx_font);
        for (var _i = 0; _i < array_length(history); _i++) onnx_text(680 + (_i mod 5) * 112, 480 + (_i div 5) * 28, history[_i], c_gray);
        if (onnx_demo_microphone_button(680, 560, listener, microphone)) microphone = !microphone;
    };

    static destroy = function()
    {
        gone = true;
        onnx_demo_microphone_stop();
        onnx_session_free(ears);
        listener.destroy();
        for (var _i = 0; _i < 8; _i++) sounds[_i].destroy();
        if (surface_exists(picture)) surface_free(picture);
    };
}

/// true: it was switched on or off
function onnx_demo_microphone_button(_x, _y, _listener, _on)
{
    if (os_type == os_ios || os_browser != browser_not_a_browser) return false;  // needs more than GameMaker's own recorder: see docs
    if (!onnx_button(_x, _y, 280, 50, _on ? "Stop listening" : "Listen to the microphone", _on) || global.onnx_autotest) return false;
    if (_on)
    {
        onnx_demo_microphone_stop();
        return true;
    }
    return onnx_demo_microphone_start(_listener);
}

// ---------------------------------------------------------------------------------------------------------------------
// Open sesame
// ---------------------------------------------------------------------------------------------------------------------

function OnnxPageWake() constructor
{
    ears = onnx_session_load("onnx/wake.onnx", onnx_session_options({ threads: 1 }), function(_i) { if (!_i.ready) onnx_log("wake.onnx: " + _i.error_message); });
    voices = [new OnnxDemoSound("voice1"), new OnnxDemoSound("voice2")];
    listener = new OnnxListener(1.5, 16000);
    chance = 0;
    trace = [];
    sure = 0;         // how many times in a row
    open = 0;         // the door, 0 to 1
    open_for = 0;
    clock = 0;
    busy = false;
    gone = false;
    microphone = false;
    opened = 0;       // how often
    opened_at = 0;
    test_index = -1;
    shot = false;

    static update = function()
    {
        var _dt = delta_time / 1000000;
        clock += _dt;
        for (var _i = 0; _i < 2; _i++) voices[_i].feed(listener);
        open_for = max(0, open_for - _dt);
        open = clamp(open + (open_for > 0 ? _dt : -_dt) * 1.2, 0, 1);
        if (!busy && onnx_session_is_ready(ears) && listener.ready(0.08)) ask();
        if (global.onnx_autotest) test();
    };

    static ask = function()
    {
        var _sound = listener.get_tensor(), _mel = onnx_tensor_mel(_sound, onnx_mel_options({ hop_size: 256 }));
        busy = true;
        onnx_run(ears, [_mel], undefined, method(self, function(_r)
        {
            busy = false;
            if (_r.success && !gone)
            {
                chance = onnx_tensor_get(_r.outputs[0], 0);
                array_push(trace, chance);
                if (array_length(trace) > 120) array_delete(trace, 0, 1);
                // one high number can be chance, three in a row are not
                sure = chance > 0.8 ? sure + 1 : 0;
                if (sure == 3)
                {
                    if (open_for <= 0)
                    {
                        opened++;
                        for (var _i = 0; _i < 2; _i++) if (voices[_i].playing) opened_at = voices[_i].time;
                    }
                    open_for = 4;
                }
            }
            onnx_result_free(_r);
        }));
        onnx_tensor_free(_sound);
        onnx_tensor_free(_mel);
    };

    static test = function()
    {
        if (onnx_session_get_info(ears).status == OnnxStatus.NotReady || voices[1].sound < 0) return;
        if (test_index >= 0 && voices[test_index].playing)
        {
            if (!shot && open > 0.8)
            {
                shot = true;
                onnx_screenshot("sesame");
            }
            return;
        }
        if (test_index >= 0)
        {
            onnx_check("voice " + string(test_index + 1) + " opens the door once", opened == 1, string(opened) + " times, last at " + string(opened_at) + " s of " + string(voices[test_index].samples / 16000));
            onnx_log("open sesame: the door opened " + string(opened_at) + " s after the start");
        }
        test_index++;
        opened = 0;
        open_for = 0;
        listener.clear();
        if (test_index < 2) voices[test_index].start();
        else
        {
            onnx_log("wake word: " + string(onnx_session_get_stats(ears).average_ms) + " ms per run");
            test_index = -1000;
            onnx_autotest_next();
        }
    };

    static draw = function()
    {
        onnx_text(20, 14, "Open sesame", c_white);
        onnx_text(20, 40, "The network hears the last 1.5 seconds, 12 times a second, and says how surely somebody said the magic words.", c_ltgray);
        onnx_demo_status(20, 66, ears);
        draw_cave(20, 100, 760, 560);
        for (var _i = 0; _i < 2; _i++) if (onnx_button(820, 120 + _i * 64, 280, 50, _i == 0 ? "A traveller" : "Another traveller", voices[_i].playing)) voices[_i].start();
        onnx_demo_microphone_button_row();
        onnx_text(820, 350, "How sure it is", c_ltgray);
        draw_set_colour(make_colour_rgb(34, 38, 46));
        draw_rectangle(820, 380, 1240, 520, false);
        draw_set_colour(make_colour_rgb(90, 96, 110));
        draw_line(820, 520 - 140 * 0.8, 1240, 520 - 140 * 0.8);
        for (var _i = 0; _i < array_length(trace); _i++)
        {
            var _x = 1240 - (array_length(trace) - _i) * 3.5, _v = trace[_i];
            draw_set_colour(_v > 0.8 ? make_colour_rgb(110, 230, 140) : make_colour_rgb(80, 130, 220));
            draw_rectangle(_x, 520 - 1 - 138 * _v, _x + 2.5, 520, false);
        }
        draw_set_colour(c_white);
        onnx_text(820, 540, "Voices made with Piper. Credits in docs/", c_gray);
    };

    static onnx_demo_microphone_button_row = function()
    {
        if (onnx_demo_microphone_button(820, 254, listener, microphone)) microphone = !microphone;
    };

    static draw_cave = function(_x, _y, _w, _h)
    {
        draw_rectangle_colour(_x, _y, _x + _w, _y + _h, make_colour_rgb(20, 22, 48), make_colour_rgb(20, 22, 48), make_colour_rgb(70, 56, 84), make_colour_rgb(70, 56, 84), false);
        for (var _i = 0; _i < 40; _i++)  // stars
        {
            draw_set_alpha(0.4 + 0.4 * sin(clock * 2 + _i * 7));
            draw_circle_colour(_x + (_i * 197) mod _w, _y + (_i * 83) mod 200, 1 + (_i mod 3) * 0.5, c_white, c_white, false);
        }
        draw_set_alpha(1);
        var _cx = _x + _w / 2, _top = _y + 190, _bottom = _y + _h - 40;
        // the mountain
        draw_triangle_colour(_x, _y + _h, _cx - 20, _y + 50, _x + _w, _y + _h, make_colour_rgb(74, 60, 66), make_colour_rgb(128, 108, 104), make_colour_rgb(54, 44, 54), false);
        draw_triangle_colour(_cx - 20, _y + 50, _x + _w, _y + _h, _cx + 60, _y + _h, make_colour_rgb(112, 92, 92), make_colour_rgb(50, 40, 50), make_colour_rgb(60, 50, 58), false);
        draw_rectangle_colour(_x, _bottom, _x + _w, _y + _h, make_colour_rgb(96, 78, 62), make_colour_rgb(96, 78, 62), make_colour_rgb(58, 46, 42), make_colour_rgb(58, 46, 42), false);
        // what is inside
        draw_set_colour(make_colour_rgb(50, 38, 44));
        draw_circle(_cx, _top + 110, 128, false);
        draw_rectangle(_cx - 128, _top + 110, _cx + 128, _bottom, false);
        draw_circle_colour(_cx, _top + 110, 112, make_colour_rgb(255, 214, 110), make_colour_rgb(150, 80, 30), false);
        draw_rectangle_colour(_cx - 112, _top + 110, _cx + 112, _bottom, make_colour_rgb(190, 110, 44), make_colour_rgb(190, 110, 44), make_colour_rgb(120, 66, 30), make_colour_rgb(120, 66, 30), false);
        for (var _i = 0; _i < 46; _i++)  // gold
        {
            var _row = floor(sqrt(_i * 2)), _gx = _cx + ((_i * 53) mod 180 - 90) * (1 - _i / 90), _gy = _bottom - 8 - _i * 1.7;
            draw_circle_colour(_gx, _gy, 9, make_colour_rgb(255, 238, 140), make_colour_rgb(222, 156, 34), false);
        }
        if (open > 0.1)
        {
            draw_set_alpha(open * (0.25 + 0.05 * sin(clock * 5)));
            draw_triangle_colour(_cx, _top + 130, _cx - 230, _y + _h, _cx + 230, _y + _h, make_colour_rgb(255, 230, 150), make_colour_rgb(255, 200, 90), make_colour_rgb(255, 200, 90), false);
            draw_set_alpha(1);
        }
        // the door: a slab that sinks into the ground
        if (open < 0.98)
        {
            var _sink = open * open * (3 - 2 * open) * (_bottom - _top), _shake = open > 0 ? sin(clock * 60) * 1.5 : 0, _a = make_colour_rgb(120, 112, 118), _b = make_colour_rgb(72, 66, 76);
            draw_primitive_begin(pr_trianglefan);
            draw_vertex_colour(_cx + _shake, min(_bottom, _top + 130 + _sink), _a, 1);
            for (var _k = 0; _k <= 24; _k++)
            {
                var _q = 180 + _k * 7.5;
                draw_vertex_colour(_cx + _shake + dcos(_q) * 112, min(_bottom, _top + 112 + dsin(_q) * 112 + _sink), _b, 1);
            }
            draw_vertex_colour(_cx + _shake + 112, _bottom, _b, 1);
            draw_vertex_colour(_cx + _shake - 112, _bottom, _b, 1);
            draw_vertex_colour(_cx + _shake - 112, min(_bottom, _top + 112 + _sink), _b, 1);
            draw_primitive_end();
            // runes light up as it gets surer
            for (var _k = 0; _k < 5; _k++)
            {
                var _rx = _cx + _shake + (_k - 2) * 38, _ry = _top + 120 + _sink;
                if (_ry > _bottom - 30) continue;
                draw_set_colour(merge_colour(make_colour_rgb(52, 48, 58), make_colour_rgb(120, 240, 255), clamp(chance * 5 - _k, 0, 1)));
                draw_line_width(_rx, _ry - 16, _rx, _ry + 16, 4);
                draw_line_width(_rx, _ry - 14 + (_k * 5) mod 14, _rx + 12 * (_k mod 2 == 0 ? 1 : -1), _ry - 4 + (_k * 7) mod 16, 4);
            }
        }
        draw_set_colour(c_white);
    };

    static destroy = function()
    {
        gone = true;
        onnx_demo_microphone_stop();
        onnx_session_free(ears);
        listener.destroy();
        for (var _i = 0; _i < 2; _i++) voices[_i].destroy();
    };
}
