// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMEffekseerInternal_native.h"
#include "GMEffekseerInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMEffekseer_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMEffekseer_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE____effekseer_set_listener(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = __effekseer_set_listener(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____effekseer_set_graphics(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: device, type: Int64
    std::int64_t device = gm::wire::codec::readValue<std::int64_t>(__br);

    // field: context, type: Int64
    std::int64_t context = gm::wire::codec::readValue<std::int64_t>(__br);

    auto&& __result = __effekseer_set_graphics(device, context);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____effekseer_init(double max_instances, double max_squares, char* folder)
{
    auto&& __result = __effekseer_init(static_cast<std::int32_t>(max_instances), static_cast<std::int32_t>(max_squares), folder);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_shutdown()
{
    auto&& __result = effekseer_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_is_ready()
{
    auto&& __result = effekseer_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__effekseer_get_version()
{
    static std::string __result;
    __result = effekseer_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__effekseer_get_runtime_version()
{
    static std::string __result;
    __result = effekseer_get_runtime_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__effekseer_get_renderer()
{
    static std::string __result;
    __result = effekseer_get_renderer();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__effekseer_last_error()
{
    static std::string __result;
    __result = effekseer_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____effekseer_file_put(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = __effekseer_file_put(path, data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____effekseer_file_clear()
{
    auto&& __result = __effekseer_file_clear();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____effekseer_effect_needs(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: folder, type: String
    std::string_view folder = gm::wire::codec::readValue<std::string_view>(__br);

    static std::string __result;
    __result = __effekseer_effect_needs(data, offset, size, folder);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____effekseer_effect_open(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: folder, type: String
    std::string_view folder = gm::wire::codec::readValue<std::string_view>(__br);

    // field: scale, type: Float64
    double scale = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __effekseer_effect_open(data, offset, size, folder, scale);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_effect_destroy(double effect)
{
    auto&& __result = effekseer_effect_destroy(static_cast<std::int32_t>(effect));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_effect_get_state(double effect)
{
    auto&& __result = effekseer_effect_get_state(static_cast<std::int32_t>(effect));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____effekseer_effect_describe(double effect)
{
    static std::string __result;
    __result = __effekseer_effect_describe(static_cast<std::int32_t>(effect));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__effekseer_set_mode(double mode, double pixels_per_unit)
{
    auto&& __result = effekseer_set_mode(static_cast<std::int32_t>(mode), static_cast<double>(pixels_per_unit));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_update(double frames)
{
    auto&& __result = effekseer_update(static_cast<double>(frames));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_get_total_instance_count()
{
    auto&& __result = effekseer_get_total_instance_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_play(double effect, double x, double y, double z)
{
    auto&& __result = effekseer_play(static_cast<std::int32_t>(effect), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_stop(double handle)
{
    auto&& __result = effekseer_stop(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_stop_emitting(double handle)
{
    auto&& __result = effekseer_stop_emitting(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_stop_all()
{
    auto&& __result = effekseer_stop_all();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_exists(double handle)
{
    auto&& __result = effekseer_exists(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_paused(double handle, double paused)
{
    auto&& __result = effekseer_set_paused(static_cast<std::int32_t>(handle), static_cast<bool>(paused));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_get_paused(double handle)
{
    auto&& __result = effekseer_get_paused(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_paused_all(double paused)
{
    auto&& __result = effekseer_set_paused_all(static_cast<bool>(paused));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_shown(double handle, double shown)
{
    auto&& __result = effekseer_set_shown(static_cast<std::int32_t>(handle), static_cast<bool>(shown));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_get_shown(double handle)
{
    auto&& __result = effekseer_get_shown(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_position(double handle, double x, double y, double z)
{
    auto&& __result = effekseer_set_position(static_cast<std::int32_t>(handle), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_get_position(double handle, double axis)
{
    auto&& __result = effekseer_get_position(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_rotation(double handle, double x, double y, double z)
{
    auto&& __result = effekseer_set_rotation(static_cast<std::int32_t>(handle), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_scale(double handle, double x, double y, double z)
{
    auto&& __result = effekseer_set_scale(static_cast<std::int32_t>(handle), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____effekseer_set_matrix(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: matrix, type: Buffer
    gm::wire::GMBuffer matrix = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __effekseer_set_matrix(handle, matrix);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_target(double handle, double x, double y, double z)
{
    auto&& __result = effekseer_set_target(static_cast<std::int32_t>(handle), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_color(double handle, double color, double alpha)
{
    auto&& __result = effekseer_set_color(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(color), static_cast<double>(alpha));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_speed(double handle, double speed)
{
    auto&& __result = effekseer_set_speed(static_cast<std::int32_t>(handle), static_cast<double>(speed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_get_speed(double handle)
{
    auto&& __result = effekseer_get_speed(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_dynamic_input(double handle, double index, double value)
{
    auto&& __result = effekseer_set_dynamic_input(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(index), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_get_dynamic_input(double handle, double index)
{
    auto&& __result = effekseer_get_dynamic_input(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_send_trigger(double handle, double index)
{
    auto&& __result = effekseer_send_trigger(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_layer(double handle, double layer)
{
    auto&& __result = effekseer_set_layer(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(layer));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_frame(double handle, double frame)
{
    auto&& __result = effekseer_set_frame(static_cast<std::int32_t>(handle), static_cast<double>(frame));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_set_random_seed(double handle, double seed)
{
    auto&& __result = effekseer_set_random_seed(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(seed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__effekseer_get_instance_count(double handle)
{
    auto&& __result = effekseer_get_instance_count(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____effekseer_draw(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: matrices, type: Buffer
    gm::wire::GMBuffer matrices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: layer_mask, type: Int32
    std::int32_t layer_mask = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = __effekseer_draw(matrices, layer_mask, flags);
    return static_cast<double>(__result);
}

