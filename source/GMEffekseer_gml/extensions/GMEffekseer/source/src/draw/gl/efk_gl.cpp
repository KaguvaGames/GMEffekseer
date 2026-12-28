// OpenGL (macOS, Linux) and OpenGL ES (Android, iOS): Effekseer draws in GameMaker's context, which is current while
// GameMaker runs a Draw event. Effekseer keeps the states that it changes and puts GameMaker's back afterwards.
#include "../efk_draw.h"

#include <EffekseerRendererGL.h>
#include <EffekseerRendererGL/EffekseerRendererGL.GLExtension.h>

#include <cstdio>
#include <cstring>

#ifndef GL_CONTEXT_PROFILE_MASK
#define GL_CONTEXT_PROFILE_MASK 0x9126
#endif
#ifndef GL_CONTEXT_CORE_PROFILE_BIT
#define GL_CONTEXT_CORE_PROFILE_BIT 0x00000001
#endif

namespace
{
GLint g_front = GL_CCW;

class Behind : public EffekseerRenderer::DistortingCallback
{
    GLuint texture_ = 0;    // the renderer deletes it with its own
    GLint width_ = 0, height_ = 0;

public:
    bool OnDistorting(EffekseerRenderer::Renderer* renderer) override
    {
        if (texture_ != 0 && efk_draw::g_copies >= efk_draw::COPIES) return true;
        efk_draw::KeepBindings keep;
        GLint view[4] = {};
        glGetIntegerv(GL_VIEWPORT, view);
        if (view[2] <= 0 || view[3] <= 0) return false;
        while (glGetError() != GL_NO_ERROR) {}
        const bool first = texture_ == 0;
        if (first) glGenTextures(1, &texture_);
        EffekseerRendererGL::GLExt::glActiveTexture(GL_TEXTURE0);
        GLint bound = 0;
        glGetIntegerv(GL_TEXTURE_BINDING_2D, &bound);
        glBindTexture(GL_TEXTURE_2D, texture_);
        if (first || width_ != view[2] || height_ != view[3])
        {
            width_ = view[2];
            height_ = view[3];
            glCopyTexImage2D(GL_TEXTURE_2D, 0, GL_RGB, view[0], view[1], width_, height_, 0);
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        }
        else glCopyTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, view[0], view[1], width_, height_);
        const bool ok = glGetError() == GL_NO_ERROR;
        if (!ok) width_ = height_ = 0;
        glBindTexture(GL_TEXTURE_2D, static_cast<GLuint>(bound));
        efk_draw::g_copies++;
        static_cast<EffekseerRendererGL::Renderer*>(renderer)->SetBackground(texture_, false);
        return ok;
    }
};
}

namespace efk_draw
{
bool set_graphics(void*, void*) { return false; }

EffekseerRenderer::RendererRef create(int squares, std::string& name, std::string& error)
{
    const char* v = reinterpret_cast<const char*>(glGetString(GL_VERSION));
    if (!v)
    {
        error = "no OpenGL context is current: call effekseer_init in a Create, Step or Draw event";
        return nullptr;
    }
    int major = 0, minor = 0;
    const char* es = std::strstr(v, "OpenGL ES");
    std::sscanf(es ? es + 9 : v, "%*[^0-9]%d.%d", &major, &minor);
    if (!es) std::sscanf(v, "%d.%d", &major, &minor);
    EffekseerRendererGL::OpenGLDeviceType type;
#if defined(__EFFEKSEER_RENDERER_GLES3__)
    type = es && major < 3 ? EffekseerRendererGL::OpenGLDeviceType::OpenGLES2 : EffekseerRendererGL::OpenGLDeviceType::OpenGLES3;
    name = major < 3 ? "OpenGL ES 2" : "OpenGL ES 3";
#elif defined(__EFFEKSEER_RENDERER_GLES2__)
    type = EffekseerRendererGL::OpenGLDeviceType::OpenGLES2;
    name = "OpenGL ES 2";
#else
    // a core profile has no fixed functions and needs vertex arrays: OpenGL 3. Older and compatibility contexts: OpenGL 2
    GLint profile = 0;
    if (major >= 3)
    {
        while (glGetError() != GL_NO_ERROR) {}
        glGetIntegerv(GL_CONTEXT_PROFILE_MASK, &profile);
        while (glGetError() != GL_NO_ERROR) {}
    }
#if defined(__APPLE__)
    const bool core = major >= 3;   // macOS has only legacy 2.1 and core 3.2+
#else
    const bool core = (profile & GL_CONTEXT_CORE_PROFILE_BIT) != 0;
#endif
    type = core ? EffekseerRendererGL::OpenGLDeviceType::OpenGL3 : EffekseerRendererGL::OpenGLDeviceType::OpenGL2;
    name = core ? "OpenGL 3" : "OpenGL 2";
#endif
    name += std::string(" (") + v + ")";
    auto device = EffekseerRendererGL::CreateGraphicsDevice(type);
    if (!device)
    {
        error = std::string("Effekseer could not use this OpenGL context: ") + v;
        return nullptr;
    }
    auto r = EffekseerRendererGL::Renderer::Create(device, squares);
    if (!r)
    {
        error = std::string("Effekseer's OpenGL renderer could not be made: ") + v;
        return nullptr;
    }
    r->SetDistortingCallback(new Behind());
    return r;
}

int g_copies = 0;

void before(bool flip)
{
    g_copies = 0;
    glGetIntegerv(GL_FRONT_FACE, &g_front);
    if (flip) glFrontFace(g_front == GL_CCW ? GL_CW : GL_CCW);
}

void after(bool)
{
    glFrontFace(static_cast<GLenum>(g_front));
}

KeepBindings::KeepBindings()
{
    glGetIntegerv(GL_ACTIVE_TEXTURE, &kept[0]);
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &kept[1]);
    glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &kept[2]);
    glGetIntegerv(GL_ELEMENT_ARRAY_BUFFER_BINDING, &kept[3]);
    glGetIntegerv(GL_UNPACK_ALIGNMENT, &kept[4]);
}

KeepBindings::~KeepBindings()
{
    EffekseerRendererGL::GLExt::glActiveTexture(static_cast<GLenum>(kept[0]));
    glBindTexture(GL_TEXTURE_2D, static_cast<GLuint>(kept[1]));
    EffekseerRendererGL::GLExt::glBindBuffer(GL_ARRAY_BUFFER, static_cast<GLuint>(kept[2]));
    EffekseerRendererGL::GLExt::glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, static_cast<GLuint>(kept[3]));
    glPixelStorei(GL_UNPACK_ALIGNMENT, kept[4]);
}
}  // namespace efk_draw
