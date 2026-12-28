// The functions of spec.gmidl, on top of Effekseer's C++ runtime. Everything runs on GameMaker's thread: Effekseer's
// manager has no threads of its own here, and events go to GML through extgen's callback, which queues them.
#include "GMEffekseerInternal_native.h"

#include "../draw/efk_draw.h"

#include <Effekseer.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <map>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

using gm::wire::GMBuffer;
using gm::wire::GMFunction;

#ifndef GMEFFEKSEER_RUNTIME
#define GMEFFEKSEER_RUNTIME "1.80.8"
#endif

namespace
{
enum Error : std::int32_t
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
enum Told : std::int32_t
{
    ToldEffect = 0,
    ToldEnded = 1,
    ToldSoundPlay = 2,
    ToldSoundStop = 3,
    ToldSoundPause = 4,
    ToldSoundResume = 5
};
constexpr double kRad = 3.14159265358979323846 / 180.0;

std::string g_error;
std::int32_t fail(std::int32_t code, std::string why)
{
    g_error = std::move(why);
    return code;
}

GMFunction g_listener;
void tell(Told what, std::int32_t id, const std::string& name, const std::string& json)
{
    if (g_listener) g_listener.call(static_cast<std::int32_t>(what), id, std::string_view(name), std::string_view(json));
}

// ---------------------------------------------------------------------------------------------------------------- text
std::u16string u16(const std::string& s)
{
    std::vector<char16_t> b(s.size() + 2);
    Effekseer::ConvertUtf8ToUtf16(b.data(), static_cast<std::int32_t>(b.size()), s.c_str());
    return std::u16string(b.data());
}
std::string u8(const char16_t* s)
{
    if (!s) return std::string();
    std::size_t n = 0;
    while (s[n]) n++;
    std::vector<char> b(n * 4 + 4);
    Effekseer::ConvertUtf16ToUtf8(b.data(), static_cast<std::int32_t>(b.size()), s);
    return std::string(b.data());
}
// "a\b/./c/../d" -> "a/b/d"
std::string normal(const std::string& path)
{
    std::string p = path;
    std::replace(p.begin(), p.end(), '\\', '/');
    std::vector<std::string> parts;
    std::size_t at = 0;
    const bool root = !p.empty() && p[0] == '/';
    while (at <= p.size())
    {
        std::size_t next = p.find('/', at);
        if (next == std::string::npos) next = p.size();
        std::string part = p.substr(at, next - at);
        if (part == "..")
        {
            if (!parts.empty() && parts.back() != "..") parts.pop_back();
            else parts.push_back(part);
        }
        else if (!part.empty() && part != ".") parts.push_back(part);
        at = next + 1;
    }
    std::string out = root ? "/" : "";
    for (std::size_t i = 0; i < parts.size(); i++) out += (i ? "/" : "") + parts[i];
    return out;
}
// the key of a given file: lower case, because effects made on Windows don't care for case
std::string key(const std::string& path)
{
    std::string k = normal(path);
    for (char& c : k)
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
    return k;
}
std::string join(const std::string& folder, const std::string& file) { return normal(folder.empty() ? file : folder + "/" + file); }
std::string quote(const std::string& s)
{
    std::string o = "\"";
    for (unsigned char c : s)
    {
        if (c == '"' || c == '\\')
        {
            o += '\\';
            o += static_cast<char>(c);
        }
        else if (c < 0x20)
        {
            char b[8];
            std::snprintf(b, sizeof b, "\\u%04x", c);
            o += b;
        }
        else o += static_cast<char>(c);
    }
    return o + "\"";
}
std::string number(double v)
{
    if (!std::isfinite(v)) return "0";
    char b[32];
    std::snprintf(b, sizeof b, "%.9g", v);
    return b;
}

// --------------------------------------------------------------------------------------------- the files of effects
// What GML gave with __effekseer_file_put, by key(); everything else is read from the disk
std::unordered_map<std::string, std::shared_ptr<std::vector<std::uint8_t>>> g_files;

class MemoryReader final : public Effekseer::FileReader
{
    std::shared_ptr<std::vector<std::uint8_t>> bytes_;
    std::size_t at_ = 0;

public:
    explicit MemoryReader(std::shared_ptr<std::vector<std::uint8_t>> b) : bytes_(std::move(b)) {}
    size_t Read(void* buffer, size_t size) override
    {
        const std::size_t n = std::min(size, bytes_->size() - at_);
        if (n) std::memcpy(buffer, bytes_->data() + at_, n);
        at_ += n;
        return n;
    }
    void Seek(int position) override { at_ = std::min<std::size_t>(static_cast<std::size_t>(std::max(position, 0)), bytes_->size()); }
    int GetPosition() const override { return static_cast<int>(at_); }
    size_t GetLength() const override { return bytes_->size(); }
};

class Files final : public Effekseer::FileInterface
{
    Effekseer::DefaultFileInterface disk_;

public:
    Effekseer::FileReaderRef OpenRead(const char16_t* path) override
    {
        auto it = g_files.find(key(u8(path)));
        if (it != g_files.end()) return Effekseer::MakeRefPtr<MemoryReader>(it->second);
        return disk_.OpenRead(path);
    }
    Effekseer::FileReaderRef TryOpenRead(const char16_t* path) override
    {
        auto it = g_files.find(key(u8(path)));
        if (it != g_files.end()) return Effekseer::MakeRefPtr<MemoryReader>(it->second);
        return disk_.TryOpenRead(path);
    }
    Effekseer::FileWriterRef OpenWrite(const char16_t*) override { return nullptr; }
};

// ---------------------------------------------------------------------------------------------------------------- state
struct EffectRec
{
    Effekseer::EffectRef ref;
    std::string folder;
};
struct HandleRec
{
    Effekseer::Handle h = -1;
    std::int32_t effect = 0;
    double x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, sx = 1, sy = 1, sz = 1;
    bool matrix = false;
    float m[16] = {};
    double speed = 1;
};

Effekseer::ManagerRef g_manager;
EffekseerRenderer::RendererRef g_renderer;
std::string g_renderer_name;
std::map<std::int32_t, EffectRec> g_effects;
std::map<std::int32_t, HandleRec> g_handles;
std::int32_t g_next_effect = 0, g_next_handle = 0, g_next_sound = 0;
std::int32_t g_mode = 0;   // EffekseerMode: 0 2D, 1 3D
double g_ppu = 32;         // pixels per unit, 2D
double g_time = 0;         // frames since effekseer_init

bool ready() { return g_manager != nullptr; }
std::int32_t not_ready() { return fail(NotReady, "effekseer_init was not called, or failed"); }

// room pixels (y down) <-> Effekseer's world (units, y up) in 2D. 3D: the same numbers
Effekseer::Vector3D to_world(double x, double y, double z)
{
    if (g_mode == 1) return Effekseer::Vector3D(static_cast<float>(x), static_cast<float>(y), static_cast<float>(z));
    return Effekseer::Vector3D(static_cast<float>(x / g_ppu), static_cast<float>(-y / g_ppu), static_cast<float>(-z / g_ppu));
}
void to_room(const Effekseer::Vector3D& v, double& x, double& y, double& z)
{
    if (g_mode == 1)
    {
        x = v.X;
        y = v.Y;
        z = v.Z;
        return;
    }
    x = v.X * g_ppu;
    y = -v.Y * g_ppu;
    z = -v.Z * g_ppu;
}

void place(HandleRec& r)
{
    if (!g_manager || !g_manager->Exists(r.h)) return;
    Effekseer::Matrix43 m;
    if (r.matrix)
    {
        // the game's matrix, in room space (2D) or GameMaker's space (3D). 2D: D * M * D^-1, D = diag(ppu, -ppu, -ppu)
        const double d[3] = {g_mode == 1 ? 1 : g_ppu, g_mode == 1 ? 1 : -g_ppu, g_mode == 1 ? 1 : -g_ppu};
        for (int i = 0; i < 3; i++)
            for (int j = 0; j < 3; j++) m.Value[i][j] = static_cast<float>(d[i] * r.m[i * 4 + j] / d[j]);
        for (int j = 0; j < 3; j++) m.Value[3][j] = static_cast<float>(r.m[12 + j] / d[j]);
    }
    else
    {
        Effekseer::Matrix43 s, rot, t, sr;
        s.Scaling(static_cast<float>(r.sx), static_cast<float>(r.sy), static_cast<float>(r.sz));
        rot.RotationXYZ(static_cast<float>(r.rx * kRad), static_cast<float>(r.ry * kRad), static_cast<float>(r.rz * kRad));
        const auto p = to_world(r.x, r.y, r.z);
        t.Translation(p.X, p.Y, p.Z);
        Effekseer::Matrix43::Multiple(sr, s, rot);
        Effekseer::Matrix43::Multiple(m, sr, t);
    }
    g_manager->SetMatrix(r.h, m);
}

HandleRec* handle(std::int32_t id)
{
    if (!ready())
    {
        not_ready();
        return nullptr;
    }
    auto it = g_handles.find(id);
    if (it == g_handles.end() || !g_manager->Exists(it->second.h))
    {
        fail(InvalidHandle, "there is no handle " + std::to_string(id) + " (it ended, or was stopped)");
        return nullptr;
    }
    return &it->second;
}
std::int32_t no_handle() { return ready() ? InvalidHandle : NotReady; }
EffectRec* effect(std::int32_t id)
{
    auto it = g_effects.find(id);
    if (it == g_effects.end())
    {
        fail(InvalidHandle, "there is no effect " + std::to_string(id));
        return nullptr;
    }
    return &it->second;
}

// size -1: up to the end
const std::uint8_t* bytes(const GMBuffer& b, std::int32_t offset, std::int32_t& size)
{
    const auto have = static_cast<std::int64_t>(b.length());
    if (size < 0) size = static_cast<std::int32_t>(have - offset);
    if (b.data() && offset >= 0 && size > 0 && static_cast<std::int64_t>(offset) + size <= have) return reinterpret_cast<const std::uint8_t*>(b.data()) + offset;
    fail(InvalidArgument, std::to_string(size) + " bytes at " + std::to_string(offset) + " don't fit in a buffer of " + std::to_string(have));
    return nullptr;
}
// Effekseer's files (.efkefc, .efk) begin with "SKFE" or "EFKE"
bool looks_like_effect(const std::uint8_t* b, std::int32_t size)
{
    return size >= 8 && ((b[0] == 'S' && b[1] == 'K' && b[2] == 'F' && b[3] == 'E') || (b[0] == 'E' && b[1] == 'F' && b[2] == 'K' && b[3] == 'E'));
}

// ---------------------------------------------------------------------------------------------------------------- sounds
// Effekseer's sounds become events: GML plays them with GameMaker's own audio
class SoundFile final : public Effekseer::SoundData
{
public:
    std::string path;
};
class SoundLoader final : public Effekseer::SoundLoader
{
public:
    Effekseer::SoundDataRef Load(const char16_t* path) override
    {
        auto s = Effekseer::MakeRefPtr<SoundFile>();
        s->path = normal(u8(path));
        return s;
    }
    void Unload(Effekseer::SoundDataRef) override {}
};
class SoundPlayer final : public Effekseer::SoundPlayer
{
    // the sounds of each played effect: Effekseer stops and pauses them by that effect ("tag")
    std::unordered_map<Effekseer::SoundTag, std::vector<std::int32_t>> tags_;
    std::unordered_map<Effekseer::SoundTag, std::int32_t> owners_;

    std::int32_t owner(Effekseer::SoundTag tag) const
    {
        auto it = owners_.find(tag);
        return it == owners_.end() ? 0 : it->second;
    }
    void each(Effekseer::SoundTag tag, Told what, bool forget)
    {
        auto it = tags_.find(tag);
        if (it == tags_.end()) return;
        const std::int32_t o = owner(tag);
        for (std::int32_t s : it->second) tell(what, o, "", "{\"sound\":" + std::to_string(s) + "}");
        if (forget)
        {
            tags_.erase(it);
            owners_.erase(tag);
        }
    }

public:
    Effekseer::SoundHandle Play(Effekseer::SoundTag tag, const InstanceParameter& p) override
    {
        auto* f = static_cast<SoundFile*>(p.Data.Get());
        if (!f) return nullptr;
        const std::int32_t id = ++g_next_sound;
        const auto o = static_cast<std::int32_t>(reinterpret_cast<std::intptr_t>(p.UserData));
        tags_[tag].push_back(id);
        owners_[tag] = o;
        double x, y, z;
        to_room(p.Position, x, y, z);
        tell(ToldSoundPlay, o, f->path,
             "{\"sound\":" + std::to_string(id) + ",\"volume\":" + number(p.Volume) + ",\"pitch\":" + number(p.Pitch) + ",\"pan\":" + number(p.Pan) +
                 ",\"mode3d\":" + (p.Mode3D ? "true" : "false") + ",\"x\":" + number(x) + ",\"y\":" + number(y) + ",\"z\":" + number(z) +
                 ",\"distance\":" + number(g_mode == 1 ? p.Distance : p.Distance * g_ppu) + "}");
        return reinterpret_cast<Effekseer::SoundHandle>(static_cast<std::intptr_t>(id));
    }
    void Stop(Effekseer::SoundHandle h, Effekseer::SoundTag tag) override
    {
        tell(ToldSoundStop, owner(tag), "", "{\"sound\":" + std::to_string(reinterpret_cast<std::intptr_t>(h)) + "}");
    }
    void Pause(Effekseer::SoundHandle h, Effekseer::SoundTag tag, bool pause) override
    {
        tell(pause ? ToldSoundPause : ToldSoundResume, owner(tag), "", "{\"sound\":" + std::to_string(reinterpret_cast<std::intptr_t>(h)) + "}");
    }
    bool CheckPlaying(Effekseer::SoundHandle, Effekseer::SoundTag) override { return false; }
    void StopTag(Effekseer::SoundTag tag) override { each(tag, ToldSoundStop, true); }
    void PauseTag(Effekseer::SoundTag tag, bool pause) override { each(tag, pause ? ToldSoundPause : ToldSoundResume, false); }
    bool CheckPlayingTag(Effekseer::SoundTag) override { return false; }
    void StopAll() override
    {
        for (auto& t : tags_)
            for (std::int32_t s : t.second) tell(ToldSoundStop, owner(t.first), "", "{\"sound\":" + std::to_string(s) + "}");
        tags_.clear();
        owners_.clear();
    }
};

void drop_renderer()
{
    if (g_manager) g_manager->StopAllEffects();
    g_effects.clear();
    g_handles.clear();
    g_manager.Reset();
    g_renderer.Reset();
}
}  // namespace

// ------------------------------------------------------------------------------------------------------------- start, end
std::int32_t __effekseer_set_listener(const GMFunction& callback)
{
    g_listener = callback;
    return Ok;
}

std::int32_t __effekseer_set_graphics(std::int64_t device, std::int64_t context)
{
    if (efk_draw::set_graphics(reinterpret_cast<void*>(static_cast<std::intptr_t>(device)), reinterpret_cast<void*>(static_cast<std::intptr_t>(context))) && g_manager)
    {
        // a new device: everything has to be made again
        drop_renderer();
        g_error = "the graphics device changed: call effekseer_init and load the effects again";
    }
    return Ok;
}

std::int32_t __effekseer_init(std::int32_t max_instances, std::int32_t max_squares, std::string_view)
{
    if (g_manager) return Ok;
    if (max_instances < 16 || max_instances > 1000000 || max_squares < 16 || max_squares > 1000000)
        return fail(InvalidArgument, "max_instances and max_squares go from 16 to 1000000");
    std::string err;
    auto r = efk_draw::create(max_squares, g_renderer_name, err);
    if (!r) return fail(Graphics, err);
    r->SetRestorationOfStatesFlag(true);
    auto m = Effekseer::Manager::Create(max_instances);
    if (!m) return fail(Graphics, "Effekseer's manager could not be made");
    // GameMaker's 3D is left-handed. 2D maps onto it too (see to_world and __effekseer_draw)
    m->SetCoordinateSystem(Effekseer::CoordinateSystem::LH);
    m->SetSpriteRenderer(r->CreateSpriteRenderer());
    m->SetRibbonRenderer(r->CreateRibbonRenderer());
    m->SetRingRenderer(r->CreateRingRenderer());
    m->SetTrackRenderer(r->CreateTrackRenderer());
    m->SetModelRenderer(r->CreateModelRenderer());
    auto files = Effekseer::MakeRefPtr<Files>();
    m->SetTextureLoader(r->CreateTextureLoader(files));
    m->SetModelLoader(r->CreateModelLoader(files));
    m->SetMaterialLoader(r->CreateMaterialLoader(files));
    m->SetCurveLoader(Effekseer::MakeRefPtr<Effekseer::CurveLoader>(files));
    m->SetSoundLoader(Effekseer::MakeRefPtr<SoundLoader>());
    m->SetSoundPlayer(Effekseer::MakeRefPtr<SoundPlayer>());
    g_manager = m;
    g_renderer = r;
    g_time = 0;
    return Ok;
}

std::int32_t effekseer_shutdown()
{
    drop_renderer();
    g_files.clear();
    g_renderer_name.clear();
    return Ok;
}

bool effekseer_is_ready() { return ready(); }
std::string effekseer_get_version() { return "1.0.0"; }
std::string effekseer_get_runtime_version() { return GMEFFEKSEER_RUNTIME; }
std::string effekseer_get_renderer() { return ready() ? g_renderer_name : std::string(); }
std::string effekseer_last_error() { return g_error; }

// -------------------------------------------------------------------------------------------------------------- files
std::int32_t __effekseer_file_put(std::string_view path, GMBuffer data, std::int32_t offset, std::int32_t size)
{
    if (path.empty()) return fail(InvalidArgument, "a file needs a name");
    if (size == 0)
    {
        g_files[key(std::string(path))] = std::make_shared<std::vector<std::uint8_t>>();
        return Ok;
    }
    const std::uint8_t* b = bytes(data, offset, size);
    if (!b) return InvalidArgument;
    g_files[key(std::string(path))] = std::make_shared<std::vector<std::uint8_t>>(b, b + size);
    return Ok;
}

std::int32_t __effekseer_file_clear()
{
    g_files.clear();
    return Ok;
}

std::string __effekseer_effect_needs(GMBuffer data, std::int32_t offset, std::int32_t size, std::string_view folder)
{
    const std::uint8_t* b = bytes(data, offset, size);
    if (!b) return "[]";
    if (!looks_like_effect(b, size))
    {
        fail(InvalidData, "not an Effekseer effect (.efkefc or .efk)");
        return "[]";
    }
    // an effect without loaders: only the names of its files
    auto setting = Effekseer::Setting::Create();
    auto e = Effekseer::Effect::Create(setting, b, size, 1.0f, nullptr);
    if (!e)
    {
        fail(InvalidData, "the effect is damaged, or of a newer Effekseer than " GMEFFEKSEER_RUNTIME);
        return "[]";
    }
    const std::string f = normal(std::string(folder));
    std::vector<std::string> all;
    auto add = [&](const char16_t* p) {
        if (!p || !p[0]) return;
        std::string s = join(f, u8(p));
        if (std::find(all.begin(), all.end(), s) == all.end()) all.push_back(s);
    };
    for (int i = 0; i < e->GetColorImageCount(); i++) add(e->GetColorImagePath(i));
    for (int i = 0; i < e->GetNormalImageCount(); i++) add(e->GetNormalImagePath(i));
    for (int i = 0; i < e->GetDistortionImageCount(); i++) add(e->GetDistortionImagePath(i));
    for (int i = 0; i < e->GetModelCount(); i++) add(e->GetModelPath(i));
    for (int i = 0; i < e->GetMaterialCount(); i++) add(e->GetMaterialPath(i));
    for (int i = 0; i < e->GetCurveCount(); i++) add(e->GetCurvePath(i));
    std::string o = "[";
    for (std::size_t i = 0; i < all.size(); i++) o += (i ? "," : "") + quote(all[i]);
    return o + "]";
}

std::int32_t __effekseer_effect_open(GMBuffer data, std::int32_t offset, std::int32_t size, std::string_view folder, double scale)
{
    if (!ready()) return not_ready(), 0;
    const std::uint8_t* b = bytes(data, offset, size);
    if (!b) return 0;
    if (!looks_like_effect(b, size)) return fail(InvalidData, "not an Effekseer effect (.efkefc or .efk)"), 0;
    if (!(scale > 0 && scale < 1e6)) return fail(InvalidArgument, "the scale must be above 0"), 0;
    const std::string f = normal(std::string(folder));
    const std::u16string path = u16(f.empty() ? f : f + "/");
    efk_draw::KeepBindings keep;
    auto e = Effekseer::Effect::Create(g_manager, b, size, static_cast<float>(scale), path.empty() ? nullptr : path.c_str());
    if (!e) return fail(InvalidData, "the effect is damaged, or of a newer Effekseer than " GMEFFEKSEER_RUNTIME), 0;
    const std::int32_t id = ++g_next_effect;
    g_effects[id] = EffectRec{e, f};
    tell(ToldEffect, id, "", "");
    return id;
}

std::int32_t effekseer_effect_destroy(std::int32_t id)
{
    auto it = g_effects.find(id);
    if (it == g_effects.end()) return fail(InvalidHandle, "there is no effect " + std::to_string(id));
    for (auto h = g_handles.begin(); h != g_handles.end();)
    {
        if (h->second.effect == id)
        {
            if (g_manager) g_manager->StopEffect(h->second.h);
            h = g_handles.erase(h);
        }
        else ++h;
    }
    g_effects.erase(it);
    return Ok;
}

std::int32_t effekseer_effect_get_state(std::int32_t id) { return g_effects.count(id) ? 2 : 0; }

std::string __effekseer_effect_describe(std::int32_t id)
{
    auto* r = effect(id);
    if (!r) return "{}";
    auto& e = r->ref;
    std::string o;
    auto list = [&](const char* name, int n, auto get) {
        o += (o.empty() ? "{" : ",") + quote(name) + ":[";
        for (int i = 0; i < n; i++) o += (i ? "," : "") + quote(u8(get(i)));
        o += "]";
    };
    list("textures", e->GetColorImageCount(), [&](int i) { return e->GetColorImagePath(i); });
    list("normal_textures", e->GetNormalImageCount(), [&](int i) { return e->GetNormalImagePath(i); });
    list("distortion_textures", e->GetDistortionImageCount(), [&](int i) { return e->GetDistortionImagePath(i); });
    list("models", e->GetModelCount(), [&](int i) { return e->GetModelPath(i); });
    list("materials", e->GetMaterialCount(), [&](int i) { return e->GetMaterialPath(i); });
    list("sounds", e->GetWaveCount(), [&](int i) { return e->GetWavePath(i); });
    list("curves", e->GetCurveCount(), [&](int i) { return e->GetCurvePath(i); });
    return o + ",\"folder\":" + quote(r->folder) + ",\"scale\":" + number(e->GetMaginification()) + "}";
}

// -------------------------------------------------------------------------------------------------------------- world
std::int32_t effekseer_set_mode(std::int32_t mode, double pixels_per_unit)
{
    if (mode != 0 && mode != 1) return fail(InvalidArgument, "the mode is EffekseerMode.Mode2D or EffekseerMode.Mode3D");
    if (!(pixels_per_unit > 0 && pixels_per_unit < 1e6)) return fail(InvalidArgument, "pixels_per_unit must be above 0");
    g_mode = mode;
    g_ppu = pixels_per_unit;
    for (auto& h : g_handles) place(h.second);
    return Ok;
}

std::int32_t effekseer_update(double frames)
{
    if (!ready()) return not_ready();
    if (!(frames >= 0 && frames <= 600)) return fail(InvalidArgument, "frames go from 0 to 600");
    Effekseer::Manager::UpdateParameter p;
    p.DeltaFrame = static_cast<float>(frames);
    g_manager->Update(p);
    g_time += frames;
    for (auto it = g_handles.begin(); it != g_handles.end();)
    {
        if (!g_manager->Exists(it->second.h))
        {
            const std::int32_t id = it->first;
            it = g_handles.erase(it);
            tell(ToldEnded, id, "", "");
        }
        else ++it;
    }
    return Ok;
}

std::int32_t effekseer_get_total_instance_count() { return ready() ? g_manager->GetTotalInstanceCount() : 0; }

// ------------------------------------------------------------------------------------------------------------ handles
std::int32_t effekseer_play(std::int32_t id, double x, double y, double z)
{
    if (!ready()) return not_ready(), 0;
    auto* e = effect(id);
    if (!e) return 0;
    if (!std::isfinite(x) || !std::isfinite(y) || !std::isfinite(z)) return fail(InvalidArgument, "the place is not a number"), 0;
    const Effekseer::Handle h = g_manager->Play(e->ref, to_world(x, y, z));
    if (h < 0 || !g_manager->Exists(h)) return fail(Full, "too many particles play at once (effekseer_init's max_instances)"), 0;
    const std::int32_t mine = ++g_next_handle;
    HandleRec r;
    r.h = h;
    r.effect = id;
    r.x = x;
    r.y = y;
    r.z = z;
    g_manager->SetUserData(h, reinterpret_cast<void*>(static_cast<std::intptr_t>(mine)));
    auto& at = g_handles[mine] = r;
    place(at);
    return mine;
}

std::int32_t effekseer_stop(std::int32_t id)
{
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->StopEffect(r->h);
    return Ok;
}

std::int32_t effekseer_stop_emitting(std::int32_t id)
{
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->StopRoot(r->h);
    return Ok;
}

std::int32_t effekseer_stop_all()
{
    if (!ready()) return not_ready();
    g_manager->StopAllEffects();
    return Ok;
}

bool effekseer_exists(std::int32_t id)
{
    if (!ready()) return false;
    auto it = g_handles.find(id);
    return it != g_handles.end() && g_manager->Exists(it->second.h);
}

std::int32_t effekseer_set_paused(std::int32_t id, bool paused)
{
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->SetPaused(r->h, paused);
    return Ok;
}
bool effekseer_get_paused(std::int32_t id)
{
    auto* r = handle(id);
    return r && g_manager->GetPaused(r->h);
}
std::int32_t effekseer_set_paused_all(bool paused)
{
    if (!ready()) return not_ready();
    g_manager->SetPausedToAllEffects(paused);
    return Ok;
}

std::int32_t effekseer_set_shown(std::int32_t id, bool shown)
{
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->SetShown(r->h, shown);
    return Ok;
}
bool effekseer_get_shown(std::int32_t id)
{
    auto* r = handle(id);
    return r && g_manager->GetShown(r->h);
}

namespace
{
bool finite3(double a, double b, double c) { return std::isfinite(a) && std::isfinite(b) && std::isfinite(c); }
}  // namespace

std::int32_t effekseer_set_position(std::int32_t id, double x, double y, double z)
{
    if (!finite3(x, y, z)) return fail(InvalidArgument, "a value is not a number");
    auto* r = handle(id);
    if (!r) return no_handle();
    r->x = x;
    r->y = y;
    r->z = z;
    if (r->matrix)
    {
        r->m[12] = static_cast<float>(x);
        r->m[13] = static_cast<float>(y);
        r->m[14] = static_cast<float>(z);
    }
    place(*r);
    return Ok;
}
double effekseer_get_position(std::int32_t id, std::int32_t axis)
{
    auto* r = handle(id);
    if (!r) return 0;
    return axis == 0 ? r->x : axis == 1 ? r->y : axis == 2 ? r->z : 0;
}

std::int32_t effekseer_set_rotation(std::int32_t id, double x, double y, double z)
{
    if (!finite3(x, y, z)) return fail(InvalidArgument, "a value is not a number");
    auto* r = handle(id);
    if (!r) return no_handle();
    r->rx = x;
    r->ry = y;
    r->rz = z;
    r->matrix = false;
    place(*r);
    return Ok;
}

std::int32_t effekseer_set_scale(std::int32_t id, double x, double y, double z)
{
    if (!finite3(x, y, z)) return fail(InvalidArgument, "a value is not a number");
    auto* r = handle(id);
    if (!r) return no_handle();
    r->sx = x;
    r->sy = y;
    r->sz = z;
    r->matrix = false;
    place(*r);
    return Ok;
}

std::int32_t __effekseer_set_matrix(std::int32_t id, GMBuffer matrix)
{
    if (matrix.length() < 64 || !matrix.data()) return fail(InvalidArgument, "a matrix has 16 numbers");
    float m[16];
    std::memcpy(m, matrix.data(), sizeof m);
    for (float v : m)
        if (!std::isfinite(v)) return fail(InvalidArgument, "a value of the matrix is not a number");
    auto* r = handle(id);
    if (!r) return no_handle();
    std::memcpy(r->m, m, sizeof m);
    r->matrix = true;
    r->x = m[12];
    r->y = m[13];
    r->z = m[14];
    place(*r);
    return Ok;
}

std::int32_t effekseer_set_target(std::int32_t id, double x, double y, double z)
{
    if (!finite3(x, y, z)) return fail(InvalidArgument, "a value is not a number");
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->SetTargetLocation(r->h, to_world(x, y, z));
    return Ok;
}

std::int32_t effekseer_set_color(std::int32_t id, std::int32_t color, double alpha)
{
    auto* r = handle(id);
    if (!r) return no_handle();
    // GameMaker's colours are 0xBBGGRR
    const auto a = static_cast<std::uint8_t>(std::lround(std::clamp(std::isfinite(alpha) ? alpha : 1.0, 0.0, 1.0) * 255));
    g_manager->SetAllColor(r->h, Effekseer::Color(static_cast<std::uint8_t>(color & 255), static_cast<std::uint8_t>((color >> 8) & 255),
                                                  static_cast<std::uint8_t>((color >> 16) & 255), a));
    return Ok;
}

std::int32_t effekseer_set_speed(std::int32_t id, double speed)
{
    if (!(speed >= 0 && speed <= 1000)) return fail(InvalidArgument, "speed goes from 0 to 1000");
    auto* r = handle(id);
    if (!r) return no_handle();
    r->speed = speed;
    g_manager->SetSpeed(r->h, static_cast<float>(speed));
    return Ok;
}
double effekseer_get_speed(std::int32_t id)
{
    auto* r = handle(id);
    return r ? r->speed : 0;
}

std::int32_t effekseer_set_dynamic_input(std::int32_t id, std::int32_t index, double value)
{
    if (index < 0 || index > 3) return fail(InvalidArgument, "index goes from 0 to 3");
    if (!std::isfinite(value)) return fail(InvalidArgument, "the value is not a number");
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->SetDynamicInput(r->h, index, static_cast<float>(value));
    return Ok;
}
double effekseer_get_dynamic_input(std::int32_t id, std::int32_t index)
{
    if (index < 0 || index > 3) return fail(InvalidArgument, "index goes from 0 to 3"), 0;
    auto* r = handle(id);
    return r ? g_manager->GetDynamicInput(r->h, index) : 0;
}

std::int32_t effekseer_send_trigger(std::int32_t id, std::int32_t index)
{
    if (index < 0 || index > 3) return fail(InvalidArgument, "index goes from 0 to 3");
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->SendTrigger(r->h, index);
    return Ok;
}

std::int32_t effekseer_set_layer(std::int32_t id, std::int32_t layer)
{
    if (layer < 0 || layer > 31) return fail(InvalidArgument, "layer goes from 0 to 31");
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->SetLayer(r->h, layer);
    return Ok;
}

std::int32_t effekseer_set_frame(std::int32_t id, double frame)
{
    if (!(frame >= 0 && frame <= 1e6)) return fail(InvalidArgument, "frame goes from 0 to 1000000");
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->UpdateHandleToMoveToFrame(r->h, static_cast<float>(frame));
    return Ok;
}

std::int32_t effekseer_set_random_seed(std::int32_t id, std::int32_t seed)
{
    auto* r = handle(id);
    if (!r) return no_handle();
    g_manager->SetRandomSeed(r->h, seed);
    return Ok;
}

std::int32_t effekseer_get_instance_count(std::int32_t id)
{
    auto* r = handle(id);
    return r ? g_manager->GetInstanceCount(r->h) : 0;
}

// ------------------------------------------------------------------------------------------------------------ drawing
static double determinant(const Effekseer::Matrix44& m)
{
    double a[4][4], d = 1;
    for (int i = 0; i < 4; i++)
        for (int j = 0; j < 4; j++) a[i][j] = m.Values[i][j];
    for (int k = 0; k < 4; k++)
    {
        int best = k;
        for (int i = k + 1; i < 4; i++)
            if (std::fabs(a[i][k]) > std::fabs(a[best][k])) best = i;
        if (a[best][k] == 0) return 0;
        if (best != k)
        {
            for (int j = 0; j < 4; j++) std::swap(a[k][j], a[best][j]);
            d = -d;
        }
        d *= a[k][k];
        for (int i = k + 1; i < 4; i++)
            for (int j = 3; j >= k; j--) a[i][j] -= a[k][j] * a[i][k] / a[k][k];
    }
    return d;
}

std::int32_t __effekseer_draw(GMBuffer matrices, std::int32_t layer_mask, std::int32_t flags)
{
    if (!ready()) return not_ready();
    if (matrices.length() < 128 || !matrices.data()) return fail(InvalidArgument, "the matrices need 32 numbers");
    float f[32];
    std::memcpy(f, matrices.data(), sizeof f);
    Effekseer::Matrix44 view, proj;
    for (int i = 0; i < 4; i++)
        for (int j = 0; j < 4; j++)
        {
            view.Values[i][j] = f[i * 4 + j];
            proj.Values[i][j] = f[16 + i * 4 + j];
        }
    if (g_mode == 0)
    {
        // 2D: Effekseer's world is in units with y up. The camera stays rigid (billboards need that): its y and z turn
        // round and its place is in units; the size of a unit in pixels goes into the projection
        const float k = static_cast<float>(g_ppu);
        for (int j = 0; j < 4; j++)
        {
            view.Values[1][j] = -view.Values[1][j];
            view.Values[2][j] = -view.Values[2][j];
        }
        for (int j = 0; j < 3; j++) view.Values[3][j] /= k;
        for (int i = 0; i < 3; i++)
            for (int j = 0; j < 4; j++) proj.Values[i][j] *= k;
    }
    const bool flip = (flags & 1) != 0;
    if (flip)
        for (int i = 0; i < 4; i++) proj.Values[i][1] = -proj.Values[i][1];
    g_renderer->SetProjectionMatrix(proj);
    g_renderer->SetCameraMatrix(view);
    g_renderer->SetTime(static_cast<float>(g_time / 60.0));

    Effekseer::Matrix44 inv;
    Effekseer::Matrix44::Inverse(inv, view);
    Effekseer::Manager::DrawParameter p;
    p.ZNear = 0.0f;
    p.ZFar = 1.0f;
    p.ViewProjectionMatrix = g_renderer->GetCameraProjectionMatrix();
    // Effects can carry a sphere: out of view, they aren't drawn. Effekseer finds the view's six sides from this matrix, and in a
    // mirrored view (GameMaker's with OpenGL) they would face outwards and hide everything. Mirrored again, it is the same view
    if (determinant(p.ViewProjectionMatrix) < 0)
        for (int i = 0; i < 4; i++) p.ViewProjectionMatrix.Values[i][0] = -p.ViewProjectionMatrix.Values[i][0];
    p.CameraPosition = Effekseer::Vector3D(inv.Values[3][0], inv.Values[3][1], inv.Values[3][2]);
    Effekseer::Vector3D front(inv.Values[2][0], inv.Values[2][1], inv.Values[2][2]);
    Effekseer::Vector3D::Normal(front, front);
    p.CameraFrontDirection = front;
    p.CameraCullingMask = layer_mask;
    p.IsSortingEffectsEnabled = true;
    Effekseer::Manager::LayerParameter lp;
    lp.ViewerPosition = p.CameraPosition;
    g_manager->SetLayerParameter(0, lp);

    efk_draw::before(flip);
    g_renderer->BeginRendering();
    g_manager->Draw(p);
    g_renderer->EndRendering();
    efk_draw::after(flip);
    return Ok;
}
