// Where Effekseer's renderer meets GameMaker's graphics: one implementation for Direct3D 11 (win/), one for OpenGL and
// OpenGL ES (gl/). Effekseer draws into GameMaker's current target, with GameMaker's own device or context.
#pragma once

#include <Effekseer.h>
#include <EffekseerRendererCommon/EffekseerRenderer.Renderer.h>

#include <string>

namespace efk_draw
{
// Windows: GameMaker's ID3D11Device and ID3D11DeviceContext. Returns true when they are others than before
bool set_graphics(void* device, void* context);

// Makes the renderer, which can copy the picture behind an effect, in GameMaker's device or current context. name: what draws ("Direct3D 11", "OpenGL 3"...)
EffekseerRenderer::RendererRef create(int squares, std::string& name, std::string& error);

// Around Effekseer's drawing. flip: the projection was turned upside down, so front faces turn the other way
void before(bool flip);
void after(bool flip);

// Effects with distortion bend the picture behind them. The renderer asks for it before each group of them, and gets a copy
// of what is in the current target's viewport by then. After COPIES copies in one draw the last one is used again
constexpr int COPIES = 6;
extern int g_copies;    // made in this draw

// Around making textures and models, which binds them: GameMaker doesn't know, and would draw its next picture with them
struct KeepBindings
{
    KeepBindings();
    ~KeepBindings();
    int kept[5] = {};
};
}  // namespace efk_draw
