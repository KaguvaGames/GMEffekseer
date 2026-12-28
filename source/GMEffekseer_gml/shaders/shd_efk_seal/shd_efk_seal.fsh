// The stone circle: the moon, up to three lights that the spells give, their shadows, and a wet floor
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_clip;
uniform vec4 u_kind;        // 0 floor, 1 stone, 2 sky; time; which way up the target is; 1: the floor mirrors
uniform vec3 u_eye;
uniform vec4 u_light[3];    // place, how strong
uniform vec3 u_colour[3];
uniform vec4 u_stone[12];   // place on the floor, half width, height
uniform sampler2D u_mirror;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float rough(vec2 p) { return noise(p) * 0.5 + noise(p * 2.1 + 7.3) * 0.27 + noise(p * 4.7 + 1.9) * 0.15 + noise(p * 10.3) * 0.08; }
float shade(vec3 p, vec3 to) // how much of a light reaches p past the stones
{
    float open = 1.0;
    vec2 d = to.xy - p.xy;
    float l = max(dot(d, d), 0.0001);
    for (int i = 0; i < 12; i++)
    {
        vec4 s = u_stone[i];
        float t = dot(s.xy - p.xy, d) / l, far = length(s.xy - p.xy);
        if (t > 0.02 && t < 1.0 && far > s.z * 1.7)
        {
            float off = length(p.xy + d * t - s.xy), up = p.z + (to.z - p.z) * t, soft = 0.12 + 0.05 * far;
            open = min(open, max(smoothstep(s.z - soft, s.z + soft, off), smoothstep(s.w - 0.2, s.w + 0.3, up)));
        }
    }
    return open;
}
vec3 sky(vec3 d)
{
    vec3 moon = normalize(vec3(-0.45, 0.80, 0.42));
    float h = max(d.z, 0.0), m = dot(d, moon);
    vec3 c = mix(vec3(0.075, 0.105, 0.19), vec3(0.008, 0.013, 0.036), pow(h, 0.45));
    vec2 q = d.xy / (h + 0.18);
    float cloud = smoothstep(0.42, 0.85, rough(q * 1.3 + u_kind.y * 0.006)) * smoothstep(0.02, 0.25, h);
    vec2 at = d.xy / (h + 0.6) * 110.0, g = floor(at);
    float star = step(0.993, hash(g)) * (1.0 - smoothstep(0.05, 0.30, length(fract(at) - 0.5))) * (0.35 + 0.65 * hash(g + 3.1)) * smoothstep(0.05, 0.3, h) * 1.5;
    c += vec3(0.8, 0.88, 1.0) * star * (1.0 - cloud);
    c = mix(c, vec3(0.05, 0.065, 0.11) + vec3(0.30, 0.34, 0.42) * pow(max(m, 0.0), 10.0), cloud * 0.75);
    c += vec3(0.95, 0.97, 1.0) * smoothstep(0.9982, 0.9986, m) * (0.80 + 0.2 * noise(d.xz * 60.0)) * (1.0 - cloud * 0.6);
    c += vec3(0.16, 0.20, 0.30) * pow(max(m, 0.0), 60.0);
    float ridge = 0.05 + 0.10 * rough(vec2(atan(d.y, d.x) * 5.0, 2.0));
    return mix(vec3(0.018, 0.024, 0.045), c, smoothstep(ridge - 0.003, ridge + 0.003, d.z));
}
void main()
{
    vec3 p = v_world, n = normalize(v_normal), to = normalize(u_eye - p), c;
    if (u_kind.x > 1.5) { gl_FragColor = vec4(sky(normalize(p - u_eye)), 1.0); return; }
    float r = length(p.xy), grain = 0.0, wet = 0.0, rune = 0.0;
    vec3 base;
    if (u_kind.x < 0.5)
    {
        // paving in rings, with the seal cut into it
        float a = atan(p.y, p.x), ring = floor(r / 1.45), many = max(6.0, floor(ring * 5.0));
        vec2 cell = vec2(fract(r / 1.45), fract(a / 6.28318 * many + ring * 0.37));
        float gap = min(min(cell.x, 1.0 - cell.x) * 1.45, min(cell.y, 1.0 - cell.y) * 6.28318 * max(r, 0.5) / many);
        grain = rough(p.xy * 1.7);
        base = mix(vec3(0.15, 0.155, 0.17), vec3(0.27, 0.265, 0.27), grain) * (0.72 + 0.45 * hash(vec2(ring, floor(a / 6.28318 * many + ring * 0.37))));
        float paved = 1.0 - smoothstep(19.5, 20.3, r + grain * 0.7);
        base *= mix(1.0, 0.35 + 0.65 * smoothstep(0.02, 0.09, gap), paved);
        base = mix(mix(vec3(0.05, 0.065, 0.045), vec3(0.09, 0.10, 0.07), grain), base, paved);
        n = normalize(vec3((noise(p.xy * 3.1) - 0.5) * 0.22, (noise(p.xy * 3.1 + 9.0) - 0.5) * 0.22, 1.0));
        wet = smoothstep(0.40, 0.62, rough(p.xy * 0.33 + 4.0)) * 0.85 + 0.15;
        // two rings, a star of seven points, marks between the rings
        float cut = min(abs(r - 7.9), abs(r - 6.3)), k = 6.28318 / 7.0;
        for (int i = 0; i < 7; i++)
        {
            float f = float(i) * k + 0.3;
            vec2 u = vec2(cos(f), sin(f)) * 6.3, v = vec2(cos(f + k * 3.0), sin(f + k * 3.0)) * 6.3, e = v - u;
            cut = min(cut, length(p.xy - u - e * clamp(dot(p.xy - u, e) / dot(e, e), 0.0, 1.0)));
        }
        vec2 m = vec2(fract(a / 6.28318 * 36.0) - 0.5, r - 7.1);
        float id = floor(a / 6.28318 * 36.0);
        m.x *= 1.24;
        float mark = abs(m.x) + step(0.42, abs(m.y));
        for (int i = 0; i < 2; i++) // and two short strokes from its stem, each its own way
        {
            float h = float(i) * 5.0 + id, far = 0.34 * sign(hash(vec2(h, 3.0)) - 0.5), up = (hash(vec2(h, 2.0)) - 0.5) * 0.7;
            vec2 stroke = vec2(far, (hash(vec2(h, 4.0)) - 0.5) * 0.6), from = m - vec2(0.0, up);
            mark = min(mark, length(from - stroke * clamp(dot(from, stroke) / dot(stroke, stroke), 0.0, 1.0)));
        }
        cut = min(cut, mark);
        rune = 1.0 - smoothstep(0.035, 0.09, cut);
        base *= 1.0 - rune * 0.6;
    }
    else
    {
        vec2 q = abs(n.z) > 0.7 ? p.xy : (abs(n.x) > abs(n.y) ? p.yz : p.xz);
        grain = rough(q * 1.3 + 3.0);
        float crack = smoothstep(0.0, 0.05, abs(noise(q * 0.9 + 5.0) - 0.5));
        base = mix(vec3(0.15, 0.155, 0.165), vec3(0.34, 0.33, 0.32), grain) * (0.55 + 0.45 * crack);
        base = mix(base, vec3(0.10, 0.13, 0.07), smoothstep(0.5, 0.75, rough(q * 0.7)) * (0.35 + 0.5 * max(n.z, 0.0)));
        n = normalize(n + (vec3(noise(q * 5.0), noise(q * 5.0 + 4.0), noise(q * 5.0 + 8.0)) - 0.5) * 0.7);
        base *= 0.45 + 0.55 * smoothstep(0.0, 1.2, p.z);
    }
    vec3 moon = normalize(vec3(-0.45, 0.80, 0.42));
    c = base * (vec3(0.34, 0.42, 0.62) * (0.55 + 0.45 * n.z) + vec3(0.95, 1.12, 1.5) * max(dot(n, moon), 0.0) * shade(p, p + moon * 60.0));
    vec3 around = vec3(0.0);
    for (int i = 0; i < 3; i++)
    {
        if (u_light[i].w > 0.003)
        {
            vec3 l = u_light[i].xyz - p;
            float d2 = dot(l, l), s = u_light[i].w / (1.0 + d2 * 0.022);
            l /= sqrt(d2);
            float open = shade(p, u_light[i].xyz);
            c += base * u_colour[i] * s * open * (max(dot(n, l), 0.0) * 2.6 + 0.10);
            c += u_colour[i] * s * open * pow(max(dot(n, normalize(l + to)), 0.0), 46.0) * (0.22 + wet * 0.9);
            around += u_colour[i] * u_light[i].w;
        }
    }
    c += around * rune * 0.9 / (1.0 + max(r - 6.0, 0.0) * 0.4);
    if (u_kind.w > 0.5 && u_kind.x < 0.5)
    {
        vec2 at = vec2(0.5 + 0.5 * v_clip.x / v_clip.w, 0.5 - 0.5 * u_kind.z * v_clip.y / v_clip.w);
        at += (vec2(noise(p.xy * 2.3 + u_kind.y * 0.15), noise(p.xy * 2.3 + 30.0 - u_kind.y * 0.15)) - 0.5) * 0.030 * (1.3 - wet);
        float f = 0.10 + 0.90 * pow(1.0 - max(to.z, 0.0), 3.0);
        c = mix(c, texture2D(u_mirror, at).rgb, clamp(f * wet, 0.0, 0.85));
    }
    float fog = 1.0 - exp(-max(length(u_eye - p) - 26.0, 0.0) * 0.016);
    c = mix(c, vec3(0.045, 0.062, 0.115) + around * 0.018, fog);
    gl_FragColor = vec4(c, 1.0);
}
