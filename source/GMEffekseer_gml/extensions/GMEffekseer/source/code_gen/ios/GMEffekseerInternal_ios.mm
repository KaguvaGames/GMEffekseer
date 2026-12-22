// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMEffekseerInternal_ios.h"
#import "native/GMEffekseerInternal_exports.h"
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

@implementation GMEffekseerInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMEffekseerInternal class];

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

- (double)__EXT_NATIVE____effekseer_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____effekseer_set_listener(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____effekseer_set_graphics:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____effekseer_set_graphics(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____effekseer_init:(double)max_instances arg1:(double)max_squares arg2:(char*)folder
{
    return __EXT_NATIVE____effekseer_init(max_instances, max_squares, folder);
}
- (double)__EXT_NATIVE__effekseer_shutdown
{
    return __EXT_NATIVE__effekseer_shutdown();
}
- (double)__EXT_NATIVE__effekseer_is_ready
{
    return __EXT_NATIVE__effekseer_is_ready();
}
- (char*)__EXT_NATIVE__effekseer_get_version
{
    return __EXT_NATIVE__effekseer_get_version();
}
- (char*)__EXT_NATIVE__effekseer_get_runtime_version
{
    return __EXT_NATIVE__effekseer_get_runtime_version();
}
- (char*)__EXT_NATIVE__effekseer_get_renderer
{
    return __EXT_NATIVE__effekseer_get_renderer();
}
- (char*)__EXT_NATIVE__effekseer_last_error
{
    return __EXT_NATIVE__effekseer_last_error();
}
- (double)__EXT_NATIVE____effekseer_file_put:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____effekseer_file_put(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____effekseer_file_clear
{
    return __EXT_NATIVE____effekseer_file_clear();
}
- (char*)__EXT_NATIVE____effekseer_effect_needs:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____effekseer_effect_needs(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____effekseer_effect_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____effekseer_effect_open(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__effekseer_effect_destroy:(double)effect
{
    return __EXT_NATIVE__effekseer_effect_destroy(effect);
}
- (double)__EXT_NATIVE__effekseer_effect_get_state:(double)effect
{
    return __EXT_NATIVE__effekseer_effect_get_state(effect);
}
- (char*)__EXT_NATIVE____effekseer_effect_describe:(double)effect
{
    return __EXT_NATIVE____effekseer_effect_describe(effect);
}
- (double)__EXT_NATIVE__effekseer_set_mode:(double)mode arg1:(double)pixels_per_unit
{
    return __EXT_NATIVE__effekseer_set_mode(mode, pixels_per_unit);
}
- (double)__EXT_NATIVE__effekseer_update:(double)frames
{
    return __EXT_NATIVE__effekseer_update(frames);
}
- (double)__EXT_NATIVE__effekseer_get_total_instance_count
{
    return __EXT_NATIVE__effekseer_get_total_instance_count();
}
- (double)__EXT_NATIVE__effekseer_play:(double)effect arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__effekseer_play(effect, x, y, z);
}
- (double)__EXT_NATIVE__effekseer_stop:(double)handle
{
    return __EXT_NATIVE__effekseer_stop(handle);
}
- (double)__EXT_NATIVE__effekseer_stop_emitting:(double)handle
{
    return __EXT_NATIVE__effekseer_stop_emitting(handle);
}
- (double)__EXT_NATIVE__effekseer_stop_all
{
    return __EXT_NATIVE__effekseer_stop_all();
}
- (double)__EXT_NATIVE__effekseer_exists:(double)handle
{
    return __EXT_NATIVE__effekseer_exists(handle);
}
- (double)__EXT_NATIVE__effekseer_set_paused:(double)handle arg1:(double)paused
{
    return __EXT_NATIVE__effekseer_set_paused(handle, paused);
}
- (double)__EXT_NATIVE__effekseer_get_paused:(double)handle
{
    return __EXT_NATIVE__effekseer_get_paused(handle);
}
- (double)__EXT_NATIVE__effekseer_set_paused_all:(double)paused
{
    return __EXT_NATIVE__effekseer_set_paused_all(paused);
}
- (double)__EXT_NATIVE__effekseer_set_shown:(double)handle arg1:(double)shown
{
    return __EXT_NATIVE__effekseer_set_shown(handle, shown);
}
- (double)__EXT_NATIVE__effekseer_get_shown:(double)handle
{
    return __EXT_NATIVE__effekseer_get_shown(handle);
}
- (double)__EXT_NATIVE__effekseer_set_position:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__effekseer_set_position(handle, x, y, z);
}
- (double)__EXT_NATIVE__effekseer_get_position:(double)handle arg1:(double)axis
{
    return __EXT_NATIVE__effekseer_get_position(handle, axis);
}
- (double)__EXT_NATIVE__effekseer_set_rotation:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__effekseer_set_rotation(handle, x, y, z);
}
- (double)__EXT_NATIVE__effekseer_set_scale:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__effekseer_set_scale(handle, x, y, z);
}
- (double)__EXT_NATIVE____effekseer_set_matrix:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____effekseer_set_matrix(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__effekseer_set_target:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__effekseer_set_target(handle, x, y, z);
}
- (double)__EXT_NATIVE__effekseer_set_color:(double)handle arg1:(double)color arg2:(double)alpha
{
    return __EXT_NATIVE__effekseer_set_color(handle, color, alpha);
}
- (double)__EXT_NATIVE__effekseer_set_speed:(double)handle arg1:(double)speed
{
    return __EXT_NATIVE__effekseer_set_speed(handle, speed);
}
- (double)__EXT_NATIVE__effekseer_get_speed:(double)handle
{
    return __EXT_NATIVE__effekseer_get_speed(handle);
}
- (double)__EXT_NATIVE__effekseer_set_dynamic_input:(double)handle arg1:(double)index arg2:(double)value
{
    return __EXT_NATIVE__effekseer_set_dynamic_input(handle, index, value);
}
- (double)__EXT_NATIVE__effekseer_get_dynamic_input:(double)handle arg1:(double)index
{
    return __EXT_NATIVE__effekseer_get_dynamic_input(handle, index);
}
- (double)__EXT_NATIVE__effekseer_send_trigger:(double)handle arg1:(double)index
{
    return __EXT_NATIVE__effekseer_send_trigger(handle, index);
}
- (double)__EXT_NATIVE__effekseer_set_layer:(double)handle arg1:(double)layer
{
    return __EXT_NATIVE__effekseer_set_layer(handle, layer);
}
- (double)__EXT_NATIVE__effekseer_set_frame:(double)handle arg1:(double)frame
{
    return __EXT_NATIVE__effekseer_set_frame(handle, frame);
}
- (double)__EXT_NATIVE__effekseer_set_random_seed:(double)handle arg1:(double)seed
{
    return __EXT_NATIVE__effekseer_set_random_seed(handle, seed);
}
- (double)__EXT_NATIVE__effekseer_get_instance_count:(double)handle
{
    return __EXT_NATIVE__effekseer_get_instance_count(handle);
}
- (double)__EXT_NATIVE____effekseer_draw:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____effekseer_draw(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMEffekseer_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMEffekseer_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMEffekseer_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMEffekseer_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

