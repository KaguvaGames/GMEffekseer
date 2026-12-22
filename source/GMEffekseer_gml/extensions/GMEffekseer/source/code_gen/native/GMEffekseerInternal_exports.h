// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMEffekseer_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMEffekseer_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT double __EXT_NATIVE____effekseer_set_listener(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____effekseer_set_graphics(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____effekseer_init(double max_instances, double max_squares, char* folder);
GMEXPORT double __EXT_NATIVE__effekseer_shutdown();
GMEXPORT double __EXT_NATIVE__effekseer_is_ready();
GMEXPORT char* __EXT_NATIVE__effekseer_get_version();
GMEXPORT char* __EXT_NATIVE__effekseer_get_runtime_version();
GMEXPORT char* __EXT_NATIVE__effekseer_get_renderer();
GMEXPORT char* __EXT_NATIVE__effekseer_last_error();
GMEXPORT double __EXT_NATIVE____effekseer_file_put(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____effekseer_file_clear();
GMEXPORT char* __EXT_NATIVE____effekseer_effect_needs(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____effekseer_effect_open(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__effekseer_effect_destroy(double effect);
GMEXPORT double __EXT_NATIVE__effekseer_effect_get_state(double effect);
GMEXPORT char* __EXT_NATIVE____effekseer_effect_describe(double effect);
GMEXPORT double __EXT_NATIVE__effekseer_set_mode(double mode, double pixels_per_unit);
GMEXPORT double __EXT_NATIVE__effekseer_update(double frames);
GMEXPORT double __EXT_NATIVE__effekseer_get_total_instance_count();
GMEXPORT double __EXT_NATIVE__effekseer_play(double effect, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__effekseer_stop(double handle);
GMEXPORT double __EXT_NATIVE__effekseer_stop_emitting(double handle);
GMEXPORT double __EXT_NATIVE__effekseer_stop_all();
GMEXPORT double __EXT_NATIVE__effekseer_exists(double handle);
GMEXPORT double __EXT_NATIVE__effekseer_set_paused(double handle, double paused);
GMEXPORT double __EXT_NATIVE__effekseer_get_paused(double handle);
GMEXPORT double __EXT_NATIVE__effekseer_set_paused_all(double paused);
GMEXPORT double __EXT_NATIVE__effekseer_set_shown(double handle, double shown);
GMEXPORT double __EXT_NATIVE__effekseer_get_shown(double handle);
GMEXPORT double __EXT_NATIVE__effekseer_set_position(double handle, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__effekseer_get_position(double handle, double axis);
GMEXPORT double __EXT_NATIVE__effekseer_set_rotation(double handle, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__effekseer_set_scale(double handle, double x, double y, double z);
GMEXPORT double __EXT_NATIVE____effekseer_set_matrix(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__effekseer_set_target(double handle, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__effekseer_set_color(double handle, double color, double alpha);
GMEXPORT double __EXT_NATIVE__effekseer_set_speed(double handle, double speed);
GMEXPORT double __EXT_NATIVE__effekseer_get_speed(double handle);
GMEXPORT double __EXT_NATIVE__effekseer_set_dynamic_input(double handle, double index, double value);
GMEXPORT double __EXT_NATIVE__effekseer_get_dynamic_input(double handle, double index);
GMEXPORT double __EXT_NATIVE__effekseer_send_trigger(double handle, double index);
GMEXPORT double __EXT_NATIVE__effekseer_set_layer(double handle, double layer);
GMEXPORT double __EXT_NATIVE__effekseer_set_frame(double handle, double frame);
GMEXPORT double __EXT_NATIVE__effekseer_set_random_seed(double handle, double seed);
GMEXPORT double __EXT_NATIVE__effekseer_get_instance_count(double handle);
GMEXPORT double __EXT_NATIVE____effekseer_draw(char* __arg_buffer, double __arg_buffer_length);

