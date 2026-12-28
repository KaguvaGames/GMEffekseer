// Direct3D 11: Effekseer draws with GameMaker's own device and context. Effekseer keeps the states that it changes and puts
// GameMaker's back afterwards (SetRestorationOfStatesFlag), so GameMaker's drawing goes on as before.
#include "../efk_draw.h"

#include <EffekseerRendererDX11.h>
#include <d3d11.h>

namespace
{
ID3D11Device* g_device = nullptr;
ID3D11DeviceContext* g_context = nullptr;

template <class T> struct Held   // released at the end of its block
{
    T* p = nullptr;
    ~Held() { clear(); }
    void clear() { if (p) p->Release(); p = nullptr; }
    T* operator->() const { return p; }
};

class Behind : public EffekseerRenderer::DistortingCallback
{
    Held<ID3D11Texture2D> copy_, single_;   // single_: a multisampled target made plain first
    Held<ID3D11ShaderResourceView> view_;
    D3D11_TEXTURE2D_DESC made_ = {}, plain_ = {};

public:
    bool OnDistorting(EffekseerRenderer::Renderer* renderer) override
    {
        if (view_.p && efk_draw::g_copies >= efk_draw::COPIES) return true;
        Held<ID3D11RenderTargetView> target;
        g_context->OMGetRenderTargets(1, &target.p, nullptr);
        if (!target.p) return false;
        D3D11_RENDER_TARGET_VIEW_DESC how;
        target->GetDesc(&how);
        Held<ID3D11Resource> any;
        target->GetResource(&any.p);
        Held<ID3D11Texture2D> from;
        if (!any.p || FAILED(any->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&from.p)))) return false;
        D3D11_TEXTURE2D_DESC d;
        from->GetDesc(&d);
        D3D11_VIEWPORT port = {};
        UINT ports = 1;
        g_context->RSGetViewports(&ports, &port);
        if (ports == 0) return false;
        const UINT x = port.TopLeftX > 0 ? static_cast<UINT>(port.TopLeftX) : 0, y = port.TopLeftY > 0 ? static_cast<UINT>(port.TopLeftY) : 0;
        if (x >= d.Width || y >= d.Height) return false;
        const UINT w = (x + static_cast<UINT>(port.Width) > d.Width) ? d.Width - x : static_cast<UINT>(port.Width);
        const UINT h = (y + static_cast<UINT>(port.Height) > d.Height) ? d.Height - y : static_cast<UINT>(port.Height);
        if (w == 0 || h == 0) return false;
        ID3D11Resource* source = from.p;
        if (d.SampleDesc.Count > 1)
        {
            if (!single_.p || plain_.Width != d.Width || plain_.Height != d.Height || plain_.Format != d.Format)
            {
                single_.clear();
                plain_ = d;
                plain_.SampleDesc = {1, 0};
                plain_.MipLevels = plain_.ArraySize = 1;
                plain_.Usage = D3D11_USAGE_DEFAULT;
                plain_.BindFlags = D3D11_BIND_SHADER_RESOURCE;
                plain_.CPUAccessFlags = plain_.MiscFlags = 0;
                if (FAILED(g_device->CreateTexture2D(&plain_, nullptr, &single_.p))) return false;
            }
            g_context->ResolveSubresource(single_.p, 0, from.p, 0, how.Format);
            source = single_.p;
        }
        if (!view_.p || made_.Width != w || made_.Height != h || made_.Format != d.Format)
        {
            static_cast<EffekseerRendererDX11::Renderer*>(renderer)->SetBackground(nullptr);
            view_.clear();
            copy_.clear();
            made_ = d;
            made_.Width = w;
            made_.Height = h;
            made_.SampleDesc = {1, 0};
            made_.MipLevels = made_.ArraySize = 1;
            made_.Usage = D3D11_USAGE_DEFAULT;
            made_.BindFlags = D3D11_BIND_SHADER_RESOURCE;
            made_.CPUAccessFlags = made_.MiscFlags = 0;
            if (FAILED(g_device->CreateTexture2D(&made_, nullptr, &copy_.p))) return false;
            D3D11_SHADER_RESOURCE_VIEW_DESC v = {};
            v.Format = how.Format;
            v.ViewDimension = D3D11_SRV_DIMENSION_TEXTURE2D;
            v.Texture2D.MipLevels = 1;
            if (FAILED(g_device->CreateShaderResourceView(copy_.p, &v, &view_.p))) return false;
        }
        const D3D11_BOX box = {x, y, 0, x + w, y + h, 1};
        g_context->CopySubresourceRegion(copy_.p, 0, 0, 0, 0, source, 0, &box);
        efk_draw::g_copies++;
        static_cast<EffekseerRendererDX11::Renderer*>(renderer)->SetBackground(view_.p);
        return true;
    }
};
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
    r->SetDistortingCallback(new Behind());
    name = "Direct3D 11";
    return r;
}

int g_copies = 0;
void before(bool) { g_copies = 0; }
void after(bool) {}
KeepBindings::KeepBindings() {}   // Direct3D makes things without binding them
KeepBindings::~KeepBindings() {}
}  // namespace efk_draw
