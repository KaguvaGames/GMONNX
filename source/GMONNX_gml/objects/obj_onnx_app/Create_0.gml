/// The demo's persistent object: fonts, the page header, Escape goes back to the menu, the autotest.
global.onnx_log_lines = [];
global.onnx_passed = 0;
global.onnx_failed = 0;
global.onnx_page = 0;
global.onnx_auto_index = -1;
global.onnx_hold = 0;         // until when a page stands still
global.onnx_next = false;
global.onnx_pages_only = environment_get_variable("GMONNX_AUTOTEST") == "pages";    // without the self-test
global.onnx_reading = [];
global.onnx_recorder = -1;
global.onnx_recorder_to = undefined;
global.onnx_recorder_rate = 16000;
global.onnx_autotest = global.onnx_pages_only || environment_get_variable("GMONNX_AUTOTEST") == "1";
if (os_get_config() == "Autotest") global.onnx_autotest = true;    // phones have no environment variables
for (var _i = 0; _i <= parameter_count(); _i++)
{
    if (string_pos("autotest", parameter_string(_i)) > 0) global.onnx_autotest = true;
    if (string_pos("autotest=pages", parameter_string(_i)) > 0) global.onnx_pages_only = true;
}
// an unhandled GML error goes to the autotest log too (the runner's message box is not seen in a test run)
exception_unhandled_handler(function(_e)
{
    onnx_log("GML ERROR " + string(_e[$ "longMessage"]) + " " + string(_e));    // a browser names the fields otherwise
    onnx_log("stack " + string(_e.stacktrace));
    onnx_log("done RESULT=FAIL");
    return 0;
});
// Noto Sans (tools/make_fonts.py)
global.onnx_font = fnt_onnx_15;
global.onnx_font_big = fnt_onnx_20;
if (os_browser == browser_not_a_browser && display_aa >= 4) display_reset(4, true);
draw_set_circle_precision(64);
onnx_pages_init();
onnx_log("GMONNX " + onnx_get_version() + ", ONNX Runtime " + onnx_get_runtime_version() + ", os_type " + string(os_type) + ", autotest " + string(global.onnx_autotest));
