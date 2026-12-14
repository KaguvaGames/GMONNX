// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMONNXInternal : NSObject
- (char*)__EXT_NATIVE__onnx_get_version;
- (char*)__EXT_NATIVE__onnx_get_runtime_version;
- (double)__EXT_NATIVE__onnx_get_availability;
- (double)__EXT_NATIVE__onnx_has_accelerator:(double)accelerator;
- (char*)__EXT_NATIVE__onnx_get_accelerator_name:(double)accelerator;
- (double)__EXT_NATIVE__onnx_shutdown;
- (char*)__EXT_NATIVE__onnx_last_error;
- (double)__EXT_NATIVE__onnx_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_session_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_session_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_session_free:(double)session;
- (double)__EXT_NATIVE__onnx_session_is_ready:(double)session;
- (double)__EXT_NATIVE__onnx_session_get_info:(double)session arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_session_get_input:(double)session arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_session_get_output:(double)session arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__onnx_session_get_metadata:(double)session arg1:(char*)key;
- (double)__EXT_NATIVE__onnx_session_get_stats:(double)session arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_run:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_run_cancel:(double)run;
- (double)__EXT_NATIVE__onnx_session_cancel:(double)session;
- (double)__EXT_NATIVE__onnx_run_is_active:(double)run;
- (double)__EXT_NATIVE__onnx_tensor_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_free:(double)tensor;
- (double)__EXT_NATIVE__onnx_tensor_free_all;
- (double)__EXT_NATIVE__onnx_tensor_is_valid:(double)tensor;
- (double)__EXT_NATIVE__onnx_tensor_get_info:(double)tensor arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_get:(double)tensor arg1:(double)index;
- (double)__EXT_NATIVE__onnx_tensor_set:(double)tensor arg1:(double)index arg2:(double)value;
- (double)__EXT_NATIVE__onnx_tensor_fill:(double)tensor arg1:(double)value;
- (double)__EXT_NATIVE__onnx_tensor_reshape:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_slice:(double)tensor arg1:(double)axis arg2:(double)start arg3:(double)length;
- (double)__EXT_NATIVE__onnx_tensor_transpose:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_convert:(double)tensor arg1:(double)tensor_type;
- (double)__EXT_NATIVE__onnx_tensor_softmax:(double)tensor arg1:(double)axis;
- (double)__EXT_NATIVE__onnx_tensor_sigmoid:(double)tensor;
- (double)__EXT_NATIVE__onnx_tensor_scale:(double)tensor arg1:(double)multiply arg2:(double)add;
- (double)__EXT_NATIVE__onnx_tensor_argmax:(double)tensor arg1:(double)axis;
- (double)__EXT_NATIVE__onnx_tensor_get_range:(double)tensor arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_top_k:(double)tensor arg1:(double)count arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_nms:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_from_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_to_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_image_get_fit:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_from_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_from_wav:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_to_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__onnx_tensor_mel:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMONNX_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMONNX_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

