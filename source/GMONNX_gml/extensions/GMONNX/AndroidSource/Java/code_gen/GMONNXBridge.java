package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMONNXBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMONNX");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMONNX_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMONNX_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__onnx_get_version();
    public static native String __EXT_JNI__onnx_get_runtime_version();
    public static native double __EXT_JNI__onnx_get_availability();
    public static native double __EXT_JNI__onnx_has_accelerator(double accelerator);
    public static native String __EXT_JNI__onnx_get_accelerator_name(double accelerator);
    public static native double __EXT_JNI__onnx_shutdown();
    public static native String __EXT_JNI__onnx_last_error();
    public static native double __EXT_JNI__onnx_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_session_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_session_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_session_free(double session);
    public static native double __EXT_JNI__onnx_session_is_ready(double session);
    public static native double __EXT_JNI__onnx_session_get_info(double session, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_session_get_input(double session, double index, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_session_get_output(double session, double index, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__onnx_session_get_metadata(double session, String key);
    public static native double __EXT_JNI__onnx_session_get_stats(double session, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_run(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_run_cancel(double run);
    public static native double __EXT_JNI__onnx_session_cancel(double session);
    public static native double __EXT_JNI__onnx_run_is_active(double run);
    public static native double __EXT_JNI__onnx_tensor_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_free(double tensor);
    public static native double __EXT_JNI__onnx_tensor_free_all();
    public static native double __EXT_JNI__onnx_tensor_is_valid(double tensor);
    public static native double __EXT_JNI__onnx_tensor_get_info(double tensor, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_write(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_get(double tensor, double index);
    public static native double __EXT_JNI__onnx_tensor_set(double tensor, double index, double value);
    public static native double __EXT_JNI__onnx_tensor_fill(double tensor, double value);
    public static native double __EXT_JNI__onnx_tensor_reshape(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_slice(double tensor, double axis, double start, double length);
    public static native double __EXT_JNI__onnx_tensor_transpose(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_convert(double tensor, double tensor_type);
    public static native double __EXT_JNI__onnx_tensor_softmax(double tensor, double axis);
    public static native double __EXT_JNI__onnx_tensor_sigmoid(double tensor);
    public static native double __EXT_JNI__onnx_tensor_scale(double tensor, double multiply, double add);
    public static native double __EXT_JNI__onnx_tensor_argmax(double tensor, double axis);
    public static native double __EXT_JNI__onnx_tensor_get_range(double tensor, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_top_k(double tensor, double count, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_nms(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_from_image(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_to_image(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_image_get_fit(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_from_audio(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_from_wav(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_to_audio(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__onnx_tensor_mel(ByteBuffer __arg_buffer, double __arg_buffer_length);
}