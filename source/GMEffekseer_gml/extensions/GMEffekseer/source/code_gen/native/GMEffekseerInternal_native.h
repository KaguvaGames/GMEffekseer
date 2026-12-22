// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class EffekseerError : std::int32_t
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
    };

    enum class EffekseerEffectState : std::int32_t
    {
        None = 0,
        Loading = 1,
        Ready = 2,
        Failed = 3
    };

    enum class EffekseerMode : std::int32_t
    {
        Mode2D = 0,
        Mode3D = 1
    };

}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

std::int32_t __effekseer_set_listener(const gm::wire::GMFunction& callback);
std::int32_t __effekseer_set_graphics(std::int64_t device, std::int64_t context);
std::int32_t __effekseer_init(std::int32_t max_instances, std::int32_t max_squares, std::string_view folder);
std::int32_t effekseer_shutdown();
bool effekseer_is_ready();
std::string effekseer_get_version();
std::string effekseer_get_runtime_version();
std::string effekseer_get_renderer();
std::string effekseer_last_error();
std::int32_t __effekseer_file_put(std::string_view path, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t __effekseer_file_clear();
std::string __effekseer_effect_needs(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, std::string_view folder);
std::int32_t __effekseer_effect_open(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, std::string_view folder, double scale);
std::int32_t effekseer_effect_destroy(std::int32_t effect);
std::int32_t effekseer_effect_get_state(std::int32_t effect);
std::string __effekseer_effect_describe(std::int32_t effect);
std::int32_t effekseer_set_mode(std::int32_t mode, double pixels_per_unit);
std::int32_t effekseer_update(double frames);
std::int32_t effekseer_get_total_instance_count();
std::int32_t effekseer_play(std::int32_t effect, double x, double y, double z);
std::int32_t effekseer_stop(std::int32_t handle);
std::int32_t effekseer_stop_emitting(std::int32_t handle);
std::int32_t effekseer_stop_all();
bool effekseer_exists(std::int32_t handle);
std::int32_t effekseer_set_paused(std::int32_t handle, bool paused);
bool effekseer_get_paused(std::int32_t handle);
std::int32_t effekseer_set_paused_all(bool paused);
std::int32_t effekseer_set_shown(std::int32_t handle, bool shown);
bool effekseer_get_shown(std::int32_t handle);
std::int32_t effekseer_set_position(std::int32_t handle, double x, double y, double z);
double effekseer_get_position(std::int32_t handle, std::int32_t axis);
std::int32_t effekseer_set_rotation(std::int32_t handle, double x, double y, double z);
std::int32_t effekseer_set_scale(std::int32_t handle, double x, double y, double z);
std::int32_t __effekseer_set_matrix(std::int32_t handle, gm::wire::GMBuffer matrix);
std::int32_t effekseer_set_target(std::int32_t handle, double x, double y, double z);
std::int32_t effekseer_set_color(std::int32_t handle, std::int32_t color, double alpha);
std::int32_t effekseer_set_speed(std::int32_t handle, double speed);
double effekseer_get_speed(std::int32_t handle);
std::int32_t effekseer_set_dynamic_input(std::int32_t handle, std::int32_t index, double value);
double effekseer_get_dynamic_input(std::int32_t handle, std::int32_t index);
std::int32_t effekseer_send_trigger(std::int32_t handle, std::int32_t index);
std::int32_t effekseer_set_layer(std::int32_t handle, std::int32_t layer);
std::int32_t effekseer_set_frame(std::int32_t handle, double frame);
std::int32_t effekseer_set_random_seed(std::int32_t handle, std::int32_t seed);
std::int32_t effekseer_get_instance_count(std::int32_t handle);
std::int32_t __effekseer_draw(gm::wire::GMBuffer matrices, std::int32_t layer_mask, std::int32_t flags);
