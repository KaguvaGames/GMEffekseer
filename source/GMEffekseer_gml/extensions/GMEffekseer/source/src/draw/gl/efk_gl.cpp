// OpenGL (macOS, Linux) and OpenGL ES (Android, iOS): Effekseer draws in GameMaker's context, which is current while
// GameMaker runs a Draw event. Effekseer keeps the states that it changes and puts GameMaker's back afterwards.
#include "../efk_draw.h"

#include <EffekseerRendererGL.h>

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
    return r;
}

void before(bool flip)
{
    glGetIntegerv(GL_FRONT_FACE, &g_front);
    if (flip) glFrontFace(g_front == GL_CCW ? GL_CW : GL_CCW);
}

void after(bool)
{
    glFrontFace(static_cast<GLenum>(g_front));
}
}  // namespace efk_draw
