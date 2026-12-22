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

// Makes the renderer in GameMaker's device or current context. name: what draws ("Direct3D 11", "OpenGL 3"...)
EffekseerRenderer::RendererRef create(int squares, std::string& name, std::string& error);

// Around Effekseer's drawing. flip: the projection was turned upside down, so front faces turn the other way
void before(bool flip);
void after(bool flip);
}  // namespace efk_draw
