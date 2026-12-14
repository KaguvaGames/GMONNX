checks.update();
if (checks.done && !finished)
{
    finished = true;
    onnx_log("checks so far: passed=" + string(global.onnx_passed) + " failed=" + string(global.onnx_failed));
    if (global.onnx_autotest) onnx_autotest_next();
}
