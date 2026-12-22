package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMEffekseerBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMEffekseer");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMEffekseer_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMEffekseer_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____effekseer_set_listener(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____effekseer_set_graphics(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____effekseer_init(double max_instances, double max_squares, String folder);
    public static native double __EXT_JNI__effekseer_shutdown();
    public static native double __EXT_JNI__effekseer_is_ready();
    public static native String __EXT_JNI__effekseer_get_version();
    public static native String __EXT_JNI__effekseer_get_runtime_version();
    public static native String __EXT_JNI__effekseer_get_renderer();
    public static native String __EXT_JNI__effekseer_last_error();
    public static native double __EXT_JNI____effekseer_file_put(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____effekseer_file_clear();
    public static native String __EXT_JNI____effekseer_effect_needs(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____effekseer_effect_open(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__effekseer_effect_destroy(double effect);
    public static native double __EXT_JNI__effekseer_effect_get_state(double effect);
    public static native String __EXT_JNI____effekseer_effect_describe(double effect);
    public static native double __EXT_JNI__effekseer_set_mode(double mode, double pixels_per_unit);
    public static native double __EXT_JNI__effekseer_update(double frames);
    public static native double __EXT_JNI__effekseer_get_total_instance_count();
    public static native double __EXT_JNI__effekseer_play(double effect, double x, double y, double z);
    public static native double __EXT_JNI__effekseer_stop(double handle);
    public static native double __EXT_JNI__effekseer_stop_emitting(double handle);
    public static native double __EXT_JNI__effekseer_stop_all();
    public static native double __EXT_JNI__effekseer_exists(double handle);
    public static native double __EXT_JNI__effekseer_set_paused(double handle, double paused);
    public static native double __EXT_JNI__effekseer_get_paused(double handle);
    public static native double __EXT_JNI__effekseer_set_paused_all(double paused);
    public static native double __EXT_JNI__effekseer_set_shown(double handle, double shown);
    public static native double __EXT_JNI__effekseer_get_shown(double handle);
    public static native double __EXT_JNI__effekseer_set_position(double handle, double x, double y, double z);
    public static native double __EXT_JNI__effekseer_get_position(double handle, double axis);
    public static native double __EXT_JNI__effekseer_set_rotation(double handle, double x, double y, double z);
    public static native double __EXT_JNI__effekseer_set_scale(double handle, double x, double y, double z);
    public static native double __EXT_JNI____effekseer_set_matrix(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__effekseer_set_target(double handle, double x, double y, double z);
    public static native double __EXT_JNI__effekseer_set_color(double handle, double color, double alpha);
    public static native double __EXT_JNI__effekseer_set_speed(double handle, double speed);
    public static native double __EXT_JNI__effekseer_get_speed(double handle);
    public static native double __EXT_JNI__effekseer_set_dynamic_input(double handle, double index, double value);
    public static native double __EXT_JNI__effekseer_get_dynamic_input(double handle, double index);
    public static native double __EXT_JNI__effekseer_send_trigger(double handle, double index);
    public static native double __EXT_JNI__effekseer_set_layer(double handle, double layer);
    public static native double __EXT_JNI__effekseer_set_frame(double handle, double frame);
    public static native double __EXT_JNI__effekseer_set_random_seed(double handle, double seed);
    public static native double __EXT_JNI__effekseer_get_instance_count(double handle);
    public static native double __EXT_JNI____effekseer_draw(ByteBuffer __arg_buffer, double __arg_buffer_length);
}