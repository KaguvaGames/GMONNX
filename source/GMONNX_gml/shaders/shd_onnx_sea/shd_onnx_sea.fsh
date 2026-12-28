// The game the network repaints: a boat on the sea, an island with a lighthouse and a village. All of it is distances, no models, no pictures
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;   // width / height, seconds, angle of the camera, its distance from the boat
uniform vec4 u_sky;    // height of the sun, how high the waves are, where the boat is along the shore, height of the camera

float g_mat;
vec3 g_boat;
mat2 g_heel;
mat2 g_pitch;

float hash1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float value2(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), f.x), mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cloudy(vec2 p) { return value2(p) * 0.5 + value2(p * 2.1 + 3.1) * 0.27 + value2(p * 4.3 + 7.7) * 0.15 + value2(p * 8.7 + 1.3) * 0.08; }
mat2 turn(float a)
{
    float c = cos(a);
    float s = sin(a);
    return mat2(c, -s, s, c);
}
float smin(float a, float b, float k)
{
    float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
    return mix(b, a, h) - k * h * (1.0 - h);
}
float box(vec3 p, vec3 b)
{
    vec3 q = abs(p) - b;
    return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);
}
float sea(vec2 p)
{
    float t = u_view.y;
    float h = 0.55 * sin(p.x * 0.42 + p.y * 0.18 + t * 1.05) + 0.34 * sin(p.x * -0.31 + p.y * 0.63 + t * 1.32);
    float a = sin(p.x * 0.95 + p.y * 0.55 + t * 1.75 + h);
    h += 0.26 * (1.0 - abs(a)) + 0.09 * sin(p.x * 2.1 - p.y * 1.6 + t * 2.3);
    return h * u_sky.y;
}
void take(inout float d, float n, float m)
{
    if (n < d) { d = n; g_mat = m; }
}
// 1 hull, 2 stripe, 3 wood, 4 sail, 5 flag
float boat(vec3 p)
{
    p -= g_boat;
    p.xz = turn(1.15) * p.xz;     // it sails to the right
    p.xy = g_heel * p.xy;
    p.yz = g_pitch * p.yz;
    float d = length(p - vec3(0.0, 1.6, 0.0)) - 3.3;
    if (d > 0.6) { g_mat = 1.0; return d; }
    d = 1e5;
    // the hull: narrow at both ends, open on top
    float along = clamp(p.z / 1.75, -1.0, 1.0);
    float wide = 0.62 * (1.0 - along * along * (along > 0.0 ? 1.0 : 0.72));
    float rise = 0.22 * along * along;
    vec3 q = vec3(p.x, p.y - rise, p.z);
    float hull = max(length(vec2(q.x / max(wide, 0.05), (q.y - 0.30) / 0.62)) - 1.0, q.y - 0.34) * 0.40;
    hull = max(hull, abs(p.z) - 1.75);
    take(d, hull, q.y > 0.16 && q.y < 0.28 ? 2.0 : 1.0);
    take(d, box(q - vec3(0.0, 0.34, 0.0), vec3(max(wide - 0.03, 0.01), 0.03, 1.60)) * 0.6, 3.0);
    take(d, box(p - vec3(0.0, 0.55, -0.85), vec3(0.24, 0.24, 0.32)) - 0.03, 6.0);
    take(d, length(vec2(length(p.xz - vec2(0.0, 0.28)), max(p.y - 3.35, 0.0))) - 0.045, 3.0);
    take(d, length(vec3(p.x, p.y - 0.86, max(abs(p.z + 0.55) - 0.85, 0.0))) - 0.032, 3.0);
    // sails, blown to one side
    float up = clamp((p.y - 0.95) / 2.25, 0.0, 1.0);
    float back = 0.22 - 1.55 * (1.0 - up);
    float belly = 0.34 * sin(3.14159 * up) * sin(3.14159 * clamp((p.z - back) / max(0.22 - back, 0.02), 0.0, 1.0));
    float sail = max(abs(p.x - belly) - 0.015, max(max(p.z - 0.24, back - p.z), max(0.95 - p.y, p.y - 3.2)));
    take(d, sail * 0.62, 4.0);
    float jup = clamp((p.y - 0.75) / 2.1, 0.0, 1.0);
    float front = 0.36 + 1.30 * (1.0 - jup);
    belly = 0.26 * sin(3.14159 * jup) * sin(3.14159 * clamp((p.z - 0.34) / max(front - 0.34, 0.02), 0.0, 1.0));
    float jib = max(abs(p.x - belly) - 0.014, max(max(p.z - front, 0.34 - p.z), max(0.75 - p.y, p.y - 2.85)));
    take(d, jib * 0.62, 5.0);
    float wave = 0.05 * sin(p.z * 9.0 + u_view.y * 8.0);
    take(d, max(abs(p.x - wave) - 0.014, max(max(-0.28 - p.z, p.z - 0.26), abs(p.y - 3.42) - 0.09 * clamp((p.z + 0.35) * 2.0, 0.1, 1.0))) * 0.7, 2.0);
    return d;
}
float ground(vec2 p)
{
    float r = length((p - vec2(-1.0, 0.0)) * vec2(0.62, 1.0));
    float h = 3.7 * exp(-r * r * 0.030) - 1.35;
    h += 2.1 * exp(-dot(p - vec2(-7.0, 1.0), p - vec2(-7.0, 1.0)) * 0.09);
    return h + 0.45 * (value2(p * 0.55) - 0.5) + 0.16 * value2(p * 1.7);
}
// 7 ground, 8 white wall, 9 red, 10 roof, 11 lamp, 12 leaves, 13 trunk, 14 dark
float island(vec3 p)
{
    p -= vec3(3.0, 0.0, 21.0);
    float d = length((p - vec3(-1.0, 1.5, 0.0)) * vec3(0.62, 0.9, 1.0)) - 9.5;
    if (d > 0.8) { g_mat = 7.0; return d; }
    float g = ground(p.xz);
    d = (p.y - g) * 0.72;
    g_mat = 7.0;
    // the lighthouse
    vec3 q = p - vec3(6.0, ground(vec2(6.0, -2.6)) - 0.1, -2.6);
    float r = length(q.xz);
    float tower = max(r - 0.70 + q.y * 0.060, abs(q.y - 2.4) - 2.4) * 0.95;
    take(d, tower, fract(q.y * 0.42 + 0.1) < 0.5 ? 9.0 : 8.0);
    take(d, max(r - 0.66, abs(q.y - 4.85) - 0.07), 14.0);
    take(d, max(r - 0.30, abs(q.y - 5.2) - 0.32), 11.0);
    take(d, max(r - 0.50 + (q.y - 5.5) * 0.9, abs(q.y - 5.8) - 0.3) * 0.7, 9.0);
    // the village
    for (int i = 0; i < 7; i++)
    {
        float k = float(i);
        vec2 at = vec2(-4.6 + k * 1.42, -3.2 + 1.9 * hash1(vec2(k, 4.0)));
        float s = 0.42 + 0.16 * hash1(vec2(k, 9.0));
        vec3 h = p - vec3(at.x, ground(at) + s * 0.55, at.y);
        h.xz = turn(0.5 * hash1(vec2(k, 2.0)) - 0.25) * h.xz;
        take(d, box(h, vec3(s, s * 0.8, s * 0.9)), 8.0);
        float roof = max(abs(h.x) * 0.75 + (h.y - s * 0.75) * 0.66 - s * 0.60, max(abs(h.z) - s * 1.05, s * 0.7 - h.y));
        take(d, roof, 10.0);
        take(d, box(h - vec3(s * 0.4, 0.0, -s * 0.9), vec3(s * 0.16, s * 0.2, 0.02)), 11.0);
        take(d, box(h - vec3(-s * 0.35, -s * 0.2, -s * 0.9), vec3(s * 0.16, s * 0.45, 0.02)), 14.0);
    }
    // cypresses and round trees
    for (int i = 0; i < 8; i++)
    {
        float k = float(i);
        vec2 at = vec2(-7.5 + k * 1.75, -1.0 + 2.6 * hash1(vec2(k, 14.0)) - 1.2 * hash1(vec2(k, 6.0)));
        vec3 h = p - vec3(at.x, ground(at), at.y);
        float s = 0.8 + 0.5 * hash1(vec2(k, 19.0));
        take(d, max(length(h.xz) - 0.07, abs(h.y - 0.3) - 0.4), 13.0);
        vec3 e = (h - vec3(0.0, 1.35 * s, 0.0)) / vec3(0.38, 1.15 * s, 0.38);
        if (hash1(vec2(k, 23.0)) > 0.55) e = (h - vec3(0.0, 1.05 * s, 0.0)) / vec3(0.68, 0.62, 0.68);
        take(d, (length(e) - 1.0) * 0.36, 12.0);
    }
    return d;
}
float things(vec3 p)
{
    float d = island(p);
    float m = g_mat;
    float b = boat(p);
    if (b < d) return b;
    g_mat = m;
    return d;
}
vec3 normal(vec3 p, float s)
{
    vec2 e = vec2(s, -s);
    return normalize(e.xyy * things(p + e.xyy) + e.yyx * things(p + e.yyx) + e.yxy * things(p + e.yxy) + e.xxx * things(p + e.xxx));
}
vec3 g_sun;
vec3 g_warm;
vec3 heaven(vec3 d)
{
    float low = 1.0 - clamp(u_sky.x * 2.2, 0.0, 1.0);     // a low sun: evening
    float y = max(d.y, 0.0);
    vec3 c = mix(mix(vec3(0.62, 0.84, 0.95), vec3(1.0, 0.66, 0.36), low), mix(vec3(0.13, 0.42, 0.82), vec3(0.20, 0.22, 0.52), low), pow(y, 0.48));
    float s = max(dot(d, g_sun), 0.0);
    c += g_warm * (0.34 * pow(s, 9.0) + 0.55 * pow(s, 70.0));
    c = mix(c, vec3(1.0, 0.96, 0.80), smoothstep(0.9972, 0.9980, s));
    vec2 q = d.xz / (d.y + 0.16);
    float n = cloudy(q * 1.15 + vec2(u_view.y * 0.05, 0.0));
    float cl = smoothstep(0.50, 0.66, n) * smoothstep(0.0, 0.10, d.y);
    vec3 lit = mix(vec3(1.0), vec3(1.0, 0.80, 0.68), low) * (0.70 + 0.55 * smoothstep(0.75, 0.50, cloudy(q * 1.15 + vec2(u_view.y * 0.05, 0.0) + g_sun.xz * 0.16)));
    c = mix(c, lit, cl * 0.92);
    // far mountains with snow
    float a = atan(d.x, d.z);
    float top = 0.030 + 0.115 * exp(-pow((a + 0.42) * 3.4, 2.0)) + 0.055 * exp(-pow((a - 0.62) * 3.0, 2.0)) + 0.014 * value2(vec2(a * 22.0, 1.0));
    if (d.y < top)
    {
        vec3 m = mix(vec3(0.24, 0.38, 0.58), vec3(0.42, 0.32, 0.50), low);
        m = mix(m, vec3(0.95, 0.96, 1.0), smoothstep(0.098, 0.108, d.y + 0.018 * value2(vec2(a * 60.0, 5.0))));
        c = mix(m, c, 0.16 + 0.30 * smoothstep(0.05, 0.0, d.y));
    }
    return c;
}
float shadow(vec3 p)
{
    float t = 0.12;
    float r = 1.0;
    for (int i = 0; i < 14; i++)
    {
        float h = things(p + g_sun * t);
        r = min(r, 8.0 * h / t);
        t += clamp(h, 0.10, 0.9);
        if (r < 0.02 || t > 7.0) break;
    }
    return clamp(r, 0.0, 1.0);
}

void main()
{
    float t = u_view.y;
    g_boat = vec3(u_sky.z, 0.0, 6.0);
    float hh = sea(g_boat.xz);
    g_boat.y = hh * 0.85 - 0.02;
    float dx = sea(g_boat.xz + vec2(0.6, 0.0)) - sea(g_boat.xz - vec2(0.6, 0.0));
    float dz = sea(g_boat.xz + vec2(0.0, 0.9)) - sea(g_boat.xz - vec2(0.0, 0.9));
    g_heel = turn(0.08 - 0.25 * dz);
    g_pitch = turn(-0.40 * dx);
    g_sun = normalize(vec3(0.55, u_sky.x, 0.75));
    g_warm = mix(vec3(1.0, 0.93, 0.78), vec3(1.0, 0.55, 0.25), 1.0 - clamp(u_sky.x * 2.2, 0.0, 1.0));

    vec2 s = (v_uv * 2.0 - 1.0) * vec2(u_view.x, -1.0);
    vec3 aim = vec3(g_boat.x + 0.4, 1.9, 6.0);
    vec3 o = aim + vec3(sin(u_view.z) * u_view.w, u_sky.w, -cos(u_view.z) * u_view.w);
    o.y = max(o.y, sea(o.xz) + 0.5);
    vec3 look = normalize(aim + vec3(0.0, 0.35, 0.0) - o);
    vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), look));
    vec3 d = normalize(look * 1.75 + right * s.x + cross(look, right) * s.y);

    // things
    float dist = 0.5;
    float hit = 0.0;
    for (int i = 0; i < 90; i++)
    {
        vec3 p = o + d * dist;
        float h = things(p);
        if (h < 0.0012 * dist) { hit = 1.0; break; }
        dist += h * 0.9;
        if (dist > 42.0) break;
    }
    float kind = g_mat;
    if (hit < 0.5) dist = 90.0;
    // the sea: steps, then halves
    float w = 90.0;
    if (d.y < 0.12)
    {
        float a = 0.3;
        float b = 0.3;
        float over = 1.0;
        for (int i = 0; i < 70; i++)
        {
            vec3 p = o + d * b;
            over = p.y - sea(p.xz);
            if (over < 0.0) break;
            a = b;
            b += max(over * 0.55, 0.012 * b);
            if (b > 85.0) break;
        }
        if (over < 0.0)
        {
            for (int i = 0; i < 7; i++)
            {
                float m = 0.5 * (a + b);
                vec3 p = o + d * m;
                if (p.y < sea(p.xz)) b = m;
                else a = m;
            }
            w = b;
        }
    }
    vec3 c = heaven(d);
    if (w < dist && w < 89.0)
    {
        vec3 p = o + d * w;
        float e = 0.02 + w * 0.004;
        vec3 n = normalize(vec3(sea(p.xz - vec2(e, 0.0)) - sea(p.xz + vec2(e, 0.0)), 2.0 * e, sea(p.xz - vec2(0.0, e)) - sea(p.xz + vec2(0.0, e))));
        float f = 0.04 + 0.96 * pow(1.0 - max(dot(n, -d), 0.0), 5.0);
        vec3 r = reflect(d, n);
        r.y = abs(r.y);
        float hi = p.y / max(u_sky.y, 0.1);
        vec3 deep = mix(vec3(0.015, 0.13, 0.27), vec3(0.03, 0.42, 0.50), smoothstep(-0.4, 1.05, hi));
        c = mix(deep * (0.55 + 0.6 * max(dot(n, g_sun), 0.0)), heaven(r) * 0.9, min(f, 0.75));
        c += g_warm * pow(max(dot(r, g_sun), 0.0), 90.0) * 1.3;
        // foam on the crests, round the boat and at the shore
        float froth = value2(p.xz * 3.1 + vec2(t * 0.4, 0.0)) * 0.6 + value2(p.xz * 7.3) * 0.4;
        float foam = smoothstep(0.80, 1.05, hi + 0.45 * (froth - 0.5));
        float wake = 1.0 - smoothstep(0.35, 0.9 + 0.35 * max(g_boat.x - p.x, 0.0), abs(p.z - 6.0));
        foam += wake * smoothstep(1.9, 1.2, p.x - g_boat.x) * smoothstep(-7.0, -1.0, p.x - g_boat.x) * smoothstep(0.42, 0.60, froth);
        foam += smoothstep(1.0, 0.1, island(p) + 0.6 * (froth - 0.5));
        c = mix(c, vec3(0.94, 0.98, 1.0) * (0.75 + 0.3 * max(dot(n, g_sun), 0.0)), clamp(foam, 0.0, 1.0));
        c = mix(c, heaven(normalize(vec3(d.x, 0.012, d.z))), 1.0 - exp(-w * w * 0.0006));
    }
    else if (hit > 0.5)
    {
        vec3 p = o + d * dist;
        vec3 n = normal(p, 0.002 + 0.0006 * dist);
        vec3 a = vec3(0.93, 0.90, 0.84);
        float glow = 0.0;
        if (kind < 1.5) a = vec3(0.10, 0.24, 0.42);
        else if (kind < 2.5) a = vec3(0.90, 0.16, 0.10);
        else if (kind < 3.5) a = vec3(0.50, 0.28, 0.13);
        else if (kind < 4.5) a = vec3(0.98, 0.94, 0.84);
        else if (kind < 5.5) a = vec3(0.95, 0.42, 0.12);
        else if (kind < 6.5) a = vec3(0.86, 0.80, 0.68);
        else if (kind < 7.5)
        {
            float g = value2(p.xz * 2.5);
            a = mix(vec3(0.26, 0.52, 0.16), vec3(0.50, 0.66, 0.20), g);
            a = mix(vec3(0.88, 0.76, 0.50), a, smoothstep(0.55, 0.95, p.y + 0.3 * g));
            a = mix(vec3(0.46, 0.42, 0.40), a, smoothstep(0.55, 0.72, n.y));
        }
        else if (kind < 8.5) a = vec3(0.96, 0.92, 0.84);
        else if (kind < 9.5) a = vec3(0.86, 0.14, 0.10);
        else if (kind < 10.5) a = vec3(0.82, 0.32, 0.14);
        else if (kind < 11.5) { a = vec3(1.0, 0.86, 0.42); glow = 0.8; }
        else if (kind < 12.5) a = mix(vec3(0.07, 0.30, 0.13), vec3(0.20, 0.46, 0.14), value2(p.xy * 3.0));
        else if (kind < 13.5) a = vec3(0.32, 0.20, 0.12);
        else a = vec3(0.20, 0.16, 0.18);
        a *= a;
        float sun = max(dot(n, g_sun), 0.0) * shadow(p + n * 0.03);
        if (kind > 3.5 && kind < 5.5) sun = 0.45 + 0.55 * abs(dot(n, g_sun));      // light shines through a sail
        c = a * (g_warm * 1.75 * sun + vec3(0.42, 0.54, 0.72) * (0.55 + 0.45 * n.y) + vec3(0.16, 0.14, 0.12) * max(-n.z, 0.0));
        c = sqrt(max(c, 0.0)) + a * glow;
        c = mix(c, heaven(normalize(vec3(d.x, 0.03, d.z))), (1.0 - exp(-dist * dist * 0.0006)) * 0.8);
    }
    gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
