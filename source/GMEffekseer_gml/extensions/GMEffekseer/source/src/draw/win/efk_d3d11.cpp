// Direct3D 11: Effekseer draws with GameMaker's own device and context. Effekseer keeps the states that it changes and puts
// GameMaker's back afterwards (SetRestorationOfStatesFlag), so GameMaker's drawing goes on as before.
#include "../efk_draw.h"

#include <EffekseerRendererDX11.h>
#include <d3d11.h>

namespace
{
ID3D11Device* g_device = nullptr;
ID3D11DeviceContext* g_context = nullptr;
}  // namespace

namespace efk_draw
{
bool set_graphics(void* device, void* context)
{
    auto* d = static_cast<ID3D11Device*>(device);
    auto* c = static_cast<ID3D11DeviceContext*>(context);
    const bool changed = d != g_device || c != g_context;
    g_device = d;
    g_context = c;
    return changed;
}

EffekseerRenderer::RendererRef create(int squares, std::string& name, std::string& error)
{
    if (!g_device || !g_context)
    {
        error = "GameMaker's Direct3D 11 device was not given (os_get_info has no video_d3d11_device)";
        return nullptr;
    }
    auto device = EffekseerRendererDX11::CreateGraphicsDevice(g_device, g_context);
    if (!device)
    {
        error = "Effekseer could not use GameMaker's Direct3D 11 device";
        return nullptr;
    }
    auto r = EffekseerRendererDX11::Renderer::Create(device, squares, D3D11_COMPARISON_LESS_EQUAL, false);
    if (!r)
    {
        error = "Effekseer's Direct3D 11 renderer could not be made (its shaders or buffers)";
        return nullptr;
    }
    name = "Direct3D 11";
    return r;
}

void before(bool) {}
void after(bool) {}
}  // namespace efk_draw
