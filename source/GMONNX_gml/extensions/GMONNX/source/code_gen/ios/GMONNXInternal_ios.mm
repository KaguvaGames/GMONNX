// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMONNXInternal_ios.h"
#import "native/GMONNXInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMONNXInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMONNXInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__onnx_get_version
{
    return __EXT_NATIVE__onnx_get_version();
}
- (char*)__EXT_NATIVE__onnx_get_runtime_version
{
    return __EXT_NATIVE__onnx_get_runtime_version();
}
- (double)__EXT_NATIVE__onnx_get_availability
{
    return __EXT_NATIVE__onnx_get_availability();
}
- (double)__EXT_NATIVE__onnx_has_accelerator:(double)accelerator
{
    return __EXT_NATIVE__onnx_has_accelerator(accelerator);
}
- (char*)__EXT_NATIVE__onnx_get_accelerator_name:(double)accelerator
{
    return __EXT_NATIVE__onnx_get_accelerator_name(accelerator);
}
- (double)__EXT_NATIVE__onnx_shutdown
{
    return __EXT_NATIVE__onnx_shutdown();
}
- (char*)__EXT_NATIVE__onnx_last_error
{
    return __EXT_NATIVE__onnx_last_error();
}
- (double)__EXT_NATIVE__onnx_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_get_stats(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_session_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_session_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_session_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_session_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_session_free:(double)session
{
    return __EXT_NATIVE__onnx_session_free(session);
}
- (double)__EXT_NATIVE__onnx_session_is_ready:(double)session
{
    return __EXT_NATIVE__onnx_session_is_ready(session);
}
- (double)__EXT_NATIVE__onnx_session_get_info:(double)session arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_session_get_info(session, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_session_get_input:(double)session arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_session_get_input(session, index, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_session_get_output:(double)session arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_session_get_output(session, index, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__onnx_session_get_metadata:(double)session arg1:(char*)key
{
    return __EXT_NATIVE__onnx_session_get_metadata(session, key);
}
- (double)__EXT_NATIVE__onnx_session_get_stats:(double)session arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_session_get_stats(session, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_run:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_run(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_run_cancel:(double)run
{
    return __EXT_NATIVE__onnx_run_cancel(run);
}
- (double)__EXT_NATIVE__onnx_session_cancel:(double)session
{
    return __EXT_NATIVE__onnx_session_cancel(session);
}
- (double)__EXT_NATIVE__onnx_run_is_active:(double)run
{
    return __EXT_NATIVE__onnx_run_is_active(run);
}
- (double)__EXT_NATIVE__onnx_tensor_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_free:(double)tensor
{
    return __EXT_NATIVE__onnx_tensor_free(tensor);
}
- (double)__EXT_NATIVE__onnx_tensor_free_all
{
    return __EXT_NATIVE__onnx_tensor_free_all();
}
- (double)__EXT_NATIVE__onnx_tensor_is_valid:(double)tensor
{
    return __EXT_NATIVE__onnx_tensor_is_valid(tensor);
}
- (double)__EXT_NATIVE__onnx_tensor_get_info:(double)tensor arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_get_info(tensor, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_get:(double)tensor arg1:(double)index
{
    return __EXT_NATIVE__onnx_tensor_get(tensor, index);
}
- (double)__EXT_NATIVE__onnx_tensor_set:(double)tensor arg1:(double)index arg2:(double)value
{
    return __EXT_NATIVE__onnx_tensor_set(tensor, index, value);
}
- (double)__EXT_NATIVE__onnx_tensor_fill:(double)tensor arg1:(double)value
{
    return __EXT_NATIVE__onnx_tensor_fill(tensor, value);
}
- (double)__EXT_NATIVE__onnx_tensor_reshape:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_reshape(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_slice:(double)tensor arg1:(double)axis arg2:(double)start arg3:(double)length
{
    return __EXT_NATIVE__onnx_tensor_slice(tensor, axis, start, length);
}
- (double)__EXT_NATIVE__onnx_tensor_transpose:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_transpose(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_convert:(double)tensor arg1:(double)tensor_type
{
    return __EXT_NATIVE__onnx_tensor_convert(tensor, tensor_type);
}
- (double)__EXT_NATIVE__onnx_tensor_softmax:(double)tensor arg1:(double)axis
{
    return __EXT_NATIVE__onnx_tensor_softmax(tensor, axis);
}
- (double)__EXT_NATIVE__onnx_tensor_sigmoid:(double)tensor
{
    return __EXT_NATIVE__onnx_tensor_sigmoid(tensor);
}
- (double)__EXT_NATIVE__onnx_tensor_scale:(double)tensor arg1:(double)multiply arg2:(double)add
{
    return __EXT_NATIVE__onnx_tensor_scale(tensor, multiply, add);
}
- (double)__EXT_NATIVE__onnx_tensor_argmax:(double)tensor arg1:(double)axis
{
    return __EXT_NATIVE__onnx_tensor_argmax(tensor, axis);
}
- (double)__EXT_NATIVE__onnx_tensor_get_range:(double)tensor arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_get_range(tensor, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_top_k:(double)tensor arg1:(double)count arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_top_k(tensor, count, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_nms:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_nms(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_from_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_from_image(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_to_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_to_image(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_image_get_fit:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__onnx_image_get_fit(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_from_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_from_audio(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_from_wav:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_from_wav(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_to_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_to_audio(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__onnx_tensor_mel:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__onnx_tensor_mel(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMONNX_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMONNX_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMONNX_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMONNX_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

