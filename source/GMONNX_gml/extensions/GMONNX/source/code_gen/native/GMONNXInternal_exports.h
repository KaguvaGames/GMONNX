// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMONNX_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMONNX_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__onnx_get_version();
GMEXPORT char* __EXT_NATIVE__onnx_get_runtime_version();
GMEXPORT double __EXT_NATIVE__onnx_get_availability();
GMEXPORT double __EXT_NATIVE__onnx_has_accelerator(double accelerator);
GMEXPORT char* __EXT_NATIVE__onnx_get_accelerator_name(double accelerator);
GMEXPORT double __EXT_NATIVE__onnx_shutdown();
GMEXPORT char* __EXT_NATIVE__onnx_last_error();
GMEXPORT double __EXT_NATIVE__onnx_get_stats(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_session_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_session_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_session_free(double session);
GMEXPORT double __EXT_NATIVE__onnx_session_is_ready(double session);
GMEXPORT double __EXT_NATIVE__onnx_session_get_info(double session, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_session_get_input(double session, double index, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_session_get_output(double session, double index, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__onnx_session_get_metadata(double session, char* key);
GMEXPORT double __EXT_NATIVE__onnx_session_get_stats(double session, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_run(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_run_cancel(double run);
GMEXPORT double __EXT_NATIVE__onnx_session_cancel(double session);
GMEXPORT double __EXT_NATIVE__onnx_run_is_active(double run);
GMEXPORT double __EXT_NATIVE__onnx_tensor_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_free(double tensor);
GMEXPORT double __EXT_NATIVE__onnx_tensor_free_all();
GMEXPORT double __EXT_NATIVE__onnx_tensor_is_valid(double tensor);
GMEXPORT double __EXT_NATIVE__onnx_tensor_get_info(double tensor, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_write(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_get(double tensor, double index);
GMEXPORT double __EXT_NATIVE__onnx_tensor_set(double tensor, double index, double value);
GMEXPORT double __EXT_NATIVE__onnx_tensor_fill(double tensor, double value);
GMEXPORT double __EXT_NATIVE__onnx_tensor_reshape(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_slice(double tensor, double axis, double start, double length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_transpose(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_convert(double tensor, double tensor_type);
GMEXPORT double __EXT_NATIVE__onnx_tensor_softmax(double tensor, double axis);
GMEXPORT double __EXT_NATIVE__onnx_tensor_sigmoid(double tensor);
GMEXPORT double __EXT_NATIVE__onnx_tensor_scale(double tensor, double multiply, double add);
GMEXPORT double __EXT_NATIVE__onnx_tensor_argmax(double tensor, double axis);
GMEXPORT double __EXT_NATIVE__onnx_tensor_get_range(double tensor, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_top_k(double tensor, double count, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_nms(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_from_image(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_to_image(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_image_get_fit(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_from_audio(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_from_wav(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_to_audio(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__onnx_tensor_mel(char* __arg_buffer, double __arg_buffer_length);

