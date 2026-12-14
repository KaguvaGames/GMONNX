if (global.onnx_autotest && !onnx_autotest_runs()) return;
page.update();
// a page that never gets to its end must not stop the autotest
if (global.onnx_autotest && current_time - since > 180000)
{
    onnx_check(instanceof(page) + " ends in time", false);
    since = current_time;
    onnx_autotest_next();
}
