"""Makes a test project with GMPiper and GMONNX in one game, to see that they share one GMONNXRuntime:

    python tools/test_with_piper.py <GMPiper repo> <new project folder>

It is GMPiper's demo project with GMONNX added the way a game would add it. The game speaks and runs a model at the same time,
in both orders of loading, then logs COMBO lines and "done RESULT=". Nothing in the two repos changes."""
import os, re, shutil, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ONNX = os.path.join(ROOT, "source", "GMONNX_gml")
PIPER, OUT = os.path.join(sys.argv[1], "source", "GMPiper_gml"), sys.argv[2]
VOICE = "en_US-joe-medium"

TEST = '''
// ---- GMPiper and GMONNX in one game ----
global.piper_autotest = false;
file_text_close(file_text_open_write("gmonnx_combo_log.txt"));
combo_log = function(_s)
{
    show_debug_message("GMONNX COMBO " + _s);
    var _f = file_text_open_append("gmonnx_combo_log.txt");
    file_text_write_string(_f, _s);
    file_text_writeln(_f);
    file_text_close(_f);
};
samples = 0;
spoken = 0;
runs = 0;
good = 0;
during = 0;
stage = 0;
started = current_time;
x_ = onnx_tensor_from_array([1, 2, 3], [1, 3]);
run_model = function()
{
    onnx_run(runs % 2 == 0 ? model : second, [x_], undefined, function(_r)
    {
        runs++;
        if (_r.success && array_equals(onnx_tensor_to_array(_r.outputs[0]), [3, 5, 7])) good++;
        else combo_log("run failed: " + _r.error_message);
        onnx_result_free(_r);
        if (spoken < 2) during++;
        if (spoken < 2 || runs < 200) run_model();
    });
};
speak = function(_text)
{
    piper_speak(voice, _text, undefined, function(_e)
    {
        if (_e.event == PiperEventType.Audio) { samples += _e.sample_count; return; }
        spoken++;
        if (_e.event != PiperEventType.Finished) combo_log("speech failed: " + _e.error_message);
        piper_utterance_free(_e.utterance);
    });
};
combo_log("GMPiper " + piper_get_version() + ", GMONNX " + onnx_get_version() + ", runtimes " + piper_get_runtime_version() + " and " + onnx_get_runtime_version());
voice = piper_voice_load("piper/@VOICE@.onnx", undefined, function(_i) { combo_log("voice " + string(_i.ready) + " " + _i.error_message); });
// the second one asks for the graphics card: in a browser that is another copy of ONNX Runtime beside GMPiper's
model = onnx_session_load("onnx/tests/basics.onnx", undefined, function(_i) { combo_log("model " + string(_i.ready) + " " + _i.accelerator_name + " " + _i.error_message); });
second = onnx_session_load("onnx/tests/basics.onnx", onnx_session_options({ accelerator: OnnxAccelerator.Hardware }), function(_i) { combo_log("second model " + string(_i.ready) + " " + _i.accelerator_name + " " + _i.fallback_reason + _i.error_message); });
speak("The first sentence is spoken while a small network runs again and again. Here is another one, to make it last a little.");
run_model();
speak("And this is the second text.");
'''.replace("@VOICE@", VOICE)

STEP = '''if (stage == 0 && (spoken == 2 && runs >= 200 || current_time - started > 240000))
{
    stage = 1;
    var _ok = spoken == 2 && good == runs && samples > 22050 && during > 0;
    combo_log(string(samples / 22050) + " s of speech, " + string(good) + " of " + string(runs) + " runs right, " + string(during) + " of them while it spoke");
    piper_voice_free(voice);
    onnx_session_free(model);
    onnx_session_free(second);
    combo_log("done RESULT=" + (_ok ? "PASS" : "FAIL"));
    if (os_browser == browser_not_a_browser) game_end();
}
'''


def entries(text, key):
    """The lines between  "key":[  and  ],"""
    a = text.index('"%s":[' % key)
    a = text.index("\n", a) + 1
    return a, text.index("\n  ],", a) + 1


def main():
    if os.path.exists(OUT):
        sys.exit(OUT + " exists")
    shutil.copytree(PIPER, OUT, ignore=lambda d, names: [n for n in names if n == "out" or (n.startswith(("en_", "es_")) and not n.startswith(VOICE))])
    parts = ["extensions/GMONNX", "scripts/GMONNX_API", "scripts/GMONNX_Tools", "scripts/GMONNX_web", "datafiles/onnx/tests", "datafiles/onnx/web"]
    for p in parts:
        shutil.copytree(os.path.join(ONNX, p), os.path.join(OUT, p), ignore=shutil.ignore_patterns("out"))
    yyp = os.path.join(OUT, "GMPiper.yyp")
    t, mine = open(yyp, encoding="utf-8").read(), open(os.path.join(ONNX, "GMONNX.yyp"), encoding="utf-8").read()
    for key, want in (("resources", '"GMONNX'), ("IncludedFiles", '"datafiles/onnx/'), ("Folders", '"folders/GMONNX.yy"')):
        a, b = entries(mine, key)
        lines = [l for l in mine[a:b].splitlines(True) if want in l and "GMONNXRuntime" not in l and ("datafiles/onnx/tests" in l or "datafiles/onnx/web" in l or key != "IncludedFiles")]
        a, b = entries(t, key)
        old = [l for l in t[a:b].splitlines(True) if key != "IncludedFiles" or not re.search(r'"name":"(en|es)_', l) or VOICE in l]
        t = t[:a] + "".join(old + lines) + t[b:]
        print(key, len(lines), "added")
    open(yyp, "w", encoding="utf-8", newline="\n").write(t)
    app = os.path.join(OUT, "objects", "obj_piper_app")
    open(os.path.join(app, "Create_0.gml"), "a", encoding="utf-8", newline="\n").write(TEST)
    open(os.path.join(app, "Step_0.gml"), "w", encoding="utf-8", newline="\n").write(STEP)


main()
