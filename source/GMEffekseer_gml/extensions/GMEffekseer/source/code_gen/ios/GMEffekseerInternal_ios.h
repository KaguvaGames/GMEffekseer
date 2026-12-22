// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMEffekseerInternal : NSObject
- (double)__EXT_NATIVE____effekseer_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____effekseer_set_graphics:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____effekseer_init:(double)max_instances arg1:(double)max_squares arg2:(char*)folder;
- (double)__EXT_NATIVE__effekseer_shutdown;
- (double)__EXT_NATIVE__effekseer_is_ready;
- (char*)__EXT_NATIVE__effekseer_get_version;
- (char*)__EXT_NATIVE__effekseer_get_runtime_version;
- (char*)__EXT_NATIVE__effekseer_get_renderer;
- (char*)__EXT_NATIVE__effekseer_last_error;
- (double)__EXT_NATIVE____effekseer_file_put:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____effekseer_file_clear;
- (char*)__EXT_NATIVE____effekseer_effect_needs:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____effekseer_effect_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__effekseer_effect_destroy:(double)effect;
- (double)__EXT_NATIVE__effekseer_effect_get_state:(double)effect;
- (char*)__EXT_NATIVE____effekseer_effect_describe:(double)effect;
- (double)__EXT_NATIVE__effekseer_set_mode:(double)mode arg1:(double)pixels_per_unit;
- (double)__EXT_NATIVE__effekseer_update:(double)frames;
- (double)__EXT_NATIVE__effekseer_get_total_instance_count;
- (double)__EXT_NATIVE__effekseer_play:(double)effect arg1:(double)x arg2:(double)y arg3:(double)z;
- (double)__EXT_NATIVE__effekseer_stop:(double)handle;
- (double)__EXT_NATIVE__effekseer_stop_emitting:(double)handle;
- (double)__EXT_NATIVE__effekseer_stop_all;
- (double)__EXT_NATIVE__effekseer_exists:(double)handle;
- (double)__EXT_NATIVE__effekseer_set_paused:(double)handle arg1:(double)paused;
- (double)__EXT_NATIVE__effekseer_get_paused:(double)handle;
- (double)__EXT_NATIVE__effekseer_set_paused_all:(double)paused;
- (double)__EXT_NATIVE__effekseer_set_shown:(double)handle arg1:(double)shown;
- (double)__EXT_NATIVE__effekseer_get_shown:(double)handle;
- (double)__EXT_NATIVE__effekseer_set_position:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z;
- (double)__EXT_NATIVE__effekseer_get_position:(double)handle arg1:(double)axis;
- (double)__EXT_NATIVE__effekseer_set_rotation:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z;
- (double)__EXT_NATIVE__effekseer_set_scale:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z;
- (double)__EXT_NATIVE____effekseer_set_matrix:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__effekseer_set_target:(double)handle arg1:(double)x arg2:(double)y arg3:(double)z;
- (double)__EXT_NATIVE__effekseer_set_color:(double)handle arg1:(double)color arg2:(double)alpha;
- (double)__EXT_NATIVE__effekseer_set_speed:(double)handle arg1:(double)speed;
- (double)__EXT_NATIVE__effekseer_get_speed:(double)handle;
- (double)__EXT_NATIVE__effekseer_set_dynamic_input:(double)handle arg1:(double)index arg2:(double)value;
- (double)__EXT_NATIVE__effekseer_get_dynamic_input:(double)handle arg1:(double)index;
- (double)__EXT_NATIVE__effekseer_send_trigger:(double)handle arg1:(double)index;
- (double)__EXT_NATIVE__effekseer_set_layer:(double)handle arg1:(double)layer;
- (double)__EXT_NATIVE__effekseer_set_frame:(double)handle arg1:(double)frame;
- (double)__EXT_NATIVE__effekseer_set_random_seed:(double)handle arg1:(double)seed;
- (double)__EXT_NATIVE__effekseer_get_instance_count:(double)handle;
- (double)__EXT_NATIVE____effekseer_draw:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMEffekseer_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMEffekseer_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

