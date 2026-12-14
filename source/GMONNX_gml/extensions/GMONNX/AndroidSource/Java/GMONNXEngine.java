package com.gamemaker.onnx;

import android.content.Context;
import android.content.res.AssetManager;

// Gives the C++ side the app's included files and its folder (src/native/ox_files.cpp)
public final class GMONNXEngine {
    private static native void nativeAttach(AssetManager assets, String folder);

    public static void attach(Context c) {
        if (c == null) return;
        System.loadLibrary("GMONNX");
        Context app = c.getApplicationContext();
        nativeAttach(app.getAssets(), app.getFilesDir().getAbsolutePath());
    }
}
