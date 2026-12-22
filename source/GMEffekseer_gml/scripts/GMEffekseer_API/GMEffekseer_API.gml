// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum EffekseerError
{
    Ok = 0,
    NotReady = -1,
    InvalidHandle = -2,
    NotFound = -3,
    InvalidData = -4,
    InvalidArgument = -5,
    NotSupported = -6,
    Graphics = -7,
    Full = -8
}

enum EffekseerEffectState
{
    None = 0,
    Loading = 1,
    Ready = 2,
    Failed = 3
}

enum EffekseerMode
{
    Mode2D = 0,
    Mode3D = 1
}

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

/**
 * @param {Function} _callback
 * @returns {Real}
 */
function __effekseer_set_listener(_callback)
{
    var __available__ = __GMEffekseer_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMEffekseer_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____effekseer_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _device
 * @param {Real} _context
 * @returns {Real}
 */
function __effekseer_set_graphics(_device, _context)
{
    var __available__ = __GMEffekseer_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _device, type: Int64
    if (!is_numeric(_device)) show_error($"{_GMFUNCTION_} :: _device expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _device);

    // param: _context, type: Int64
    if (!is_numeric(_context)) show_error($"{_GMFUNCTION_} :: _context expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _context);

    var __return_value__ = ____effekseer_set_graphics(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __effekseer_init (no wrapper is required)


// Skipping function effekseer_shutdown (no wrapper is required)


// Skipping function effekseer_is_ready (no wrapper is required)


// Skipping function effekseer_get_version (no wrapper is required)


// Skipping function effekseer_get_runtime_version (no wrapper is required)


// Skipping function effekseer_get_renderer (no wrapper is required)


// Skipping function effekseer_last_error (no wrapper is required)


/**
 * @param {String} _path
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __effekseer_file_put(_path, _data, _offset, _size)
{
    var __available__ = __GMEffekseer_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMEffekseer_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = ____effekseer_file_put(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __effekseer_file_clear (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {String} _folder
 * @returns {String}
 */
function __effekseer_effect_needs(_data, _offset, _size, _folder)
{
    var __available__ = __GMEffekseer_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMEffekseer_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _folder, type: String
    if (!is_string(_folder)) show_error($"{_GMFUNCTION_} :: _folder expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_folder));
    buffer_write(__args_buffer__, buffer_string, _folder);

    var __return_value__ = ____effekseer_effect_needs(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {String} _folder
 * @param {Real} _scale
 * @returns {Real}
 */
function __effekseer_effect_open(_data, _offset, _size, _folder, _scale)
{
    var __available__ = __GMEffekseer_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMEffekseer_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _folder, type: String
    if (!is_string(_folder)) show_error($"{_GMFUNCTION_} :: _folder expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_folder));
    buffer_write(__args_buffer__, buffer_string, _folder);

    // param: _scale, type: Float64
    if (!is_numeric(_scale)) show_error($"{_GMFUNCTION_} :: _scale expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _scale);

    var __return_value__ = ____effekseer_effect_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function effekseer_effect_destroy (no wrapper is required)


// Skipping function effekseer_effect_get_state (no wrapper is required)


// Skipping function __effekseer_effect_describe (no wrapper is required)


// Skipping function effekseer_set_mode (no wrapper is required)


// Skipping function effekseer_update (no wrapper is required)


// Skipping function effekseer_get_total_instance_count (no wrapper is required)


// Skipping function effekseer_play (no wrapper is required)


// Skipping function effekseer_stop (no wrapper is required)


// Skipping function effekseer_stop_emitting (no wrapper is required)


// Skipping function effekseer_stop_all (no wrapper is required)


// Skipping function effekseer_exists (no wrapper is required)


// Skipping function effekseer_set_paused (no wrapper is required)


// Skipping function effekseer_get_paused (no wrapper is required)


// Skipping function effekseer_set_paused_all (no wrapper is required)


// Skipping function effekseer_set_shown (no wrapper is required)


// Skipping function effekseer_get_shown (no wrapper is required)


// Skipping function effekseer_set_position (no wrapper is required)


// Skipping function effekseer_get_position (no wrapper is required)


// Skipping function effekseer_set_rotation (no wrapper is required)


// Skipping function effekseer_set_scale (no wrapper is required)


/**
 * @param {Real} _handle
 * @param {Id.Buffer} _matrix
 * @returns {Real}
 */
function __effekseer_set_matrix(_handle, _matrix)
{
    var __available__ = __GMEffekseer_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _matrix, type: Buffer
    if (!buffer_exists(_matrix)) show_error($"{_GMFUNCTION_} :: _matrix expected Id.Buffer", true);
    __GMEffekseer_queue_buffer(buffer_get_address(_matrix), buffer_get_size(_matrix));

    var __return_value__ = ____effekseer_set_matrix(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function effekseer_set_target (no wrapper is required)


// Skipping function effekseer_set_color (no wrapper is required)


// Skipping function effekseer_set_speed (no wrapper is required)


// Skipping function effekseer_get_speed (no wrapper is required)


// Skipping function effekseer_set_dynamic_input (no wrapper is required)


// Skipping function effekseer_get_dynamic_input (no wrapper is required)


// Skipping function effekseer_send_trigger (no wrapper is required)


// Skipping function effekseer_set_layer (no wrapper is required)


// Skipping function effekseer_set_frame (no wrapper is required)


// Skipping function effekseer_set_random_seed (no wrapper is required)


// Skipping function effekseer_get_instance_count (no wrapper is required)


/**
 * @param {Id.Buffer} _matrices
 * @param {Real} _layer_mask
 * @param {Real} _flags
 * @returns {Real}
 */
function __effekseer_draw(_matrices, _layer_mask, _flags)
{
    var __available__ = __GMEffekseer_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _matrices, type: Buffer
    if (!buffer_exists(_matrices)) show_error($"{_GMFUNCTION_} :: _matrices expected Id.Buffer", true);
    __GMEffekseer_queue_buffer(buffer_get_address(_matrices), buffer_get_size(_matrices));

    // param: _layer_mask, type: Int32
    if (!is_numeric(_layer_mask)) show_error($"{_GMFUNCTION_} :: _layer_mask expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _layer_mask);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    var __return_value__ = ____effekseer_draw(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMEffekseer_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMEffekseer_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMEffekseer_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMEffekseer_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMEffekseer_is_available()
{
    static __available__ = extension_exists("GMEffekseer");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export EffekseerError, EffekseerEffectState, EffekseerMode, __effekseer_set_listener, __effekseer_set_graphics, __effekseer_file_put, __effekseer_effect_needs, __effekseer_effect_open, __effekseer_set_matrix, __effekseer_draw
