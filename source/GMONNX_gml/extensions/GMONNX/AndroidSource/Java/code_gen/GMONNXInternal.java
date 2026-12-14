package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMONNXBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMONNXInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMONNX_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMONNX_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMONNX_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMONNX_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__onnx_get_version()
    {
        return __EXT_JNI__onnx_get_version();
    }
    public String __EXT_NATIVE__onnx_get_runtime_version()
    {
        return __EXT_JNI__onnx_get_runtime_version();
    }
    public double __EXT_NATIVE__onnx_get_availability()
    {
        return __EXT_JNI__onnx_get_availability();
    }
    public double __EXT_NATIVE__onnx_has_accelerator(double accelerator)
    {
        return __EXT_JNI__onnx_has_accelerator(accelerator);
    }
    public String __EXT_NATIVE__onnx_get_accelerator_name(double accelerator)
    {
        return __EXT_JNI__onnx_get_accelerator_name(accelerator);
    }
    public double __EXT_NATIVE__onnx_shutdown()
    {
        return __EXT_JNI__onnx_shutdown();
    }
    public String __EXT_NATIVE__onnx_last_error()
    {
        return __EXT_JNI__onnx_last_error();
    }
    public double __EXT_NATIVE__onnx_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_get_stats(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_session_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_session_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_session_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_session_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_session_free(double session)
    {
        return __EXT_JNI__onnx_session_free(session);
    }
    public double __EXT_NATIVE__onnx_session_is_ready(double session)
    {
        return __EXT_JNI__onnx_session_is_ready(session);
    }
    public double __EXT_NATIVE__onnx_session_get_info(double session, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_session_get_info(session, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_session_get_input(double session, double index, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_session_get_input(session, index, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_session_get_output(double session, double index, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_session_get_output(session, index, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__onnx_session_get_metadata(double session, String key)
    {
        return __EXT_JNI__onnx_session_get_metadata(session, key);
    }
    public double __EXT_NATIVE__onnx_session_get_stats(double session, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_session_get_stats(session, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_run(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_run(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_run_cancel(double run)
    {
        return __EXT_JNI__onnx_run_cancel(run);
    }
    public double __EXT_NATIVE__onnx_session_cancel(double session)
    {
        return __EXT_JNI__onnx_session_cancel(session);
    }
    public double __EXT_NATIVE__onnx_run_is_active(double run)
    {
        return __EXT_JNI__onnx_run_is_active(run);
    }
    public double __EXT_NATIVE__onnx_tensor_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_free(double tensor)
    {
        return __EXT_JNI__onnx_tensor_free(tensor);
    }
    public double __EXT_NATIVE__onnx_tensor_free_all()
    {
        return __EXT_JNI__onnx_tensor_free_all();
    }
    public double __EXT_NATIVE__onnx_tensor_is_valid(double tensor)
    {
        return __EXT_JNI__onnx_tensor_is_valid(tensor);
    }
    public double __EXT_NATIVE__onnx_tensor_get_info(double tensor, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_get_info(tensor, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_get(double tensor, double index)
    {
        return __EXT_JNI__onnx_tensor_get(tensor, index);
    }
    public double __EXT_NATIVE__onnx_tensor_set(double tensor, double index, double value)
    {
        return __EXT_JNI__onnx_tensor_set(tensor, index, value);
    }
    public double __EXT_NATIVE__onnx_tensor_fill(double tensor, double value)
    {
        return __EXT_JNI__onnx_tensor_fill(tensor, value);
    }
    public double __EXT_NATIVE__onnx_tensor_reshape(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_reshape(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_slice(double tensor, double axis, double start, double length)
    {
        return __EXT_JNI__onnx_tensor_slice(tensor, axis, start, length);
    }
    public double __EXT_NATIVE__onnx_tensor_transpose(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_transpose(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_convert(double tensor, double tensor_type)
    {
        return __EXT_JNI__onnx_tensor_convert(tensor, tensor_type);
    }
    public double __EXT_NATIVE__onnx_tensor_softmax(double tensor, double axis)
    {
        return __EXT_JNI__onnx_tensor_softmax(tensor, axis);
    }
    public double __EXT_NATIVE__onnx_tensor_sigmoid(double tensor)
    {
        return __EXT_JNI__onnx_tensor_sigmoid(tensor);
    }
    public double __EXT_NATIVE__onnx_tensor_scale(double tensor, double multiply, double add)
    {
        return __EXT_JNI__onnx_tensor_scale(tensor, multiply, add);
    }
    public double __EXT_NATIVE__onnx_tensor_argmax(double tensor, double axis)
    {
        return __EXT_JNI__onnx_tensor_argmax(tensor, axis);
    }
    public double __EXT_NATIVE__onnx_tensor_get_range(double tensor, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_get_range(tensor, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_top_k(double tensor, double count, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_top_k(tensor, count, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_nms(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_nms(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_from_image(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_from_image(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_to_image(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_to_image(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_image_get_fit(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__onnx_image_get_fit(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_from_audio(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_from_audio(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_from_wav(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_from_wav(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_to_audio(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_to_audio(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__onnx_tensor_mel(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__onnx_tensor_mel(__arg_buffer, __arg_buffer_length);
    }
}