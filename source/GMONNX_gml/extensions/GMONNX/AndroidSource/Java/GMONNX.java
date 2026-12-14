package ${YYAndroidPackageName};

import com.gamemaker.onnx.GMONNXEngine;

// The onnx_* functions are C++ (GMONNXInternal calls them). This class only gives the C++ side the app's included
// files and its folder.
public final class GMONNX extends GMONNXInternal {
    public GMONNX() {
        GMONNXEngine.attach(RunnerActivity.CurrentActivity);
    }
}
