// A wood at night, drawn in flat layers, and the spirits in it. The effects give light to the nearer layers
precision highp float;
varying vec2 v_at;
uniform vec4 u_kind;        // 0 the sky, 4 to 8 a layer of trees, far to near, 3 rays of moonlight, 1 what stands in front of everything, 2 a spirit; time; how far the camera has gone; how alive the spirit is
uniform vec4 u_light[6];    // place in pixels, how wide, how strong
uniform vec3 u_colour[6];
float fade(float a, float b, float x) { return 1.0 - smoothstep(b, a, x); } // 1 before b, 0 after a
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float rough(vec2 p) { return noise(p) * 0.5 + noise(p * 2.1 + 7.3) * 0.27 + noise(p * 4.7 + 1.9) * 0.15 + noise(p * 10.3) * 0.08; }
// how solid a layer of trees is at a place. x and y in pixels, y up from the layer's ground
float trees(vec2 p, float wide, float seed, float thick)
{
    float s = 0.0;
    for (int i = -1; i <= 1; i++)
    {
        float id = floor(p.x / wide) + float(i), h = hash(vec2(id, seed)), x = p.x - (id + 0.25 + 0.5 * h) * wide, r = thick * (0.6 + 0.8 * hash(vec2(id, seed + 3.0)));
        x += sin(p.y * 0.011 + h * 20.0) * r * 0.7 + (noise(vec2(p.y * 0.03, id)) - 0.5) * r * 0.5;
        float w = r * (1.0 + 2.2 * exp(-p.y / (r * 2.2)) + 0.5 * smoothstep(250.0, 600.0, p.y));
        s = max(s, fade(1.2, -1.2, abs(x) - w));
        for (int k = 0; k < 3; k++) // branches
        {
            float f = float(k), up = 150.0 + 130.0 * f + 90.0 * hash(vec2(id + f, seed + 7.0));
            // no "? :" beside the variables that it uses: GameMaker's Direct3D code puts it before them
            float side = sign(hash(vec2(id, seed + f * 5.0)) - 0.5), along = x * side;
            float y = p.y - up - along * 0.55 - along * along * 0.0022 - 10.0 * (noise(vec2(along * 0.05, id + f)) - 0.5);
            if (along > 0.0 && along < wide * 0.62) s = max(s, fade(1.2, -1.2, abs(y) - r * 0.34 * (1.0 - along / (wide * 0.62))));
        }
    }
    float leaves = rough(p * vec2(0.010, 0.014) + seed * 3.7) + 0.35 * (noise(p * 0.09 + seed) - 0.5) + 0.25 * (noise(p * 0.23) - 0.5);
    s = max(s, smoothstep(0.0, 0.015, leaves - 0.78 + smoothstep(230.0, 640.0, p.y) * 0.50));
    return s;
}
vec3 lit(vec2 at, float near)
{
    vec3 c = vec3(0.0);
    for (int i = 0; i < 6; i++) { float d = length(at - u_light[i].xy) / max(1.0, u_light[i].z); c += u_colour[i] * u_light[i].w * exp(-d * d * 1.6 - d * 0.8); }
    return c * near;
}
void main()
{
    vec2 at = vec2(v_at.x * 1280.0, v_at.y * 720.0);
    float t = u_kind.y, go = u_kind.z;
    if (u_kind.x > 1.5 && u_kind.x < 2.5) // a spirit: smoke with two eyes
    {
        vec2 p = (v_at - 0.5) * 2.0;
        float a = atan(p.y, p.x), r = length(p * vec2(1.0, 0.86)), tail = smoothstep(-0.2, 1.0, p.y);
        float edge = 0.52 + 0.16 * (rough(vec2(p.x * 2.6 + t * 0.35, p.y * 2.2 - t * 1.3)) - 0.5) * 2.0 + 0.30 * tail * (noise(vec2(p.x * 7.0, p.y * 2.0 - t * 2.3)) - 0.2);
        float body = fade(edge, edge - 0.12, r), shell = fade(edge + 0.22, edge - 0.05, r) - body;
        vec2 e = vec2(abs(p.x + 0.16) - 0.14, p.y + 0.10 + 0.25 * (abs(p.x + 0.16) - 0.14));
        float eye = fade(0.075, 0.045, length(e * vec2(1.0, 1.9))), blink = step(0.06, fract(t * 0.27 + u_kind.z));
        vec3 c = mix(vec3(0.025, 0.012, 0.050), vec3(0.16, 0.05, 0.30), shell + 0.35 * smoothstep(0.2, edge, r));
        c += vec3(1.5, 0.50, 0.20) * eye * blink + vec3(0.6, 0.12, 0.05) * blink * 0.35 * exp(-length(e) * 9.0) * body;
        gl_FragColor = vec4(c, clamp(body * 0.97 + shell * 0.45, 0.0, 1.0) * u_kind.w);
        return;
    }
    if (u_kind.x > 0.5 && u_kind.x < 1.5) // leaves and grass right in front of the camera, out of focus
    {
        vec2 p = vec2(at.x + go * 1.9, 720.0 - at.y);
        float s = smoothstep(-0.10, 0.10, rough(vec2(p.x * 0.006, 3.0)) * 130.0 * (0.55 + 0.45 * sin(p.x * 0.005)) / 60.0 - 0.45 - p.y / 60.0 + 0.6 * (noise(vec2(p.x * 0.05 + p.y * 0.012, 5.0)) - 0.5));
        s = max(s, smoothstep(0.0, 0.20, rough(p * 0.006 + 40.0) - 0.98 + smoothstep(470.0, 800.0, p.y) * 0.72));
        gl_FragColor = vec4(vec3(0.006, 0.014, 0.022) + lit(at, 0.05), s);
        return;
    }
    if (u_kind.x > 3.5) // one layer. Blended with (one, 1 - alpha)
    {
        float k = u_kind.x - 4.0, x = at.x + go * (0.08 + 0.17 * k) + k * 517.0;
        float ground = 560.0 + k * 13.0 - 26.0 * (rough(vec2(x * 0.004, k * 7.0)) - 0.5) * (5.0 - k);
        vec2 p = vec2(x, ground - at.y);
        float s = 0.0;
        if (k < 3.5) s = trees(p / (0.42 + 0.20 * k), 190.0 - 12.0 * k, k * 11.0 + 1.0, 9.0 + 3.0 * k);
        // grass on the ground's edge
        float blade = 7.0 * (0.4 + 0.6 * k * 0.3) * pow(abs(noise(vec2(x * 0.16, k)) * noise(vec2(x * 0.43 + sin(t + x * 0.01) * 0.25, k + 4.0))), 0.7) * 3.0;
        s = max(s, fade(1.0, -1.0, p.y - blade));
        vec3 dark = mix(vec3(0.145, 0.315, 0.345), vec3(0.008, 0.022, 0.034), pow(k / 4.0, 0.62)), near = lit(at, 1.0);
        dark += vec3(0.10, 0.17, 0.16) * (1.0 - k / 5.0) * fade(240.0, 0.0, p.y) * smoothstep(-90.0, 30.0, p.y) * (0.6 + 0.5 * noise(vec2(x * 0.006 - t * 0.12, p.y * 0.012))); // mist
        dark += near * (0.10 + 0.045 * k) * (0.75 + 0.4 * rough(p * 0.03));
        if (k > 3.5) dark += near * 0.30 * smoothstep(-34.0, 3.0, p.y + 2.0) * (0.5 + 0.8 * noise(vec2(x * 0.3, p.y * 0.25))) + vec3(0.05, 0.11, 0.11) * smoothstep(-14.0, 0.0, p.y);
        gl_FragColor = vec4(dark * s + near * 0.10 * (1.0 - s), s);
        return;
    }
    vec2 moon = vec2(880.0, 190.0);
    float away = length(at - moon);
    if (u_kind.x > 2.5) // rays of moonlight, added
    {
        // light from the moon between the trees
        vec2 way = normalize(at - moon);
        float ray = noise(vec2(atan(way.y, way.x) * 14.0, 1.0 + t * 0.05)) * noise(vec2(atan(way.y, way.x) * 33.0, 5.0 - t * 0.04));
        gl_FragColor = vec4(vec3(0.24, 0.36, 0.33) * smoothstep(0.22, 0.75, ray) * exp(-away * 0.0032) * smoothstep(60.0, 260.0, away) * 0.9, 1.0);
        return;
    }
    vec3 c = mix(vec3(0.030, 0.085, 0.145), vec3(0.24, 0.47, 0.50), smoothstep(-80.0, 600.0, at.y));
    c += vec3(0.65, 0.85, 0.80) * (0.75 * exp(-away * 0.011) + 0.30 * exp(-away * 0.0035));
    float disc = fade(74.0, 72.0, away);
    c = mix(c, vec3(1.0, 0.99, 0.90) * (1.0 - 0.30 * smoothstep(0.42, 0.66, rough((at - moon) * 0.022 + 9.0))), disc);
    float g = hash(floor(at / 9.0));
    c += step(0.994, g) * fade(3.5, 0.5, length(fract(at / 9.0) * 9.0 - 4.5)) * 0.6 * fade(420.0, 60.0, at.y);
    gl_FragColor = vec4(c, 1.0);
}
