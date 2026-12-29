shader_type canvas_item;
render_mode unshaded, blend_add;

// Optional layer. Coordinates and animation are supplied by the host, with no screen reads.
uniform vec2 quad_size = vec2(320.0, 160.0);
uniform float corner_radius = 12.0;
uniform int algorithm : hint_range(0, 44) = 0;
uniform bool economy = false;
uniform vec4 shadow : source_color = vec4(0.20, 0.18, 0.67, 1.0);
uniform vec4 midtone : source_color = vec4(0.09, 0.77, 0.67, 1.0);
uniform vec4 highlight : source_color = vec4(0.75, 1.0, 0.92, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.55;
uniform float pattern_scale : hint_range(0.4, 2.5) = 1.0;
uniform float aspect_correction : hint_range(0.0, 1.0) = 1.0;
uniform float phase = 0.0;
uniform vec4 drive = vec4(0.0);
uniform float spectrum[12];
uniform float spectrum_gain = 1.0;

// Optional stack. The first preset keeps the standalone uniform contract.
// A gradient packs its mode, depth and a unit direction in panel space.
uniform vec4 gradient = vec4(0.0);
// Only materials with overlays need these extra inputs.
#ifdef AETHERGLASS_STACK
uniform int layer_count : hint_range(1, 3) = 1;
uniform float stack_peak = 1.0;

uniform int b_algorithm;
uniform bool b_economy;
uniform vec4 b_shadow : source_color;
uniform vec4 b_midtone : source_color;
uniform vec4 b_highlight : source_color;
uniform float b_intensity;
uniform float b_pattern_scale;
uniform float b_aspect_correction;
uniform float b_phase;
uniform vec4 b_drive;
uniform float b_spectrum[12];
uniform float b_spectrum_gain;
uniform int b_blend;
uniform vec4 b_gradient;

uniform int c_algorithm;
uniform bool c_economy;
uniform vec4 c_shadow : source_color;
uniform vec4 c_midtone : source_color;
uniform vec4 c_highlight : source_color;
uniform float c_intensity;
uniform float c_pattern_scale;
uniform float c_aspect_correction;
uniform float c_phase;
uniform vec4 c_drive;
uniform float c_spectrum[12];
uniform float c_spectrum_gain;
uniform int c_blend;
uniform vec4 c_gradient;
#endif

struct Look {
    vec3 dark;
    vec3 middle;
    vec3 bright;
    vec4 levels;
    float zoom;
    float gain;
    int slot;
};

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float glow(float d, float width) {
    float k = d / width;
    return 1.0 / (1.0 + k * k);
}

vec3 ink(Look look, float shade) {
    vec3 base = mix(look.dark, look.middle, smoothstep(0.0, 0.63, shade));
    return mix(base, look.bright, smoothstep(0.55, 1.0, shade));
}

float seed(vec2 cell) {
    vec2 n = fract((cell + 13.27) * vec2(0.1137, 0.1393));
    n += dot(n, n.yx + 27.61);
    return fract((n.x + n.y) * n.y);
}

float grain(vec2 p) {
    vec2 cell = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = mix(seed(cell), seed(cell + vec2(1.0, 0.0)), f.x);
    float b = mix(seed(cell + vec2(0.0, 1.0)), seed(cell + vec2(1.0)), f.x);
    return mix(a, b, f.y);
}

// A standalone material exposes the full library. Managed panels opt into
// compact groups so a single effect never pays to compile every algorithm.
#ifndef AG_SELECT
#define AG_GROUP_0
#define AG_GROUP_1
#define AG_GROUP_2
#define AG_GROUP_3
#define AG_GROUP_4
#define AG_GROUP_5
#define AG_GROUP_6
#define AG_GROUP_7
#define AG_GROUP_8
#define AG_GROUP_9
#define AG_GROUP_10
#define AG_GROUP_11
#define AG_GROUP_12
#define AG_GROUP_13
#define AG_GROUP_14
#endif

vec2 rotate_xy(vec2 v, float angle) {
    float c = cos(angle);
    float s = sin(angle);
    return vec2(c * v.x - s * v.y, s * v.x + c * v.y);
}

float segment(vec2 p, vec2 a, vec2 b) {
    vec2 d = b - a;
    return length(p - a - d * sat(dot(p - a, d) / max(0.000001, dot(d, d))));
}

float band_sample(Look look, int band) {
#ifdef AETHERGLASS_STACK
    if (look.slot != 0) { return (look.slot == 1 ? b_spectrum[band] : c_spectrum[band]) * look.gain; }
#endif
    return spectrum[band] * look.gain;
}

#ifdef AG_GROUP_0
vec3 aurora(Look look, vec2 q, float t, float e) {
    float x = q.x * look.zoom;
    float fold = sin(2.6 * x - 0.7 * t) + 0.45 * sin(5.6 * x + t);
    float h = q.y - 0.24 * fold - 0.12 * sin(1.5 * x - t) + 0.12 * look.levels.x;
    float veil = h + 0.36 * cos(3.2 * x + 0.61 * t) - 0.18;
    float ray = 0.6 + 0.4 * grain(vec2(53.0 * x + 5.0 * fold + h * 3.0, t * 0.7));
    float curtains = smoothstep(-0.06, 0.1, h) * exp(-max(h, 0.0) * (3.6 - e)) * ray;
    float silk = glow(h, 0.043 + 0.032 * e) + 0.37 * glow(h, 0.24);
    return look.dark * (0.12 + 0.46 * glow(veil, 0.41)) +
        look.middle * (0.95 * curtains + 0.7 * glow(veil, 0.10)) +
        ink(look, 0.68 + 0.23 * sin(x + t * 0.5)) * silk * 0.74;
}

vec3 plasma_field(Look look, vec2 p, float t, float e) {
    vec2 v = p * look.zoom;
    v += 0.35 * vec2(sin(v.y * 3.0 + t), cos(v.x * 2.3 - 0.7 * t));
    float a = sin(3.2 * v.x + t) + cos(3.4 * v.y + 1.3 * t);
    float b = sin(4.0 * length(v + vec2(cos(t), 0.38 * sin(t))) - 1.6 * t);
    float w = 0.5 + 0.5 * sin(a + b + 0.6 * sin(v.x - v.y + t) + e * 1.7);
    return ink(look, w) * (0.22 + 0.73 * w) + look.bright * 0.16 * glow(w - 0.58, 0.035);
}

vec3 liquid(Look look, vec2 p, float t, float e) {
    vec2 a = p + vec2(0.82 * cos(0.69 * t), 0.49 * sin(t));
    vec2 b = p - vec2(0.81 + 0.41 * sin(t), 0.73 * cos(t * 0.6));
    float freq = 14.0 * look.zoom;
    float wave = sin(length(a) * freq - t * 3.3 - 2.0 * look.levels.x) +
        sin(length(b) * freq * 0.85 - t * 2.6) +
        0.62 * sin(freq * length(p + vec2(1.24, -0.66)) * 1.13 - 2.4 * t);
    float caustic = glow(wave - e, 0.18 + 0.15 * look.levels.z);
    return ink(look, 0.28 + 0.21 * wave) * (0.4 + 0.15 * wave) + ink(look, 0.73 + 0.27 * e) * caustic * 0.66;
}
#endif

#ifdef AG_GROUP_1
vec3 circular_spectrum(Look look, vec2 p, float t, float e, float px) {
    float angle = atan(p.y, p.x + 0.00001);
    float r = length(p) / clamp(look.zoom, 0.58, 1.5);
    float index = (angle / TAU + 0.5) * 48.0;
    float bin = abs(floor(index) - 23.5) * 0.5;
    int band = int(clamp(bin, 0.0, 11.0));
    float measured = band_sample(look, band);
    float curve = 0.5 + 0.23 * sin(3.0 * angle + t * 2.7) + 0.18 * sin(7.0 * angle - t * 3.1);
    float level = sat(max(measured, curve * (0.32 + e * 0.83)) + look.levels.w * 0.4);
    float inner = 0.37 + 0.085 * e;
    float tip = inner + 0.075 + 0.41 * level;
    float bar = smoothstep(inner - px, inner + px, r) * (1.0 - smoothstep(tip - px, tip + px, r));
    float segmented = 1.0 - smoothstep(0.26, 0.48, abs(fract(index) - 0.5));
    float arc = glow(r - inner + 0.05, px + 0.005);
    return ink(look, 0.32 + (r - inner) * 1.8) * bar * segmented +
        look.bright * (0.75 * glow(r - tip - 0.04, px + 0.007) * segmented + 0.62 * arc) +
        look.dark * (0.4 * glow(r - inner, 0.28) + 0.10 * glow(p.y, 0.08));
}

vec3 waveform(Look look, vec2 q, float t, float e, float px) {
    float x = q.x * look.zoom;
    float envelope = (1.0 - q.x * q.x) * (0.29 + 0.48 * e);
    vec3 color = look.dark * (0.10 + 0.19 * glow(q.y, 0.4));
    for (int i = 0; i < 3; i++) {
        float n = float(i);
        float wave = sin(x * (6.0 + n) + t * 2.9 + n * 0.95);
        wave += (0.23 + 0.3 * look.levels.y) * sin(15.0 * x - t * 2.0 + n);
        wave += 0.16 * sin(31.0 * x + n + t * 4.1) * (0.65 + look.levels.z);
        float d = q.y - wave * envelope * (1.0 - 0.21 * n);
        float line = glow(d, px * 1.4 + 0.011) + 0.28 * glow(d, 0.08);
        color += ink(look, 0.94 - n * 0.39) * line;
    }
    return color;
}

vec3 starfield(Look look, vec2 p, float t, float e) {
    vec3 color = look.dark * (0.08 + 0.22 * grain(p * 2.1 + vec2(t * 0.18, 0.0)));
    for (int i = 0; i < 3; i++) {
        float z = float(i) * 0.5;
        vec2 grid = p * (7.5 - 5.1 * z) * look.zoom + vec2(-t * (0.17 + z * 0.73), t * 0.12);
        vec2 cell = floor(grid);
        float id = seed(cell + 13.0 * z);
        vec2 local = fract(grid) - (0.2 + 0.6 * vec2(id, seed(cell - 7.0)));
        float sparkle = (0.5 + 0.5 * sin(id * 42.0 + t * (2.0 + id))) * (0.5 + e);
        float star = glow(length(local), 0.014 + 0.016 * sparkle);
        if (i == 2 && id > 0.55) {
            star += 0.8 * (glow(local.x, 0.008) + glow(local.y, 0.008)) * glow(length(local), 0.115);
        }
        color += ink(look, id * 0.6 + 0.38) * (star * (1.1 + sparkle) + glow(length(local), 0.096) * 0.19 * z);
    }
    return color;
}
#endif

#ifdef AG_GROUP_2
vec3 flowing_noise(Look look, vec2 p, float t, float e) {
    vec2 v = p * (1.42 * look.zoom) + vec2(-t * 0.31, t * 0.11);
    float low = grain(v);
    float swirl = grain(vec2(v.y, -v.x) * 1.77 + low * (2.3 + e) + t * 0.21);
    float detail = grain(v * 3.8 + swirl * 2.6);
    float fog = smoothstep(0.19, 0.87, low * 0.42 + swirl * 0.38 + detail * 0.20);
    return ink(look, fog) * fog + look.middle * glow(fog - 0.49, 0.07) * 0.24;
}

vec3 voronoi(Look look, vec2 p, float t, float e) {
    vec2 grid = p * (2.7 * look.zoom);
    vec2 cell = floor(grid);
    vec2 f = fract(grid);
    float first = 5.0;
    float second = 5.0;
    float id = 0.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            vec2 n = vec2(float(x), float(y));
            float k = seed(cell + n);
            vec2 offset = 0.5 + 0.37 * sin(vec2(6.28, 22.9) * k + vec2(t, -0.76 * t) + e);
            vec2 d = n + offset - f;
            float d2 = dot(d, d);
            if (d2 < first) {
                second = first;
                first = d2;
                id = k;
            } else {
                second = min(second, d2);
            }
        }
    }
    float edge = sqrt(second) - sqrt(first);
    return ink(look, id * 0.64) * (0.19 + 0.35 * first) +
        ink(look, 0.82 + 0.18 * id) * (0.61 * glow(edge, 0.037 + 0.037 * e) + 0.23 * glow(edge, 0.17));
}

vec3 radial_pulse(Look look, vec2 p, float t, float e, float px) {
    float r = length(p);
    float ring = fract(r * look.zoom * 1.72 - t * 0.58 - look.levels.w * 0.28);
    float tail = ring * ring * ring * (1.0 - smoothstep(0.90, 1.0, ring));
    float front = glow(ring - 0.88, 0.014 + px) * smoothstep(0.0, 0.12, 1.0 - ring);
    float radius = 1.4 + e;
    vec3 pulse = look.middle * (0.55 * tail + 0.11) + look.bright * front * 0.83;
    return pulse * (1.0 - smoothstep(0.0, radius, r)) +
        ink(look, 0.9) * glow(r, 0.065 + 0.15 * e) + look.dark * 0.30 * tail;
}
#endif

#ifdef AG_GROUP_3
vec3 vortex(Look look, vec2 p, float t, float e) {
    float r = length(p);
    float depth = -log(max(r, 0.01));
    float angle = atan(p.y, p.x + 0.00001);
    float twist = angle + depth * 1.67 + t * 1.3 + e * 0.58;
    float lanes = abs(sin(twist * 5.0));
    float ribs = abs(sin(7.0 * look.zoom * depth + 1.6 * t - 0.68 * sin(twist * 5.0)));
    float stream = glow(lanes, 0.23) + 0.46 * glow(ribs, 0.16);
    float fade = smoothstep(0.07, 0.52, r) * (1.0 - 0.62 * smoothstep(0.73, 2.0, r));
    return ink(look, 0.33 + 0.27 * sin(twist * 3.0) + stream * 0.31) * (stream + 0.13) * fade +
        look.middle * 0.33 * glow(r - 0.20, 0.12);
}

vec3 tessellation(Look look, vec2 p, float t, float e) {
    vec2 uv = vec2(p.x + p.y * 0.57735, p.y * 1.1547) * (3.3 * look.zoom);
    vec2 f = fract(uv);
    float side = step(f.x, f.y);
    vec2 tile = floor(uv) + vec2(0.33 + 0.33 * (1.0 - side), 0.33 + 0.33 * side);
    float id = seed(tile);
    float wave = 0.5 + 0.5 * cos(length(tile) * 0.88 - t * 1.8 + id + e * 2.6);
    float edge = min(min(f.x, f.y), min(1.0 - f.x, 1.0 - f.y));
    edge = min(edge, abs(f.x - f.y));
    float facet = (0.28 + 0.61 * id) * (0.3 + 0.7 * wave);
    return ink(look, 0.72 * wave + id * 0.29) * facet * smoothstep(0.0, 0.045, edge) +
        look.bright * 0.21 * glow(edge, 0.017) * wave;
}

vec3 kaleidoscope(Look look, vec2 p, float t, float e, float px) {
    float a = atan(p.y, p.x + 0.00001) + 0.19 * t;
    float wedge = abs(mod(a + PI / 8.0, PI / 4.0) - PI / 8.0);
    vec2 v = length(p) * vec2(cos(wedge), sin(wedge)) * look.zoom * 0.82;
    v.x = 1.0 - abs(mod(v.x, 2.0) - 1.0);
    float theta = 0.87 + 0.42 * sin(t * 0.74) + 0.45 * e;
    mat2 rot = mat2(vec2(cos(theta), sin(theta)), vec2(-sin(theta), cos(theta)));
    vec3 petals = vec3(0.0);
    for (int i = 0; i < 3; i++) {
        v = rot * (abs(v) * 1.66 - vec2(0.62, 0.24));
        float d = length(v) - 0.36 - 0.04 * sin(t + float(i));
        petals += ink(look, float(i) * 0.43 + 0.1) * (0.76 * glow(d, 0.026 + px) + 0.25 * glow(d, 0.16));
    }
    return petals * (1.0 - 0.41 * smoothstep(0.66, 2.1, length(p)));
}
#endif

#ifdef AG_GROUP_4
// Piecewise-linear, multiscale displacement makes sharp corners at every joint.
float zig(float x, float frame) {
    float k = floor(x);
    return mix(seed(vec2(k, frame)), seed(vec2(k + 1.0, frame)), fract(x)) - 0.5;
}

float bolt(float x, float frame) {
    return 0.63 * zig(x * 5.0, frame) + 0.29 * zig(x * 14.0, frame + 9.0) +
        0.14 * zig(x * 35.0, frame) + 0.064 * zig(x * 79.0, frame + 7.0);
}

vec3 tesla_coil(Look look, vec2 q, float t, float e, float px) {
    float x = q.x * 0.5 + 0.5;
    float step_time = t * 5.1;
    float snap = floor(step_time);
    float u = x * look.zoom;
    float wave = mix(bolt(u, snap), bolt(u, snap + 1.0), smoothstep(0.04, 0.83, fract(step_time)));
    float center = wave * (0.83 + 0.58 * e) + 0.11 * sin(5.0 * x + t * 1.7);
    float y = q.y - center;
    float width = max(0.009, 0.85 * px) + look.levels.w * 0.013;
    float slope = fwidth(y);
    float arc = glow(y, width + 0.36 * slope);
    float aura = glow(y, 0.068 + e * 0.035);
    float branches = 0.0;
    for (int i = 0; i < 5; i++) {
        float n = float(i);
        float start = 0.06 + n * 0.176 + 0.05 * sin(n * 4.0 + t);
        float along = (x - start) * (4.9 + sin(n * 7.0 + t));
        if (along < 0.0 || along > 1.0) { continue; }
        float sign_y = mod(n, 2.0) * 2.0 - 1.0;
        float fork = along * sign_y * (0.39 + 0.44 * e) +
            (0.25 * zig(9.0 * along, n + snap) + 0.16 * zig(23.0 * along, n)) * smoothstep(0.0, 0.24, along);
        float trail = 1.0 - smoothstep(0.46, 1.0, along);
        float branch = mix(y, q.y, 0.77 * smoothstep(0.0, 0.78, along)) - fork;
        float split = branch + sign_y * (along - 0.37) * (0.87 + 0.42 * zig(17.0 * along, n));
        float stroke = width * 0.95 + 0.34 * slope;
        branches += trail * (glow(branch, stroke) + 0.22 * glow(branch, 0.064));
        branches += trail * step(0.37, along) * glow(split, stroke * 0.8) * 0.75;
    }
    return look.dark * (0.09 + 0.55 * glow(q.y - 0.11 * sin(5.0 * x + t * 1.7), 0.38)) +
        look.middle * (aura * 0.83 + branches * 0.63) + look.bright * (arc * 1.44 + branches * 0.79);
}

// Filaments split in a polar field, all sharing the same luminous origin.
vec3 plasma_globe(Look look, vec2 p, vec2 q, float t, float e, float px) {
    float r = length(p);
    float along = length(q);
    float a = atan(p.y, p.x + 0.00001);
    float bend = a + 0.27 * sin(3.0 * r - 1.24 * t + a * 2.0) +
        0.081 * sin(7.0 * r * look.zoom + t + 3.0 * a);
    float paths = bend * 5.0 + t * 0.42 + 0.37 * sin(3.0 * a - t);
    float split = smoothstep(0.26, 1.1, r) * (0.9 + 0.74 * sin(a * 4.0 + t * 1.1));
    float width = 0.055 + (0.024 + px) / (0.13 + r);
    float filament = glow(sin(paths), max(width, 0.41 * fwidth(sin(paths))));
    float fork = glow(sin(paths + split), max(width * 0.68, 0.34 * fwidth(sin(paths + split))));
    float fine = glow(sin(bend * 8.0 - t + 0.7 * sin(r * 4.0 + a)), width * 0.45);
    float flick = 0.68 + 0.32 * cos(4.0 * a + 2.0 * t + e * PI);
    float end = glow(along - 0.94, 0.16);
    float rays = (filament + 0.58 * fork + 0.33 * fine) * flick;
    float core = 0.10 + e * 0.046;
    vec3 haze = look.dark * (0.08 + 0.32 * glow(r, 0.72) + 0.23 * end);
    rays *= smoothstep(core * 0.86, core * 1.56, r);
    return haze + ink(look, 0.51 + 0.37 * end) * rays * (0.99 + 0.34 * e) +
        look.bright * (1.04 * glow(r, core * 0.46) + 0.56 * glow(r - core, 0.019)) +
        look.middle * (0.42 * glow(r, 0.28) + 0.13 * rays);
}

vec3 lava_lamp(Look look, vec2 q, float aspect, float t, float e) {
    float pool = q.y + 0.07 * sin(5.5 * q.x + t) + 0.045 * sin(8.0 * q.x - t);
    float field = 0.055 / (0.045 + (pool - 1.11) * (pool - 1.11));
    field += 0.036 / (0.03 + (pool + 1.17) * (pool + 1.17));
    for (int i = 0; i < 9; i++) {
        float n = float(i);
        float k = fract(n * 0.61803);
        float age = fract(0.069 * t * (0.79 + k * 0.65) + k * 1.77 + 0.12);
        float lift = 1.48 - age * 2.96;
        float sway = 0.16 * sin(t * 0.59 + n * 3.47) + 0.067 * sin(t + k * TAU);
        vec2 d = q - vec2(-0.88 + 1.76 * fract(0.37 * n + 0.08) + sway, lift);
        d.x *= aspect;
        d.y *= 0.89 + 0.17 * sin(t + n);
        float radius = (0.145 + 0.122 * k + 0.035 * e) * sqrt(look.zoom);
        float growth = smoothstep(0.0, 0.17, min(age, 1.0 - age));
        field += growth * radius * radius / (dot(d, d) + 0.011);
    }
    float wax = smoothstep(0.75, 1.06, field);
    float warmth = 0.54 + 0.25 * sin(q.x * 2.7 + t * 0.5) + 0.24 * q.y + 0.14 * e;
    return look.dark * (0.11 + 0.29 * glow(field - 0.90, 0.53)) +
        ink(look, warmth) * wax * 0.95 + look.bright * (0.24 * glow(field - 1.09, 0.14) + 0.13 * wax);
}
#endif

#ifdef AG_GROUP_5
// Twelve frequency bins with a stepped peak indicator and a synthetic idle rhythm.
vec3 equalizer(Look look, vec2 q, float t, float e, float px) {
    float lane = (q.x * 0.5 + 0.5) * 12.0;
    float i = floor(lane);
    float y = 0.48 - 0.5 * q.y;
    float motion = 0.42 + 0.19 * sin(i * 1.42 + t * 2.9) + 0.21 * sin(i * 0.7 - t * 4.2);
    float level = max(band_sample(look, int(clamp(i, 0.0, 11.0))), motion * (0.41 + 0.62 * e));
    float height = clamp(0.08 + 0.81 * level + 0.14 * e, 0.1, 0.9);
    float rows = floor(11.0 * look.zoom) + 1.0;
    float peak = floor(height * rows) / rows;
    float inside = smoothstep(0.03, 0.14, 0.5 - abs(fract(lane) - 0.5));
    float bars = (1.0 - smoothstep(peak, peak + px, y)) * step(0.0, y);
    float led = smoothstep(0.0, 0.16, fract(y * rows)) * (1.0 - smoothstep(0.79, 1.0, fract(y * rows)));
    return inside * (ink(look, y + 0.17) * bars * (0.32 + 0.68 * led) +
        look.bright * glow(y - peak - 0.041, 0.008 + 0.25 * px) +
        look.dark * (0.14 + 0.28 * glow(y - peak, 0.15)));
}

vec3 pulse_trace(Look look, vec2 q, float t, float e, float px) {
    float u = (q.x + 1.0) * look.zoom;
    float x = fract(u) - 0.5;
    float y = 0.26 * glow(x + 0.09, 0.034) - glow(x + 0.025, 0.022) +
        0.55 * glow(x - 0.04, 0.028) - 0.23 * glow(x - 0.2, 0.061) - 0.1 * glow(x + 0.26, 0.042);
    float age = fract(t * 0.49 - u * 0.5);
    float d = q.y - y * (0.43 + 0.61 * e + 0.05 * sin(t));
    float beam = (0.46 + 0.83 * exp(-age * 4.0)) *
        (glow(d, 0.009 + px + 0.32 * fwidth(d)) + 0.23 * glow(d, 0.099));
    vec2 grid = abs(fract(q * vec2(12.0, 5.0) + 0.5) - 0.5);
    return look.dark * (0.14 + 0.21 * glow(min(grid.x, grid.y), 0.034)) + look.middle * beam +
        look.bright * (0.43 * beam + glow(length(vec2(d, age * 5.0)), 0.091));
}

// Invert the horizontal oscillator to trace both halves of a 2:3 Lissajous figure.
vec3 vectorscope(Look look, vec2 p, float t, float e, float px) {
    vec2 v = rotate_xy(p, 0.22 * sin(t)) / sqrt(look.zoom);
    v.x /= 1.14 + 0.21 * e;
    v.y /= 0.51 + 0.31 * e;
    float angle = asin(clamp(v.x, -1.0, 1.0)) * 0.5;
    float a = sin(angle * 3.0 + t);
    float b = sin((0.5 * PI - angle) * 3.0 + t);
    float d = min(abs(abs(v.y) - abs(a)), abs(abs(v.y) - abs(b)));
    float dist = length(vec2(max(abs(v.x) - 1.0, 0.0), d));
    float wire = glow(dist, px + 0.015 + 0.32 * fwidth(dist));
    vec2 cursor = vec2(sin(2.0 * t), sin(4.0 * t));
    return ink(look, 0.62 + 0.32 * v.x) * (wire + 0.28 * glow(dist, 0.12)) +
        look.bright * glow(length(v - cursor), 0.059) + look.dark * 0.23 * glow(dist, 0.33);
}
#endif

#ifdef AG_GROUP_6
vec3 radar(Look look, vec2 p, float t, float e, float px) {
    float r = length(p) / sqrt(look.zoom);
    float heading = t * 1.51;
    float angle = atan(p.y, p.x + 0.00001);
    float sweep = mod(heading - angle, TAU);
    float dial = glow(fract(r * 3.3 + 0.5) - 0.5, 0.013 + px) + glow(min(abs(p.x), abs(p.y)), px);
    float blips = 0.0;
    for (int i = 0; i < 6; i++) {
        float a = float(i) * 2.4 + 0.17 * sin(t + float(i));
        vec2 target = vec2(cos(a), sin(a)) * (0.15 + 0.61 * fract(float(i) * 0.76 + 0.38));
        float d = length(p / sqrt(look.zoom) - target);
        float age = mod(heading - a, TAU);
        blips += (0.24 + exp(-0.63 * age)) * (glow(d, 0.025 + 0.034 * e) + glow(d - age * 0.11, px) * exp(-age));
    }
    float field = 1.0 - smoothstep(0.9, 0.95, r);
    return look.dark * (0.13 + dial * 0.29) + look.middle * (0.36 * glow(r - 0.91, 0.009 + px) +
        field * (0.39 * exp(-1.4 * sweep) + 0.68 * glow(sweep * r, 0.012 + px))) + look.bright * blips;
}

// Original dot-matrix glyphs. A head and a fading tail fall at independent rates.
vec3 data_rain(Look look, vec2 p, float t, float e) {
    vec2 v = p * vec2(6.8, 4.4) * look.zoom;
    float id = seed(vec2(floor(v.x), 2.0));
    v.y -= t * (1.82 + 2.5 * id) + id * 19.0;
    float row = floor(v.y);
    float age = mod(-row, 11.0);
    vec2 dot_xy = fract(v) * vec2(6.0, 8.0);
    vec2 pixel = floor(dot_xy);
    float bits = seed(pixel + vec2(13.0 * id, row + floor(t * 1.4)));
    float glyph = step(0.48, bits) * step(pixel.x, 3.0) * step(pixel.y, 5.0);
    glyph *= 0.64 + 0.36 * glow(length(fract(dot_xy) - 0.5), 0.39);
    float trail = exp(-age * (0.44 - 0.19 * e));
    return look.dark * (0.12 + 0.21 * trail) + ink(look, 0.45 + 0.62 * trail) *
        trail * (1.67 * glyph + 0.23 * glow(fract(v.x) - 0.36, 0.29));
}

vec3 circuit_board(Look look, vec2 p, float t, float e, float px) {
    vec2 v = p * look.zoom * 2.1;
    float lane = floor(v.y);
    float id = seed(vec2(lane, 6.0));
    float x = v.x * (id > 0.5 ? 1.0 : -1.0) + 5.0 * id;
    float u = mod(x, 3.2);
    float y = fract(v.y) - 0.5;
    float bend = clamp(u - 0.48, 0.0, 0.54) - clamp(u - 2.14, 0.0, 0.54) - 0.27;
    float d = y - bend;
    float pins = length(vec2(min(3.2 - u, u), d));
    float power = fract((x - t * (0.76 + id)) / 3.2);
    float charge = smoothstep(0.58, 1.0, power) * (0.4 + e);
    float wire = glow(d, 0.028 + px) + 0.47 * glow(d + 0.126, 0.019 + px);
    return look.dark * (0.17 + 0.27 * glow(d, 0.27)) +
        look.middle * (0.52 * wire + 0.78 * glow(pins - 0.122, 0.031)) +
        look.bright * (charge * (wire + 0.28 * glow(d, 0.2)) + glow(pins, 0.039));
}
#endif

#ifdef AG_GROUP_7
vec3 light_chase(Look look, vec2 q, float t, float e, float px) {
    float x = (q.x + 0.33 * abs(q.y)) * look.zoom * 4.3 - t * 1.85;
    float edge = fract(x) - 0.5;
    float speed_line = 0.53 + 0.47 * cos(floor(x) * 1.12 + e * 3.0);
    float fill = smoothstep(0.22, 0.31, edge + 0.5) * (1.0 - smoothstep(0.71, 0.78, edge + 0.5));
    float fade = 1.0 - smoothstep(0.27 + 0.28 * e, 1.02, abs(q.y));
    return fade * (ink(look, speed_line * 0.76) * fill + look.dark * 0.21 +
        look.bright * glow(edge - 0.19, 0.034 + px) * (0.37 + 0.59 * speed_line));
}

vec3 hex_shield(Look look, vec2 p, float t, float e, float px) {
    vec2 grid = p * (2.28 * look.zoom);
    vec2 spacing = vec2(1.73205, 1.0);
    vec2 a = mod(grid, spacing) - spacing * 0.5;
    vec2 b = mod(grid + spacing * 0.5, spacing) - spacing * 0.5;
    vec2 cell = dot(a, a) < dot(b, b) ? a : b;
    vec2 center = grid - cell;
    vec2 ab = abs(cell);
    float d = max(dot(ab, vec2(0.866025, 0.5)), ab.y);
    float pulse = 0.5 + 0.5 * cos(length(center) * 1.7 - t * 3.1 - 2.0 * e);
    float bevel = smoothstep(0.35, 0.47, d) * (1.0 - smoothstep(0.47, 0.5, d));
    return look.dark * (0.19 + 0.35 * pulse) + look.middle * (0.17 + 0.73 * pulse) *
        (bevel + 0.43 * glow(d - 0.39, 0.065)) + look.bright *
        ((0.18 + 0.42 * pulse) * glow(d - 0.46, px + 0.011) + 0.57 * glow(d, 0.055) * pulse);
}

vec3 twin_helix(Look look, vec2 q, float t, float e, float px) {
    float x = q.x * look.zoom;
    float phase_at_x = x * 5.9 - t * 1.84;
    float y = q.y + 0.12 * sin(x * 3.7 + t);
    float twist = sin(phase_at_x) * (0.44 + 0.22 * e);
    float z = 0.5 + 0.5 * cos(phase_at_x);
    float rungs = glow(fract(x * 13.0 - t * 0.54) - 0.5, 0.055 + 0.72 * px);
    float dist = abs(y) - abs(twist);
    float strand_a = glow(y - twist, 0.021 + px + 0.013 * z);
    float strand_b = glow(y + twist, 0.034 + px - 0.013 * z);
    return look.dark * (0.12 + 0.46 * glow(dist, 0.17)) +
        look.middle * (strand_a * (0.65 + z) + rungs * (1.0 - smoothstep(-0.025, 0.01, dist)) * 0.68) +
        look.bright * (strand_b * (1.28 - z) + 0.47 * rungs * glow(dist, 0.068));
}
#endif

#ifdef AG_GROUP_8
vec3 orrery(Look look, vec2 p, float t, float e, float px) {
    vec2 v = p / sqrt(look.zoom);
    float sun = length(v);
    vec3 color = look.bright * (glow(sun, 0.096 + 0.075 * e) + 0.23 * glow(sun, 0.38));
    for (int i = 0; i < 4; i++) {
        float n = float(i);
        vec2 u = rotate_xy(v, 0.52 - n * 0.37 + 0.08 * sin(t * 0.5));
        float a = t * (1.93 - n * 0.45) + n * 4.03 + 0.36 * e;
        vec2 orbit = vec2(0.44 + 0.32 * n, 0.19 + 0.12 * n);
        float ring = length(u / orbit) - 1.0;
        float d = length(u - orbit * vec2(cos(a), sin(a)));
        float scale = 0.042 + 0.018 * n;
        color += look.dark * 0.33 * glow(ring, 0.16) + look.middle * glow(ring * orbit.y, px * 0.67 + 0.006) * 0.58;
        color += ink(look, 0.57 + 0.13 * n) * (0.86 * (1.0 - smoothstep(scale - px, scale + px, d)) + 0.35 * glow(d, scale * 2.0));
    }
    return color;
}

// The gear centers, pitch circles, tooth counts and counter-rotation are linked.
vec3 clockwork(Look look, vec2 p, float t, float e, float px) {
    vec2 v = p * look.zoom;
    float shaft = t * 0.58 + 0.46 * e;
    vec3 color = 0.10 * look.dark;
    for (int i = 0; i < 3; i++) {
        vec2 center = i == 0 ? vec2(0.0) : (i == 1 ? vec2(0.94, -0.31) : vec2(-0.94, 0.31));
        float radius = i == 0 ? 0.594 : 0.396;
        float teeth = i == 0 ? 18.0 : 12.0;
        vec2 u = v - center;
        float angle = atan(u.y, u.x + 0.00001);
        float a = angle + (i == 0 ? -shaft : shaft * 1.5 + 0.01);
        float r = length(u);
        float tooth = smoothstep(-0.33, 0.33, cos(a * teeth));
        float edge = r - radius + 0.05 - tooth * 0.10;
        float spoke = abs(sin(a * 3.0)) * r;
        float d = min(max(edge, min(radius * 0.66 - r, spoke - 0.034)), r - 0.14);
        d = max(d, 0.061 - r);
        float light = 0.51 + 0.24 * cos(angle + 0.5) + 0.19 * e;
        color += ink(look, light) * (1.0 - smoothstep(-px, px, d)) * 0.85 +
            look.bright * (0.45 * glow(d, px + 0.007) + 0.21 * glow(edge, 0.085));
    }
    return color;
}

vec3 moire(Look look, vec2 p, float t, float e, float px) {
    vec2 d = vec2(0.52 * cos(t * 0.7), 0.30 * sin(t)) + vec2(0.17, 0.09 * e);
    float freq = min(58.0 * look.zoom, 2.6 / px);
    float a = 0.5 + 0.5 * cos(length(p - d) * freq - t * 0.4);
    float b = 0.5 + 0.5 * cos(length(p + d) * freq + t * 1.25 + 4.0 * e);
    return ink(look, 0.27 + 0.66 * a * b) * (0.18 + a * b) + look.middle * 0.31 * abs(a - b);
}
#endif

#ifdef AG_GROUP_9
vec3 neon_horizon(Look look, vec2 p, float t, float e, float px) {
    float y = p.y + 0.03;
    float radius = 0.48 * sqrt(look.zoom) + 0.1 * e;
    float sun = length(p + vec2(0.0, 0.25)) - radius;
    float stripes = smoothstep(-0.15, 0.11, sin(47.0 * y - 1.3 * t) - 1.1 - 3.9 * y);
    vec3 sky = look.dark * (0.13 + 0.52 * glow(y, 0.54)) + look.middle * 0.39 * glow(sun, 0.26);
    if (y < 0.0) {
        return sky + ink(look, 0.43 - y) * (1.0 - smoothstep(-px, px, sun)) * (1.0 - stripes);
    }
    float depth = 1.0 / (0.14 + y);
    vec2 uv = vec2(2.7 * p.x, 2.1) * depth * look.zoom + vec2(0.0, t * 1.9);
    vec2 grid = abs(fract(uv + 0.5) - 0.5);
    float lines = max(glow(grid.x, 0.019 + px * depth), glow(grid.y, 0.021 + px * depth));
    return look.dark * (0.19 + 0.92 * lines) + look.middle * (0.69 * glow(y, 0.107) + 0.51 * lines) +
        look.bright * (0.81 * glow(y, 0.012 + px) + 0.33 * glow(p.x, 0.4) * lines);
}

vec3 laser_fan(Look look, vec2 p, float t, float e, float px) {
    vec3 color = look.dark * (0.12 + 0.22 * grain(p * 2.3 - t * 0.24));
    for (int i = 0; i < 2; i++) {
        float side = i == 0 ? 1.0 : -1.0;
        vec2 v = vec2(p.x * side + 1.11, 0.82 - p.y);
        float angle = atan(v.x, v.y + 0.00001) - 0.53 - 0.23 * sin(t * 1.75 + 0.46 * side);
        float r = length(v);
        float spread = 0.41 + 0.35 * e;
        float ray = sin(angle * 20.0 * look.zoom + side * t);
        float cone = (1.0 - smoothstep(0.24, spread, abs(angle))) / (1.0 + 0.72 * r);
        color += ink(look, 0.62 + side * 0.29) * cone * (0.34 + 1.31 * glow(ray, 0.111 + px * 3.0)) +
            look.bright * glow(r, 0.058);
    }
    return color;
}

vec3 iris_shutter(Look look, vec2 p, float t, float e, float px) {
    float opening = (0.22 + 0.26 * e + 0.076 * sin(2.0 * t)) * sqrt(look.zoom);
    float r = length(p);
    float a = atan(p.y, p.x + 0.00001) + t * 0.24;
    float sides = 9.0;
    float wedge = TAU / sides;
    float turn = acos(clamp(opening / max(r, 0.0001), 0.0, 1.0));
    float blade = fract((a + turn) / wedge);
    float edge = r * cos(mod(a + wedge * 0.5, wedge) - wedge * 0.5) - opening;
    float aperture = smoothstep(-px, px, edge);
    float fall = 1.0 - smoothstep(0.78, 1.37, r);
    vec3 metal = ink(look, 0.18 + 0.48 * blade + 0.14 * sin(a)) * (0.32 + 0.47 * blade);
    return fall * (aperture * (metal + look.bright * glow(blade - 0.96, 0.029) * 0.39) +
        look.bright * glow(edge, 0.022 + px) + look.middle * 0.43 * glow(edge, 0.18));
}
#endif

#ifdef AG_GROUP_10
vec3 comet_trails(Look look, vec2 p, float t, float e, float px) {
    vec2 v = rotate_xy(p, 0.53) * look.zoom;
    vec3 color = look.dark * (0.10 + 0.28 * grain(v + t * 0.08));
    for (int i = 0; i < 2; i++) {
        float n = float(i);
        vec2 grid = v * (2.1 - 0.82 * n);
        float lane = floor(grid.y);
        float id = seed(vec2(lane, n));
        float x = mod(grid.x + t * (1.53 + 0.96 * id) + id * 9.0, 5.0) - 0.5;
        float y = fract(grid.y) - 0.17 - 0.64 * id;
        float age = max(0.0, x) / (0.72 + 0.44 * e);
        float trail = exp(-2.1 * age) * smoothstep(-0.08, 0.015, x);
        float tail = glow(y, 0.016 + 0.065 * age + px) * trail;
        float star = glow(length(vec2(x, y)), 0.024 + px + 0.029 * e);
        color += ink(look, 0.36 + 0.49 * id) * (tail + 0.44 * glow(y, 0.14) * trail) + look.bright * star * 1.48;
    }
    return color;
}

vec3 solar_corona(Look look, vec2 p, float t, float e, float px) {
    float r = length(p) / sqrt(look.zoom);
    vec2 ray = p / max(length(p), 0.0001);
    float outer = r - 0.53;
    float tongues = grain(ray * 7.6 + t * 0.53 - 1.4 * outer);
    float filament = grain(ray * 31.0 + 1.94 * tongues + t * 0.64);
    float heat = 0.44 * tongues + 0.56 * filament;
    float width = 0.044 + (0.27 + 0.26 * e) * heat * heat;
    float tail = exp(-max(0.0, outer) / width);
    float bead = glow(length(ray - vec2(cos(t * 0.56), sin(t * 0.56))), 0.19);
    return smoothstep(-0.06, 0.006, outer) * ink(look, 0.37 + 0.53 * heat) * tail * (0.51 + 1.13 * heat) +
        look.bright * glow(outer, px + 0.014 + 0.061 * bead) + look.dark * 0.18 * glow(outer, 0.57);
}

vec3 ringworld(Look look, vec2 p, float t, float e, float px) {
    vec2 v = rotate_xy(p, 0.28 + 0.082 * sin(t * 0.57)) / sqrt(look.zoom);
    float r = length(v);
    float globe = 1.0 - smoothstep(0.61 - px, 0.61 + px, r);
    float z = sqrt(max(0.0, 0.61 * 0.61 - r * r));
    float day = sat(dot(vec3(v, z), vec3(-0.84, -0.54, 0.79)) + 0.38);
    float storm = grain(vec2(v.x * 2.1 - t * 0.54, v.y * 7.3));
    float belt = 0.53 + 0.18 * sin(33.0 * v.y + storm * 1.7) + 0.27 * storm;
    vec3 planet = ink(look, belt) * (0.17 + 0.89 * day) + look.bright * 0.55 * glow(z, 0.11);
    float orbit = length(vec2(v.x, v.y * (3.9 - 0.83 * e)));
    float rings = smoothstep(0.71, 0.79, orbit) * (1.0 - smoothstep(1.22, 1.29, orbit));
    rings *= (0.65 + 0.23 * sin(orbit * 84.0 - 0.7 * t)) * (1.0 - glow(orbit - 1.08, 0.029));
    vec3 halo = look.dark * (0.11 + 0.38 * glow(r - 0.61, 0.39));
    return mix(halo, planet, globe) + ink(look, 0.91 - 0.18 * v.x) * rings * (v.y > 0.0 ? 1.0 : 1.0 - globe);
}
#endif

#ifdef AG_GROUP_11
vec3 flame(Look look, vec2 q, float t, float e) {
    float rise = 0.5 - 0.5 * q.y;
    vec2 v = vec2(q.x * 6.7 * look.zoom, q.y * 1.66 + t * 2.36);
    float billow = grain(v * vec2(0.52, 1.13) + t * 0.23) - 0.5;
    v.x += rise * (2.35 * billow + 0.44 * sin(q.y * 4.4 + t * 2.3));
    float curl = grain(v * vec2(0.68, 2.32) - vec2(0.0, 0.67 * t));
    v.x += (curl - 0.5) * 1.36;
    float plumes = grain(v) + 0.27 * grain(v * 2.5 + curl) + 0.14 * grain(v * 4.7);
    float heat = 0.66 * plumes + 0.62 * q.y + 0.34 * e - 0.29;
    float edge = smoothstep(-0.062, 0.1, heat);
    return ink(look, heat * 1.21) * edge + look.dark * 0.34 * glow(heat, 0.16) +
        look.middle * 0.33 * glow(heat - 0.13, 0.053) + look.bright * 0.26 * glow(heat - 0.67, 0.09);
}

// Rolling crests with distinct parallax, whitecaps and streaks of reflected light.
vec3 surf(Look look, vec2 q, float t, float e, float px) {
    vec3 color = look.dark * (0.19 + 0.24 * glow(q.y + 0.18, 0.39));
    for (int i = 0; i < 4; i++) {
        float n = float(i);
        float a = (q.x * 8.4 * look.zoom + 2.95 * n - t * (1.6 + 0.53 * n)) / (1.0 + 0.22 * n);
        float height = (0.62 + 0.62 * e) * (0.071 + 0.024 * n);
        float d = q.y + 0.43 - 0.31 * n + height * (sin(a + 0.74 * sin(a)) + 0.54 * sin(a * 2.0 - t * 0.64));
        float spray = grain(vec2(5.7 * a, 17.3 * d - t * 0.59));
        float foam = glow(d + 0.034 * spray, 0.006 + px + 0.028 * pow(spray, 2.0));
        vec3 sea = ink(look, 0.27 + 0.48 * exp(-4.7 * max(0.0, d))) * (0.81 - 0.08 * n);
        color = mix(color, sea, smoothstep(-px, px, d)) +
            look.bright * (0.87 * foam + 0.19 * glow(d - 0.08, px + 0.019) * spray);
    }
    return color;
}

vec3 rain(Look look, vec2 p, float t, float e) {
    vec3 color = look.dark * (0.09 + 0.33 * grain(p + t * 0.09));
    for (int i = 0; i < 2; i++) {
        vec2 v = p * look.zoom * (2.0 + float(i) * 1.9);
        float id = seed(vec2(floor(v.x), float(i)));
        float time = t * (0.48 + 0.39 * id);
        float y = mod(v.y - time - 0.29 * sin(time * 2.83) + id * 7.4, 3.8) - 2.77;
        float x = fract(v.x) - 0.22 - 0.59 * id + 0.041 * sin(v.y * 3.0 + 11.0 * id);
        vec2 d = vec2(x, y * 0.82);
        float radius = (0.071 + 0.084 * id + 0.053 * e) * (1.0 + 0.23 * sin(time * 2.83));
        float drop = length(d) - radius;
        float trail = smoothstep(-2.5, -0.52, y) * (1.0 - smoothstep(-0.11, 0.001, y));
        float bead = length(vec2(x, fract(3.7 * y + id) * 0.3 - 0.15));
        color += look.middle * (0.53 * glow(drop, 0.024) + 0.17 * glow(x, 0.06) * trail) +
            look.bright * (glow(length(d + radius * vec2(0.41, 0.44)), radius * 0.33) +
            0.69 * glow(drop, 0.017) * smoothstep(0.0, radius, d.y) + 0.59 * glow(bead, 0.029) * trail);
    }
    return color;
}
#endif

#ifdef AG_GROUP_12
vec3 ice_crystal(Look look, vec2 p, float t, float e, float px) {
    float a = atan(p.y, p.x + 0.00001) - 0.27 * t;
    float angle = abs(mod(a + PI / 6.0, PI / 3.0) - PI / 6.0);
    vec2 v = length(p) * vec2(cos(angle), sin(angle)) / sqrt(look.zoom);
    float d = segment(v, vec2(0.0), vec2(0.86 + 0.09 * e, 0.0));
    for (int i = 0; i < 4; i++) {
        float n = float(i);
        vec2 base = vec2(0.15 + n * 0.18, 0.0);
        vec2 tip = base + vec2(0.62, 0.78) * (0.15 + 0.11 * sin(n + e) + 0.11 * e);
        d = min(d, segment(v, base, tip));
        d = min(d, segment(v, mix(base, tip, 0.63), mix(base, tip, 0.63) + vec2(0.096, 0.0)));
    }
    float glint = glow(fract(length(v) - 0.44 * t) - 0.5, 0.14);
    return look.dark * 0.49 * glow(length(v), 0.76) + look.middle * 0.72 * glow(d, 0.069) +
        look.bright * glow(d, 0.009 + px) * (0.64 + 0.67 * glint);
}

vec3 dunes(Look look, vec2 q, float t, float e, float px) {
    vec3 color = look.dark * (0.16 + 0.21 * (q.y + 1.0));
    for (int i = 0; i < 5; i++) {
        float n = float(i);
        float x = q.x * look.zoom * (3.31 - 0.42 * n) + 1.82 * n + t * (0.17 + 0.08 * n);
        float ridge = 0.19 * cos(x) + 0.09 * sin(2.3 * x);
        float d = q.y + 0.49 - 0.33 * n - (0.77 + 0.76 * e) * ridge;
        float sun = smoothstep(-0.58, 0.87, sin(x) - 0.49 * cos(x * 2.3));
        float ripples = cos(d * 73.0 + 4.9 * x - 1.9 * t);
        float shade = (0.26 + 0.61 * sun + 0.05 * ripples) * (1.0 - 0.44 * sat(d * 2.4));
        color = mix(color, ink(look, shade) * (0.86 - 0.073 * n), smoothstep(-px, px, d));
        color += look.bright * glow(d, 0.013 + 0.32 * px) * (0.11 + 0.37 * sun);
    }
    return color;
}

vec3 contours(Look look, vec2 p, float t, float e) {
    vec2 v = p * look.zoom + vec2(0.17 * t, 0.31 * sin(t * 0.6));
    float altitude = 0.71 * grain(v) + 0.29 * grain(v * 2.27 + t * 0.16);
    float level = altitude * 11.0 - t * 0.33 + e * 1.7;
    float distance_to_line = abs(fract(level + 0.5) - 0.5);
    float major = 1.0 - step(0.5, mod(floor(level + 0.5), 4.0));
    float line_width = 0.017 + 0.043 * major + min(0.18, 0.41 * fwidth(level));
    float lines = glow(distance_to_line, line_width);
    return ink(look, altitude) * (0.17 + 0.63 * lines) + look.bright * (0.69 * major * lines) +
        look.dark * 0.16 * fract(level / 4.0);
}
#endif

#ifdef AG_GROUP_13
vec3 wild_grass(Look look, vec2 q, float t, float e, float px) {
    vec3 color = look.dark * (0.13 + 0.24 * grain(q * 2.1 + t * 0.1));
    float h = 0.5 - 0.5 * q.y;
    for (int i = 0; i < 4; i++) {
        float n = float(i);
        float wind = (1.37 + 2.9 * e) * (0.41 + sin(t * 1.81 + 2.3 * q.x + n * 0.39));
        float x = q.x * look.zoom * (23.0 - 3.0 * n) + h * h * wind + n * 5.47;
        float id = seed(vec2(floor(x), n));
        float tip = (0.49 + 0.37 * id) - 0.097 * n;
        float width = 0.024 + 0.23 * sat(1.0 - h / tip);
        float d = fract(x) - 0.19 - 0.63 * id;
        float blade = (1.0 - smoothstep(width * 0.36, width + 0.038, abs(d))) * (1.0 - smoothstep(tip - px, tip + px, h));
        color = mix(color, ink(look, 0.19 + 0.71 * h + 0.16 * id) * (0.96 - 0.12 * n), blade);
        float spark = glow(length(vec2(d * 0.12, h - tip)), 0.009 + px * 0.38);
        color += look.bright * spark * (0.5 + 0.5 * sin(23.0 * id + t * 2.3)) * step(0.62, id);
    }
    return color;
}

vec3 blossom(Look look, vec2 p, float t, float e, float px) {
    float r = length(p) / sqrt(look.zoom);
    float angle = atan(p.y, p.x + 0.00001);
    vec3 color = look.dark * 0.29 * glow(r, 0.86);
    for (int i = 0; i < 3; i++) {
        float n = float(i);
        float step_a = TAU / (11.0 - 2.0 * n);
        float a = mod(angle + 0.33 * n + t * (0.16 - 0.084 * n), step_a) - step_a * 0.5;
        float reach = (0.85 + 0.094 * sin(t + n) + 0.18 * e) * (1.0 - n * 0.24);
        vec2 petal = vec2(r * cos(a) / reach - 0.52, r * sin(a) * (1.84 + 0.33 * n));
        float d = length(petal) - 0.48;
        float vein = glow(petal.y, 0.021 + px);
        float shade = 0.37 + 0.49 * petal.x + 0.097 * n + 0.13 * vein;
        color = mix(color, ink(look, shade) * 0.86, 1.0 - smoothstep(-px, px, d));
        color += look.bright * 0.49 * glow(d, 0.019 + px);
    }
    return color + look.bright * glow(r, 0.093 + 0.032 * e);
}

vec3 peacock(Look look, vec2 p, float t, float e) {
    vec2 v = p * vec2(1.89, 1.42) * look.zoom;
    v.x += 0.12 * sin(v.y * 2.0 - t);
    v.y += t * 0.29;
    vec3 color = vec3(0.0);
    for (int i = 0; i < 2; i++) {
        float row = floor(v.y) + float(i);
        vec2 f = vec2(fract(v.x + 0.5 * row) - 0.5, v.y - row);
        float arch = length(f * vec2(1.85, 1.32));
        float eye = length((f + vec2(0.0, 0.31)) * vec2(1.84, 1.23));
        float barb = 0.5 + 0.5 * sin(abs(f.x) * 56.0 - f.y * 26.0 + t);
        vec3 plume = ink(look, 0.26 + 0.19 * barb + 0.27 * arch) * 0.69;
        plume += look.bright * 0.67 * glow(eye - 0.26 - 0.075 * e, 0.041) + look.middle * 0.44 * glow(arch - 0.93, 0.046);
        color = mix(color, mix(look.dark * 0.46, plume, smoothstep(0.09, 0.21, eye)), 1.0 - smoothstep(0.94, 1.03, arch));
    }
    return color;
}
#endif

#ifdef AG_GROUP_14
vec3 nautilus(Look look, vec2 p, float t, float e, float px) {
    vec2 v = p / sqrt(look.zoom);
    float r = max(length(v), 0.0001);
    float a = atan(v.y, v.x + 0.00001) + t * 0.39;
    // Log-polar coordinates unwrap a growing shell into a strip of curved chambers.
    float along = log(r) * 1.08;
    float across = fract(along - a / TAU);
    float band = min(across, 1.0 - across);
    float ribs = fract((along - across) * 16.0 + 1.61 * across * (1.0 - across));
    float rib = min(ribs, 1.0 - ribs);
    float aa = min(0.17, px / r);
    float pearl = (0.51 + 0.25 * sin(ribs * PI) + 0.19 * sin(t + 7.0 * along)) * (1.0 - 0.71 * across);
    float edge = glow(band, 0.022 + aa) + 0.76 * glow(rib, 0.041 + aa);
    float shell = 1.0 - smoothstep(0.75, 1.02, exp((along - across + 0.46) / 1.08));
    return shell * (ink(look, pearl) * 0.79 + look.bright * edge * (0.32 + 0.21 * e)) +
        look.dark * (0.08 + 0.41 * glow(r, 0.24));
}

vec3 jellyfish(Look look, vec2 p, float t, float e, float px) {
    float beat = sin(2.1 * t);
    vec2 v = p / sqrt(look.zoom) - vec2(0.13 * cos(t * 0.64), -0.21 - 0.104 * beat);
    float width = 0.58 + 0.079 * beat + 0.13 * e;
    vec2 uv = vec2(v.x / width, v.y / (0.49 - 0.065 * beat));
    float bell = length(uv) - 1.0;
    float lip = v.y - 0.052 * cos(17.0 * v.x + 2.0 * t);
    float hood = 1.0 - smoothstep(-px, px, max(bell, lip));
    float striations = cos(11.0 * atan(uv.x, 0.07 - uv.y) + t * 0.24);
    vec3 color = look.dark * (0.16 + 0.34 * glow(length(v), 0.82));
    color += ink(look, 0.59 - 0.31 * uv.y + 0.11 * striations) * hood * (0.69 + 0.21 * striations);
    color += look.bright * 0.91 * glow(max(bell * 0.5, lip), px + 0.018);
    for (int i = 0; i < 7; i++) {
        float n = float(i) - 3.0;
        float x = n * width * 0.245 + (0.017 + 0.089 * v.y) * sin(n * 2.6 + 8.0 * v.y - t * 3.1);
        float tail = smoothstep(-0.044, 0.12, v.y) * (1.0 - smoothstep(0.47, 1.26 - abs(n) * 0.17, v.y));
        color += ink(look, 0.68 + 0.27 * cos(n)) * tail * (0.82 * glow(v.x - x, 0.011 + px) + 0.18 * glow(v.x - x, 0.072));
    }
    return color;
}

vec3 julia_reef(Look look, vec2 p, float t, float e, float px) {
    vec2 z = rotate_xy(p, 0.22 * t) / look.zoom;
    vec2 c = vec2(-0.732 + 0.066 * cos(t), 0.188 + 0.077 * sin(0.86 * t) + 0.093 * e);
    float nearest = 4.0;
    float count = 0.0;
    float d = 0.0;
    for (int i = 0; i < 14; i++) {
        z = vec2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c;
        d = dot(z, z);
        nearest = min(nearest, abs(d - 0.39));
        count += 1.0;
        if (d > 9.0) { break; }
    }
    if (d > 9.0) { count -= log2(log2(d)); }
    float shade = sat(0.15 + count * 0.031 + 0.27 * sin(count * 0.78 - 0.8 * t) +
        0.18 * sin(15.0 * nearest + 0.53 * t));
    return ink(look, shade) * (0.16 + 0.53 * sat(count / 11.0)) +
        look.bright * 0.72 * glow(nearest, 0.012 + px * 0.29);
}
#endif

vec3 pattern(Look look, vec2 q, vec2 p, float aspect, float px, float t, int kind, bool reduced) {
    float e = sat(dot(look.levels.xyz, vec3(0.46, 0.33, 0.21)) + look.levels.w);
    vec3 result = vec3(0.0);
    if (reduced) {
        float wave = q.y + 0.43 * sin(q.x * 2.5 * look.zoom - t) - 0.33 * e;
        result = ink(look, q.x * 0.4 + 0.5 + 0.25 * e) * glow(wave, 0.34 + 0.27 * e);
    }
#ifdef AG_GROUP_0
    else if (kind == 0) { result = aurora(look, q, t, e); }
    else if (kind == 1) { result = plasma_field(look, p, t, e); }
    else if (kind == 2) { result = liquid(look, p, t, e); }
#endif
#ifdef AG_GROUP_1
    else if (kind == 3) { result = circular_spectrum(look, p, t, e, px); }
    else if (kind == 4) { result = waveform(look, q, t, e, px); }
    else if (kind == 5) { result = starfield(look, p, t, e); }
#endif
#ifdef AG_GROUP_2
    else if (kind == 6) { result = flowing_noise(look, p, t, e); }
    else if (kind == 7) { result = voronoi(look, p, t, e); }
    else if (kind == 8) { result = radial_pulse(look, p, t, e, px); }
#endif
#ifdef AG_GROUP_3
    else if (kind == 9) { result = vortex(look, p, t, e); }
    else if (kind == 10) { result = tessellation(look, p, t, e); }
    else if (kind == 11) { result = kaleidoscope(look, p, t, e, px); }
#endif
#ifdef AG_GROUP_4
    else if (kind == 12) { result = tesla_coil(look, q, t, e, px); }
    else if (kind == 13) { result = plasma_globe(look, p, q, t, e, px); }
    else if (kind == 14) { result = lava_lamp(look, q, aspect, t, e); }
#endif
#ifdef AG_GROUP_5
    else if (kind == 15) { result = equalizer(look, q, t, e, px); }
    else if (kind == 16) { result = pulse_trace(look, q, t, e, px); }
    else if (kind == 17) { result = vectorscope(look, p, t, e, px); }
#endif
#ifdef AG_GROUP_6
    else if (kind == 18) { result = radar(look, p, t, e, px); }
    else if (kind == 19) { result = data_rain(look, p, t, e); }
    else if (kind == 20) { result = circuit_board(look, p, t, e, px); }
#endif
#ifdef AG_GROUP_7
    else if (kind == 21) { result = light_chase(look, q, t, e, px); }
    else if (kind == 22) { result = hex_shield(look, p, t, e, px); }
    else if (kind == 23) { result = twin_helix(look, q, t, e, px); }
#endif
#ifdef AG_GROUP_8
    else if (kind == 24) { result = orrery(look, p, t, e, px); }
    else if (kind == 25) { result = clockwork(look, p, t, e, px); }
    else if (kind == 26) { result = moire(look, p, t, e, px); }
#endif
#ifdef AG_GROUP_9
    else if (kind == 27) { result = neon_horizon(look, p, t, e, px); }
    else if (kind == 28) { result = laser_fan(look, p, t, e, px); }
    else if (kind == 29) { result = iris_shutter(look, p, t, e, px); }
#endif
#ifdef AG_GROUP_10
    else if (kind == 30) { result = comet_trails(look, p, t, e, px); }
    else if (kind == 31) { result = solar_corona(look, p, t, e, px); }
    else if (kind == 32) { result = ringworld(look, p, t, e, px); }
#endif
#ifdef AG_GROUP_11
    else if (kind == 33) { result = flame(look, q, t, e); }
    else if (kind == 34) { result = surf(look, q, t, e, px); }
    else if (kind == 35) { result = rain(look, p, t, e); }
#endif
#ifdef AG_GROUP_12
    else if (kind == 36) { result = ice_crystal(look, p, t, e, px); }
    else if (kind == 37) { result = dunes(look, q, t, e, px); }
    else if (kind == 38) { result = contours(look, p, t, e); }
#endif
#ifdef AG_GROUP_13
    else if (kind == 39) { result = wild_grass(look, q, t, e, px); }
    else if (kind == 40) { result = blossom(look, p, t, e, px); }
    else if (kind == 41) { result = peacock(look, p, t, e); }
#endif
#ifdef AG_GROUP_14
    else if (kind == 42) { result = nautilus(look, p, t, e, px); }
    else if (kind == 43) { result = jellyfish(look, p, t, e, px); }
    else if (kind == 44) { result = julia_reef(look, p, t, e, px); }
#endif
    return result * (0.84 + 0.38 * e + 0.18 * look.levels.w);
}

float falloff(vec2 q, vec4 gradient_data, float t) {
    if (gradient_data.x < 0.5 || gradient_data.y <= 0.0) { return 1.0; }
    vec2 axis = gradient_data.zw;
    float across = dot(q, axis);
    float value;
    if (gradient_data.x < 1.5) {
        value = 0.5 + 0.5 * across / max(1.0, abs(axis.x) + abs(axis.y));
    } else if (gradient_data.x < 2.5) {
        value = 1.0 - smoothstep(0.03, 1.16, length(q));
    } else {
        float along = dot(q, vec2(-axis.y, axis.x));
        float fold = sin(2.6 * along + 0.43 * t) + 0.6 * sin(3.4 * across - 0.27 * t);
        value = smoothstep(-1.0, 1.0, sin(2.2 * across + fold - 0.61 * t));
    }
    return mix(1.0, value, gradient_data.y);
}

#ifdef AETHERGLASS_STACK
// Premultiplied light only. Coverage lets Multiply keep a transparent part
// of the lower stack transparent to the scene, even on a flat surface.
vec4 compose(vec4 dst, vec3 src, float alpha, int mode) {
    vec3 light = src * alpha;
    vec3 combined = dst.rgb + light;
    if (mode == 1) {
        combined -= dst.rgb * alpha;
    } else if (mode == 2) {
        combined -= dst.rgb * light;
    } else if (mode == 3) {
        combined = dst.rgb * (1.0 - alpha + light) + light * (1.0 - dst.a);
    }
    return vec4(combined, dst.a + alpha * (1.0 - dst.a));
}

#endif

void fragment() {
    vec2 span = max(quad_size, vec2(1.0));
    float radius = clamp(corner_radius, 0.0, min(span.x, span.y) * 0.5);
    vec2 q = (UV - 0.5) * 2.0;
    vec2 d = (abs(q) - 1.0) * span * 0.5 + radius;
    float sdf = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0) - radius;
    float mask = 1.0 - smoothstep(-2.2, -0.48, sdf);
    float px = 2.0 / min(span.x, span.y);
#ifndef AETHERGLASS_STACK
    Look look = Look(shadow.rgb, midtone.rgb, highlight.rgb, drive, pattern_scale, spectrum_gain, 0);
    float aspect = mix(1.0, span.x / span.y, aspect_correction);
    vec2 p = q * vec2(max(aspect, 1.0), max(1.0 / aspect, 1.0));
    vec3 rgb = pattern(look, q, p, aspect, px, phase, algorithm, economy);
    COLOR = vec4(rgb, intensity * falloff(q, gradient, phase) * mask * COLOR.a);
#else
    vec4 light = vec4(0.0);
    for (int i = 0; i < layer_count; i++) {
        float strength = i == 0 ? intensity : (i == 1 ? b_intensity : c_intensity);
        if (strength <= 0.0) { continue; }
        Look look;
        float t;
        float correction;
        int kind;
        bool reduced;
        int mode;
        vec4 fade;
        if (i == 0) {
            look = Look(shadow.rgb, midtone.rgb, highlight.rgb, drive, pattern_scale, spectrum_gain, i);
            t = phase;
            correction = aspect_correction;
            kind = algorithm;
            reduced = economy;
            mode = 0;
            fade = gradient;
        } else if (i == 1) {
            look = Look(b_shadow.rgb, b_midtone.rgb, b_highlight.rgb, b_drive, b_pattern_scale, b_spectrum_gain, i);
            t = b_phase;
            correction = b_aspect_correction;
            kind = b_algorithm;
            reduced = b_economy;
            mode = b_blend;
            fade = b_gradient;
        } else {
            look = Look(c_shadow.rgb, c_midtone.rgb, c_highlight.rgb, c_drive, c_pattern_scale, c_spectrum_gain, i);
            t = c_phase;
            correction = c_aspect_correction;
            kind = c_algorithm;
            reduced = c_economy;
            mode = c_blend;
            fade = c_gradient;
        }
        float aspect = mix(1.0, span.x / span.y, correction);
        vec2 p = q * vec2(max(aspect, 1.0), max(1.0 / aspect, 1.0));
        vec3 rgb = pattern(look, q, p, aspect, px, t, kind, reduced);
        float weight = strength * falloff(q, fade, t);
        if (layer_count == 1) {
            // The gallery also uses this program for a single uncapped light.
            light = vec4(rgb, weight);
        } else {
            light = compose(light, mode >= 2 ? clamp(rgb, vec3(0.0), vec3(1.0)) : rgb, weight, mode);
        }
    }
    if (layer_count > 1) {
        float peak = max(light.r, max(light.g, light.b));
        light.rgb *= min(1.0, stack_peak / max(peak, 0.00001)) / max(light.a, 0.00001);
    }
    COLOR = vec4(light.rgb, light.a * mask * COLOR.a);
#endif
}
