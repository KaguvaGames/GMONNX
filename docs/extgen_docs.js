/**
 * @function_partial onnx_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial onnx_get_runtime_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial onnx_get_availability
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_has_accelerator
 * @param {Real} accelerator
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial onnx_get_accelerator_name
 * @param {Real} accelerator
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial onnx_shutdown
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial onnx_get_stats
 * @returns {Struct.OnnxStats}
 * @function_end
 */

/**
 * @function_partial onnx_session_load
 * @param {String} path
 * @param {Struct.OnnxSessionOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_session_load_buffer
 * @param {Buffer} model
 * @param {Real} offset
 * @param {Real} size
 * @param {Struct.OnnxSessionOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_session_free
 * @param {Real} session
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_session_is_ready
 * @param {Real} session
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial onnx_session_get_info
 * @param {Real} session
 * @returns {Struct.OnnxSessionInfo}
 * @function_end
 */

/**
 * @function_partial onnx_session_get_input
 * @param {Real} session
 * @param {Real} index
 * @returns {Struct.OnnxValueInfo}
 * @function_end
 */

/**
 * @function_partial onnx_session_get_output
 * @param {Real} session
 * @param {Real} index
 * @returns {Struct.OnnxValueInfo}
 * @function_end
 */

/**
 * @function_partial onnx_session_get_metadata
 * @param {Real} session
 * @param {String} key
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial onnx_session_get_stats
 * @param {Real} session
 * @returns {Struct.OnnxSessionStats}
 * @function_end
 */

/**
 * @function_partial onnx_run
 * @param {Real} session
 * @param {Array[Real]} inputs
 * @param {Struct.OnnxRunOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_run_cancel
 * @param {Real} run
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_session_cancel
 * @param {Real} session
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_run_is_active
 * @param {Real} run
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_create
 * @param {Real} tensor_type
 * @param {Array[Real]} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_free
 * @param {Real} tensor
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_free_all
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_is_valid
 * @param {Real} tensor
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_get_info
 * @param {Real} tensor
 * @returns {Struct.OnnxTensorInfo}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_write
 * @param {Real} tensor
 * @param {Real} first
 * @param {Real} count
 * @param {Buffer} source
 * @param {Real} offset
 * @param {Real} source_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_read
 * @param {Real} tensor
 * @param {Real} first
 * @param {Real} count
 * @param {Buffer} target
 * @param {Real} offset
 * @param {Real} target_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_get
 * @param {Real} tensor
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_set
 * @param {Real} tensor
 * @param {Real} index
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_fill
 * @param {Real} tensor
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_reshape
 * @param {Real} tensor
 * @param {Array[Real]} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_slice
 * @param {Real} tensor
 * @param {Real} axis
 * @param {Real} start
 * @param {Real} length
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_transpose
 * @param {Real} tensor
 * @param {Array[Real]} axes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_convert
 * @param {Real} tensor
 * @param {Real} tensor_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_softmax
 * @param {Real} tensor
 * @param {Real} axis
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_sigmoid
 * @param {Real} tensor
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_scale
 * @param {Real} tensor
 * @param {Real} multiply
 * @param {Real} add
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_argmax
 * @param {Real} tensor
 * @param {Real} axis
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_get_range
 * @param {Real} tensor
 * @returns {Struct.OnnxRange}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_top_k
 * @param {Real} tensor
 * @param {Real} count
 * @returns {Struct.OnnxTopK}
 * @function_end
 */

/**
 * @function_partial onnx_nms
 * @param {Real} boxes
 * @param {Real} scores
 * @param {Struct.OnnxBoxOptions} [options]
 * @returns {Struct.OnnxBoxes}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_from_image
 * @param {Buffer} pixels
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Struct.OnnxImageOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_to_image
 * @param {Real} tensor
 * @param {Buffer} pixels
 * @param {Real} offset
 * @param {Struct.OnnxPictureOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_image_get_fit
 * @param {Real} width
 * @param {Real} height
 * @param {Real} model_width
 * @param {Real} model_height
 * @param {Real} fit
 * @returns {Struct.OnnxImageFit}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_from_audio
 * @param {Buffer} samples
 * @param {Real} offset
 * @param {Real} size
 * @param {Struct.OnnxAudioOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_from_wav
 * @param {Buffer} file
 * @param {Real} offset
 * @param {Real} size
 * @param {Struct.OnnxAudioOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_to_audio
 * @param {Real} tensor
 * @param {Buffer} samples
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial onnx_tensor_mel
 * @param {Real} tensor
 * @param {Struct.OnnxMelOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial OnnxSessionOptions
 * @member {Real} [accelerator]
 * @member {Bool} [allow_fallback]
 * @member {Real} [threads]
 * @member {Bool} [warm_up]
 * @member {Array[String]} [dimension_names]
 * @member {Array[Real]} [dimension_values]
 * @struct_end
 */

/**
 * @struct_partial OnnxSessionInfo
 * @member {Real} session
 * @member {Bool} ready
 * @member {Real} status
 * @member {String} error_message
 * @member {Real} input_count
 * @member {Real} output_count
 * @member {Real} accelerator
 * @member {String} accelerator_name
 * @member {String} fallback_reason
 * @member {Real} node_count
 * @member {Real} accelerated_nodes
 * @member {Real} threads
 * @member {Real} load_ms
 * @member {Real} warm_up_ms
 * @member {String} producer
 * @member {String} graph_name
 * @member {String} description
 * @member {Real} model_version
 * @member {Array[String]} metadata_keys
 * @struct_end
 */

/**
 * @struct_partial OnnxValueInfo
 * @member {Bool} found
 * @member {String} name
 * @member {Real} tensor_type
 * @member {Array[Real]} shape
 * @member {Array[String]} dimension_names
 * @struct_end
 */

/**
 * @struct_partial OnnxSessionStats
 * @member {Real} waiting
 * @member {Real} run_count
 * @member {Real} failed_count
 * @member {Real} last_ms
 * @member {Real} average_ms
 * @member {Real} best_ms
 * @member {Real} worst_ms
 * @struct_end
 */

/**
 * @struct_partial OnnxTensorInfo
 * @member {Real} tensor
 * @member {Bool} valid
 * @member {Real} tensor_type
 * @member {Array[Real]} shape
 * @member {Real} element_count
 * @member {Real} element_bytes
 * @member {Real} byte_size
 * @struct_end
 */

/**
 * @struct_partial OnnxRunOptions
 * @member {Array[String]} [input_names]
 * @member {Array[String]} [output_names]
 * @member {Array[Real]} [output_tensors]
 * @struct_end
 */

/**
 * @struct_partial OnnxResult
 * @member {Real} run
 * @member {Real} session
 * @member {Bool} success
 * @member {Real} status
 * @member {String} error_message
 * @member {Array[Real]} outputs
 * @member {Array[String]} output_names
 * @member {Real} wait_ms
 * @member {Real} run_ms
 * @struct_end
 */

/**
 * @struct_partial OnnxStats
 * @member {Real} sessions
 * @member {Real} tensors
 * @member {Real} tensor_bytes
 * @member {Real} runs
 * @struct_end
 */

/**
 * @struct_partial OnnxImageOptions
 * @member {Real} [width]
 * @member {Real} [height]
 * @member {Real} [fit]
 * @member {Real} [layout]
 * @member {Real} [channels]
 * @member {Real} [tensor_type]
 * @member {Real} [scale]
 * @member {Array[Real]} [mean_value]
 * @member {Array[Real]} [deviation]
 * @member {Real} [pad_colour]
 * @member {Real} [source_x]
 * @member {Real} [source_y]
 * @member {Real} [source_width]
 * @member {Real} [source_height]
 * @member {Bool} [smooth]
 * @struct_end
 */

/**
 * @struct_partial OnnxPictureOptions
 * @member {Real} [width]
 * @member {Real} [height]
 * @member {Real} [layout]
 * @member {Real} [channels]
 * @member {Real} [scale]
 * @member {Array[Real]} [mean_value]
 * @member {Array[Real]} [deviation]
 * @member {Bool} [stretch_range]
 * @member {Bool} [invert]
 * @member {Real} [palette]
 * @member {Bool} [only_alpha]
 * @member {Real} [index]
 * @struct_end
 */

/**
 * @struct_partial OnnxImageFit
 * @member {Real} scale_x
 * @member {Real} scale_y
 * @member {Real} offset_x
 * @member {Real} offset_y
 * @struct_end
 */

/**
 * @struct_partial OnnxAudioOptions
 * @member {Real} [sample_rate]
 * @member {Real} [channels]
 * @member {Real} [sample_type]
 * @member {Real} [target_rate]
 * @member {Real} [length]
 * @member {Bool} [normalize]
 * @member {Bool} [flat]
 * @struct_end
 */

/**
 * @struct_partial OnnxMelOptions
 * @member {Real} [sample_rate]
 * @member {Real} [fft_size]
 * @member {Real} [window_size]
 * @member {Real} [hop_size]
 * @member {Real} [mel_count]
 * @member {Real} [low_hz]
 * @member {Real} [high_hz]
 * @member {Real} [mel_scale]
 * @member {Bool} [area_norm]
 * @member {Real} [spectrum_power]
 * @member {Real} [logarithm]
 * @member {Real} [log_floor]
 * @member {Bool} [center]
 * @member {Bool} [time_first]
 * @member {Real} [mfcc_count]
 * @struct_end
 */

/**
 * @struct_partial OnnxRange
 * @member {Real} minimum
 * @member {Real} maximum
 * @member {Real} average
 * @member {Real} minimum_index
 * @member {Real} maximum_index
 * @struct_end
 */

/**
 * @struct_partial OnnxTopK
 * @member {Array[Real]} indices
 * @member {Array[Real]} values
 * @struct_end
 */

/**
 * @struct_partial OnnxBoxOptions
 * @member {Real} [box_format]
 * @member {Real} [score_threshold]
 * @member {Real} [overlap_threshold]
 * @member {Real} [max_boxes]
 * @member {Bool} [classes_first]
 * @member {Bool} [any_class]
 * @struct_end
 */

/**
 * @struct_partial OnnxBox
 * @member {Real} left
 * @member {Real} top
 * @member {Real} box_width
 * @member {Real} box_height
 * @member {Real} confidence
 * @member {Real} class_index
 * @member {Real} box_index
 * @struct_end
 */

/**
 * @struct_partial OnnxBoxes
 * @member {Array[Struct.OnnxBox]} boxes
 * @struct_end
 */

/**
 * @enum_partial OnnxStatus
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member FileNotFound
 * @member LoadFailed
 * @member RuntimeMissing
 * @member NotReady
 * @member RunFailed
 * @member ShapeMismatch
 * @member TypeMismatch
 * @member BufferTooSmall
 * @member OutOfRange
 * @member NotSupported
 * @member Cancelled
 * @member OutOfMemory
 * @enum_end
 */

/**
 * @enum_partial OnnxType
 * @member Unknown
 * @member Float32
 * @member Uint8
 * @member Int8
 * @member Uint16
 * @member Int16
 * @member Int32
 * @member Int64
 * @member Bool
 * @member Float16
 * @member Float64
 * @member Uint32
 * @member Uint64
 * @enum_end
 */

/**
 * @enum_partial OnnxAccelerator
 * @member Processor
 * @member Hardware
 * @member Fastest
 * @member CoreML
 * @member DirectML
 * @member NNAPI
 * @member XNNPACK
 * @member WebGPU
 * @enum_end
 */

/**
 * @enum_partial OnnxLayout
 * @member PlanesFirst
 * @member PlanesLast
 * @enum_end
 */

/**
 * @enum_partial OnnxChannels
 * @member RGB
 * @member BGR
 * @member Gray
 * @member RGBA
 * @member Alpha
 * @enum_end
 */

/**
 * @enum_partial OnnxFit
 * @member Stretch
 * @member Cover
 * @member Contain
 * @enum_end
 */

/**
 * @enum_partial OnnxPalette
 * @member Gray
 * @member Heat
 * @member Ocean
 * @member Rainbow
 * @enum_end
 */

/**
 * @enum_partial OnnxBoxFormat
 * @member Corners
 * @member Center
 * @member Size
 * @enum_end
 */

/**
 * @enum_partial OnnxMelScale
 * @member HTK
 * @member Slaney
 * @enum_end
 */

/**
 * @enum_partial OnnxLogarithm
 * @member None
 * @member Natural
 * @member Ten
 * @member Decibel
 * @enum_end
 */

