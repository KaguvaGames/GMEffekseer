package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMEffekseerBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMEffekseerInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMEffekseer_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMEffekseer_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMEffekseer_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMEffekseer_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____effekseer_set_listener(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____effekseer_set_listener(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____effekseer_set_graphics(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____effekseer_set_graphics(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____effekseer_init(double max_instances, double max_squares, String folder)
    {
        return __EXT_JNI____effekseer_init(max_instances, max_squares, folder);
    }
    public double __EXT_NATIVE__effekseer_shutdown()
    {
        return __EXT_JNI__effekseer_shutdown();
    }
    public double __EXT_NATIVE__effekseer_is_ready()
    {
        return __EXT_JNI__effekseer_is_ready();
    }
    public String __EXT_NATIVE__effekseer_get_version()
    {
        return __EXT_JNI__effekseer_get_version();
    }
    public String __EXT_NATIVE__effekseer_get_runtime_version()
    {
        return __EXT_JNI__effekseer_get_runtime_version();
    }
    public String __EXT_NATIVE__effekseer_get_renderer()
    {
        return __EXT_JNI__effekseer_get_renderer();
    }
    public String __EXT_NATIVE__effekseer_last_error()
    {
        return __EXT_JNI__effekseer_last_error();
    }
    public double __EXT_NATIVE____effekseer_file_put(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____effekseer_file_put(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____effekseer_file_clear()
    {
        return __EXT_JNI____effekseer_file_clear();
    }
    public String __EXT_NATIVE____effekseer_effect_needs(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____effekseer_effect_needs(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____effekseer_effect_open(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____effekseer_effect_open(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__effekseer_effect_destroy(double effect)
    {
        return __EXT_JNI__effekseer_effect_destroy(effect);
    }
    public double __EXT_NATIVE__effekseer_effect_get_state(double effect)
    {
        return __EXT_JNI__effekseer_effect_get_state(effect);
    }
    public String __EXT_NATIVE____effekseer_effect_describe(double effect)
    {
        return __EXT_JNI____effekseer_effect_describe(effect);
    }
    public double __EXT_NATIVE__effekseer_set_mode(double mode, double pixels_per_unit)
    {
        return __EXT_JNI__effekseer_set_mode(mode, pixels_per_unit);
    }
    public double __EXT_NATIVE__effekseer_update(double frames)
    {
        return __EXT_JNI__effekseer_update(frames);
    }
    public double __EXT_NATIVE__effekseer_get_total_instance_count()
    {
        return __EXT_JNI__effekseer_get_total_instance_count();
    }
    public double __EXT_NATIVE__effekseer_play(double effect, double x, double y, double z)
    {
        return __EXT_JNI__effekseer_play(effect, x, y, z);
    }
    public double __EXT_NATIVE__effekseer_stop(double handle)
    {
        return __EXT_JNI__effekseer_stop(handle);
    }
    public double __EXT_NATIVE__effekseer_stop_emitting(double handle)
    {
        return __EXT_JNI__effekseer_stop_emitting(handle);
    }
    public double __EXT_NATIVE__effekseer_stop_all()
    {
        return __EXT_JNI__effekseer_stop_all();
    }
    public double __EXT_NATIVE__effekseer_exists(double handle)
    {
        return __EXT_JNI__effekseer_exists(handle);
    }
    public double __EXT_NATIVE__effekseer_set_paused(double handle, double paused)
    {
        return __EXT_JNI__effekseer_set_paused(handle, paused);
    }
    public double __EXT_NATIVE__effekseer_get_paused(double handle)
    {
        return __EXT_JNI__effekseer_get_paused(handle);
    }
    public double __EXT_NATIVE__effekseer_set_paused_all(double paused)
    {
        return __EXT_JNI__effekseer_set_paused_all(paused);
    }
    public double __EXT_NATIVE__effekseer_set_shown(double handle, double shown)
    {
        return __EXT_JNI__effekseer_set_shown(handle, shown);
    }
    public double __EXT_NATIVE__effekseer_get_shown(double handle)
    {
        return __EXT_JNI__effekseer_get_shown(handle);
    }
    public double __EXT_NATIVE__effekseer_set_position(double handle, double x, double y, double z)
    {
        return __EXT_JNI__effekseer_set_position(handle, x, y, z);
    }
    public double __EXT_NATIVE__effekseer_get_position(double handle, double axis)
    {
        return __EXT_JNI__effekseer_get_position(handle, axis);
    }
    public double __EXT_NATIVE__effekseer_set_rotation(double handle, double x, double y, double z)
    {
        return __EXT_JNI__effekseer_set_rotation(handle, x, y, z);
    }
    public double __EXT_NATIVE__effekseer_set_scale(double handle, double x, double y, double z)
    {
        return __EXT_JNI__effekseer_set_scale(handle, x, y, z);
    }
    public double __EXT_NATIVE____effekseer_set_matrix(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____effekseer_set_matrix(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__effekseer_set_target(double handle, double x, double y, double z)
    {
        return __EXT_JNI__effekseer_set_target(handle, x, y, z);
    }
    public double __EXT_NATIVE__effekseer_set_color(double handle, double color, double alpha)
    {
        return __EXT_JNI__effekseer_set_color(handle, color, alpha);
    }
    public double __EXT_NATIVE__effekseer_set_speed(double handle, double speed)
    {
        return __EXT_JNI__effekseer_set_speed(handle, speed);
    }
    public double __EXT_NATIVE__effekseer_get_speed(double handle)
    {
        return __EXT_JNI__effekseer_get_speed(handle);
    }
    public double __EXT_NATIVE__effekseer_set_dynamic_input(double handle, double index, double value)
    {
        return __EXT_JNI__effekseer_set_dynamic_input(handle, index, value);
    }
    public double __EXT_NATIVE__effekseer_get_dynamic_input(double handle, double index)
    {
        return __EXT_JNI__effekseer_get_dynamic_input(handle, index);
    }
    public double __EXT_NATIVE__effekseer_send_trigger(double handle, double index)
    {
        return __EXT_JNI__effekseer_send_trigger(handle, index);
    }
    public double __EXT_NATIVE__effekseer_set_layer(double handle, double layer)
    {
        return __EXT_JNI__effekseer_set_layer(handle, layer);
    }
    public double __EXT_NATIVE__effekseer_set_frame(double handle, double frame)
    {
        return __EXT_JNI__effekseer_set_frame(handle, frame);
    }
    public double __EXT_NATIVE__effekseer_set_random_seed(double handle, double seed)
    {
        return __EXT_JNI__effekseer_set_random_seed(handle, seed);
    }
    public double __EXT_NATIVE__effekseer_get_instance_count(double handle)
    {
        return __EXT_JNI__effekseer_get_instance_count(handle);
    }
    public double __EXT_NATIVE____effekseer_draw(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____effekseer_draw(__arg_buffer, __arg_buffer_length);
    }
}