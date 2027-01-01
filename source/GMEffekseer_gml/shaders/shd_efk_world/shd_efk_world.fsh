// The demo's places at night: water that mirrors, old stone, a castle with lit windows, a mage, and the sky. The effects give light
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec3 v_place;
varying vec4 v_look;
varying vec4 v_clip;
uniform vec4 u_kind;        // 0 water, 1 stone, 2 sky, 3 a mage, 4 a castle far away; time; which way up the target is; 1: this is the mirrored picture
uniform vec3 u_eye;
uniform vec4 u_light[4];    // place, how strong
uniform vec3 u_colour[4];
uniform vec4 u_stone[12];   // what throws shadows: place on the floor, half width, height
uniform vec3 u_moon;        // where it is
uniform vec3 u_low;         // the sky at the horizon
uniform vec3 u_high;        // and above
uniform vec3 u_cloth;
uniform sampler2D u_mirror;
float fade(float a, float b, float x) { return 1.0 - smoothstep(b, a, x); } // 1 before b, 0 after a
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float rough(vec2 p) { return noise(p) * 0.5 + noise(p * 2.1 + 7.3) * 0.27 + noise(p * 4.7 + 1.9) * 0.15 + noise(p * 10.3) * 0.08; }
float shade(vec3 p, vec3 to) // how much of a light reaches p
{
    float open = 1.0;
    vec2 d = to.xy - p.xy;
    float l = max(dot(d, d), 0.0001);
    for (int i = 0; i < 12; i++)
    {
        vec4 s = u_stone[i];
        float t = dot(s.xy - p.xy, d) / l, far = length(s.xy - p.xy);
        if (s.z > 0.0 && t > 0.0 && t < 0.92 && far > s.z * 1.5)
        {
            float off = length(p.xy + d * t - s.xy), up = p.z + (to.z - p.z) * t, soft = 0.06 + 0.05 * far;
            open = min(open, max(smoothstep(s.z - soft, s.z + soft, off), smoothstep(s.w - 0.2, s.w + 0.3, up)));
        }
    }
    return open;
}
vec3 sky(vec3 d)
{
    float h = max(d.z, 0.0), m = dot(d, u_moon);
    vec3 c = mix(u_low, u_high, pow(h, 0.5)), pale = mix(u_low, vec3(1.0, 0.95, 0.9), 0.55);
    vec2 q = d.xy / (h + 0.22);
    float cloud = smoothstep(0.45, 0.82, rough(q * vec2(1.1, 1.7) + u_kind.y * 0.006)) * smoothstep(0.02, 0.22, h);
    vec2 at = vec2(atan(d.y, d.x) * 90.0, d.z * 110.0), g = floor(at);
    float star = step(0.988, hash(g)) * (1.0 - smoothstep(0.03, 0.26, length(fract(at) - 0.5))) * (0.3 + 0.7 * hash(g + 3.1)) * smoothstep(0.04, 0.3, h) * 1.4;
    c += vec3(0.8, 0.88, 1.0) * star * (1.0 - cloud);
    c += pale * (0.55 * pow(max(m, 0.0), 260.0) + 0.16 * pow(max(m, 0.0), 24.0));
    c = mix(c, u_low * 0.55 + pale * (0.02 + 0.55 * pow(max(m, 0.0), 14.0)), cloud * 0.62);
    // the moon, with its seas
    vec3 side = normalize(vec3(-u_moon.y, u_moon.x, 0.0)), top = cross(u_moon, side);
    vec2 face = vec2(dot(d, side), dot(d, top)) / 0.088;
    float disc = fade(1.0, 0.975, length(face)) * step(0.0, m);
    c = mix(c, vec3(1.0, 0.94, 0.84) * (0.98 - 0.36 * smoothstep(0.38, 0.68, rough(face * 1.5 + 4.0)) - 0.12 * dot(face, face)), disc * (1.0 - cloud * 0.35));
    // mountains, one behind the other
    float a = atan(d.y, d.x);
    for (int i = 0; i < 3; i++)
    {
        float k = float(i), ridge = (0.155 - k * 0.045) * (0.25 + 1.2 * rough(vec2(a * (2.2 + k * 2.3) + k * 9.0, 2.0 + k)));
        c = mix(mix(u_low, u_high * 0.45, 0.25 + 0.3 * k), c, smoothstep(ridge - 0.0025, ridge + 0.0025, d.z));
    }
    return c;
}
void main()
{
    vec3 p = v_world, n = normalize(v_normal), to = normalize(u_eye - p), c, base;
    if (u_kind.x > 1.5 && u_kind.x < 2.5) { gl_FragColor = vec4(sky(normalize(p - u_eye)), 1.0); return; }
    if (u_kind.w > 0.5 && p.z < 0.0) discard;
    float gloss = 0.1, sharp = 30.0, rim = 0.0, far = length(u_eye - p);
    vec3 glow = vec3(0.0);
    if (u_kind.x < 0.5)
    {
        vec2 q = p.xy * vec2(0.9, 1.6);
        float t = u_kind.y * 0.5, calm = 1.0 / (1.0 + far * 0.03);
        vec2 wave = vec2(noise(q + t) - noise(q + vec2(1.3, 0.2) - t * 0.7), noise(q + 17.0 + t * 0.8) - noise(q + vec2(17.2, 1.3) - t)) * 0.10 + (vec2(noise(q * 3.1 - t), noise(q * 3.1 + 9.0 + t)) - 0.5) * 0.10;
        n = normalize(vec3(wave * calm, 1.0));
        vec2 at = vec2(0.5 + 0.5 * v_clip.x / v_clip.w, 0.5 - 0.5 * u_kind.z * v_clip.y / v_clip.w) + wave * vec2(0.10, 0.34) * calm;
        float f = 0.06 + 0.94 * pow(1.0 - max(dot(n, to), 0.0), 3.2);
        c = mix(u_high * 0.35 + vec3(0.002, 0.008, 0.012), texture2D(u_mirror, clamp(at, 0.002, 0.998)).rgb * 0.94, clamp(f, 0.0, 1.0));
        for (int i = 0; i < 4; i++) // light in the water, and its glitter
        {
            vec3 l = u_light[i].xyz - p;
            float s = u_light[i].w / (1.0 + dot(l, l) * 0.03);
            l = normalize(l);
            c += u_colour[i] * s * (0.035 * max(0.0, l.z) + 1.3 * pow(max(dot(n, normalize(l + to)), 0.0), 160.0)) * shade(p, u_light[i].xyz);
        }
        float haze = 1.0 - exp(-far * 0.0045);
        gl_FragColor = vec4(mix(c, u_low, haze * haze), 1.0);
        return;
    }
    if (u_kind.x < 1.5) // stone: v_look.r 1 is laid in blocks
    {
        vec2 q = abs(n.z) > 0.7 ? p.xy : (abs(n.x) > abs(n.y) ? p.yz : p.xz);
        float grain = rough(q * 1.7 + 3.0), row = floor(q.y / 0.55), x = q.x / 1.1 + 0.5 * mod(row, 2.0);
        vec2 cell = vec2((0.5 - abs(fract(x) - 0.5)) * 1.1, (0.5 - abs(fract(q.y / 0.55) - 0.5)) * 0.55);
        float gap = smoothstep(0.012, 0.055, min(cell.x, cell.y) + 0.03 * (grain - 0.5)), one = hash(vec2(floor(x), row));
        base = mix(vec3(0.24, 0.235, 0.245), vec3(0.48, 0.46, 0.44), grain);
        base *= mix(1.0, (0.35 + 0.65 * gap) * (0.75 + 0.4 * one), v_look.r);
        base = mix(base, vec3(0.085, 0.125, 0.055), smoothstep(0.50, 0.72, rough(q * 0.8 + 11.0)) * (0.35 + 0.5 * max(n.z, 0.0)));
        base *= mix(0.35, 1.0, smoothstep(0.0, 0.5, p.z)); // wet at the water
        n = normalize(n + (vec3(noise(q * 5.0), noise(q * 5.0 + 4.0), noise(q * 5.0 + 8.0)) - 0.5) * 0.55);
        gloss = 0.35;
    }
    else if (u_kind.x < 3.5) // a mage: v_look.r what it is, .g how open the corner is
    {
        float what = floor(v_look.r * 8.0 + 0.5);
        base = u_cloth * (0.75 + 0.5 * noise(v_place.xz * 26.0));
        gloss = 0.12;
        rim = 1.0;
        if (what == 1.0) { base = vec3(0.75, 0.50, 0.18); gloss = 1.3; }
        if (what == 2.0) { base = vec3(0.55, 0.36, 0.26); rim = 0.4; }
        if (what == 3.0) base = vec3(0.10, 0.06, 0.035);
        if (what == 4.0) { base = vec3(0.004); gloss = 0.0; rim = 0.0; }
        if (what == 5.0) glow = u_colour[3] * 2.2;
        if (what < 0.5) // a gold hem on the robe
        {
            float hem = 1.0 - smoothstep(0.05, 0.07, abs(v_place.z - 0.34 - 0.05 * sin(atan(v_place.y, v_place.x + 0.2) * 3.0)));
            base = mix(base, vec3(0.75, 0.50, 0.18), hem * 0.9);
            gloss += hem;
        }
        base *= 0.25 + 0.75 * v_look.g;
        n = normalize(n + (vec3(noise(v_place.xz * 40.0), noise(v_place.yz * 40.0), noise(v_place.xy * 40.0)) - 0.5) * 0.16);
    }
    else // the castle: lit windows
    {
        vec2 q = abs(n.x) > abs(n.y) ? v_place.yz : v_place.xz;
        vec2 w = q / vec2(1.9, 2.6), id = floor(w), f = (fract(w) - 0.5) * vec2(1.9, 2.6);
        float hole = step(max(abs(f.x) - 0.20, f.y > 0.2 ? length(f - vec2(0.0, 0.2)) - 0.20 : -0.45 - f.y), 0.0) * step(abs(n.z), 0.4) * step(0.42, hash(id + floor(v_look.r * 255.0))) * step(1.5, v_place.z);
        base = mix(vec3(0.14, 0.14, 0.17), vec3(0.24, 0.23, 0.25), rough(q * 0.8)) * (0.8 + 0.3 * step(0.06, abs(fract(q.y * 0.9) - 0.5)));
        glow = vec3(1.0, 0.56, 0.20) * hole * (0.7 + 0.5 * hash(id + 5.0)) * 1.5;
        base *= 1.0 - hole;
        if (v_look.g > 0.5 && v_look.r < 0.02) { base = mix(vec3(0.10, 0.10, 0.11), vec3(0.055, 0.075, 0.045), step(0.6, n.z)) * (0.6 + 0.8 * rough(p.xy * 0.9 + p.z)); glow = vec3(0.0); }
        else if (v_look.g > 0.5) base = vec3(0.055, 0.075, 0.13) * (0.7 + 0.5 * hash(floor(v_place.xz * vec2(3.0, 3.5))));
    }
    vec3 pale = mix(u_low, vec3(0.85, 0.92, 1.0), 0.6);
    c = base * (mix(u_low, u_high, 0.4) * 1.5 * (0.55 + 0.45 * n.z) + pale * 1.5 * max(dot(n, u_moon), 0.0) * (u_kind.x < 3.5 ? shade(p, p + u_moon * 60.0) : 1.0));
    c += pale * rim * pow(1.0 - max(dot(n, to), 0.0), 3.0) * 0.55 * max(0.0, dot(n, u_moon) * 0.6 + 0.4);
    c += pale * gloss * pow(max(dot(n, normalize(u_moon + to)), 0.0), sharp) * 0.5;
    for (int i = 0; i < 4; i++)
    {
        vec3 l = u_light[i].xyz - p;
        float d2 = dot(l, l), s = u_light[i].w / (1.0 + d2 * (u_kind.x > 3.5 ? 0.0022 : 0.03));
        l /= sqrt(d2);
        if (u_kind.x < 3.5) s *= shade(p, u_light[i].xyz);
        c += base * u_colour[i] * s * (max(dot(n, l), 0.0) * 2.8 + 0.08);
        c += u_colour[i] * s * gloss * pow(max(dot(n, normalize(l + to)), 0.0), sharp) * 1.3;
        c += u_colour[i] * s * rim * 0.35 * pow(1.0 - max(dot(n, to), 0.0), 3.0) * max(0.0, dot(n, l) + 0.3);
    }
    float fog = 1.0 - exp(-max(far - 20.0, 0.0) * (u_kind.x > 3.5 ? 0.0035 : 0.010));
    gl_FragColor = vec4(mix(c, u_low, fog) + glow, 1.0);
}
