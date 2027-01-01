attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
varying vec3 v_world;
varying vec3 v_normal;
varying vec3 v_place;
varying vec4 v_look;
varying vec4 v_clip;
uniform vec4 u_wind;    // time, how far cloth moves, how high something still moves
void main()
{
    vec3 p = in_Position;
    // cloth: the lower, the more it moves
    float low = max(0.0, 1.0 - p.z / max(0.01, u_wind.z));
    p.xy += vec2(sin(u_wind.x * 2.1 + p.y * 3.0 + p.z * 2.0), cos(u_wind.x * 1.7 + p.x * 4.0 + p.z)) * low * low * u_wind.y;
    v_place = in_Position;
    v_world = (gm_Matrices[MATRIX_WORLD] * vec4(p, 1.0)).xyz;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    v_look = in_Colour;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(p, 1.0);
    v_clip = gl_Position;
}
