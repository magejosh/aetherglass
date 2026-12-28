shader_type canvas_item;
render_mode unshaded, blend_add;

// Optional layer. Coordinates and animation are supplied by the host, with no screen reads.
uniform vec2 quad_size = vec2(320.0, 160.0);
uniform float corner_radius = 12.0;
uniform int algorithm : hint_range(0, 14) = 0;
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

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float glow(float d, float width) {
    float k = d / width;
    return 1.0 / (1.0 + k * k);
}

vec3 ink(float shade) {
    vec3 base = mix(shadow.rgb, midtone.rgb, smoothstep(0.0, 0.63, shade));
    return mix(base, highlight.rgb, smoothstep(0.55, 1.0, shade));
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

vec3 aurora(vec2 q, float t, float e) {
    float x = q.x * pattern_scale;
    float fold = sin(2.6 * x - 0.7 * t) + 0.45 * sin(5.6 * x + t);
    float h = q.y - 0.24 * fold - 0.12 * sin(1.5 * x - t) + 0.12 * drive.x;
    float veil = h + 0.36 * cos(3.2 * x + 0.61 * t) - 0.18;
    float ray = 0.6 + 0.4 * grain(vec2(53.0 * x + 5.0 * fold + h * 3.0, t * 0.7));
    float curtains = smoothstep(-0.06, 0.1, h) * exp(-max(h, 0.0) * (3.6 - e)) * ray;
    float silk = glow(h, 0.043 + 0.032 * e) + 0.37 * glow(h, 0.24);
    return shadow.rgb * (0.12 + 0.46 * glow(veil, 0.41)) +
        midtone.rgb * (0.95 * curtains + 0.7 * glow(veil, 0.10)) +
        ink(0.68 + 0.23 * sin(x + t * 0.5)) * silk * 0.74;
}

vec3 plasma_field(vec2 p, float t, float e) {
    vec2 v = p * pattern_scale;
    v += 0.35 * vec2(sin(v.y * 3.0 + t), cos(v.x * 2.3 - 0.7 * t));
    float a = sin(3.2 * v.x + t) + cos(3.4 * v.y + 1.3 * t);
    float b = sin(4.0 * length(v + vec2(cos(t), 0.38 * sin(t))) - 1.6 * t);
    float w = 0.5 + 0.5 * sin(a + b + 0.6 * sin(v.x - v.y + t) + e * 1.7);
    return ink(w) * (0.22 + 0.73 * w) + highlight.rgb * 0.16 * glow(w - 0.58, 0.035);
}

vec3 liquid(vec2 p, float t, float e) {
    vec2 a = p + vec2(0.82 * cos(0.69 * t), 0.49 * sin(t));
    vec2 b = p - vec2(0.81 + 0.41 * sin(t), 0.73 * cos(t * 0.6));
    float freq = 14.0 * pattern_scale;
    float wave = sin(length(a) * freq - t * 3.3 - 2.0 * drive.x) +
        sin(length(b) * freq * 0.85 - t * 2.6) +
        0.62 * sin(freq * length(p + vec2(1.24, -0.66)) * 1.13 - 2.4 * t);
    float caustic = glow(wave - e, 0.18 + 0.15 * drive.z);
    return ink(0.28 + 0.21 * wave) * (0.4 + 0.15 * wave) + ink(0.73 + 0.27 * e) * caustic * 0.66;
}

vec3 circular_spectrum(vec2 p, float t, float e, float px) {
    float angle = atan(p.y, p.x + 0.00001);
    float r = length(p) / clamp(pattern_scale, 0.58, 1.5);
    float index = (angle / TAU + 0.5) * 48.0;
    float bin = abs(floor(index) - 23.5) * 0.5;
    float measured = spectrum[int(clamp(bin, 0.0, 11.0))] * spectrum_gain;
    float curve = 0.5 + 0.23 * sin(3.0 * angle + t * 2.7) + 0.18 * sin(7.0 * angle - t * 3.1);
    float level = sat(max(measured, curve * (0.32 + e * 0.83)) + drive.w * 0.4);
    float inner = 0.37 + 0.085 * e;
    float tip = inner + 0.075 + 0.41 * level;
    float bar = smoothstep(inner - px, inner + px, r) * (1.0 - smoothstep(tip - px, tip + px, r));
    float segmented = 1.0 - smoothstep(0.26, 0.48, abs(fract(index) - 0.5));
    float arc = glow(r - inner + 0.05, px + 0.005);
    return ink(0.32 + (r - inner) * 1.8) * bar * segmented +
        highlight.rgb * (0.75 * glow(r - tip - 0.04, px + 0.007) * segmented + 0.62 * arc) +
        shadow.rgb * (0.4 * glow(r - inner, 0.28) + 0.10 * glow(p.y, 0.08));
}

vec3 waveform(vec2 q, float t, float e, float px) {
    float x = q.x * pattern_scale;
    float envelope = (1.0 - q.x * q.x) * (0.29 + 0.48 * e);
    vec3 color = shadow.rgb * (0.10 + 0.19 * glow(q.y, 0.4));
    for (int i = 0; i < 3; i++) {
        float n = float(i);
        float wave = sin(x * (6.0 + n) + t * 2.9 + n * 0.95);
        wave += (0.23 + 0.3 * drive.y) * sin(15.0 * x - t * 2.0 + n);
        wave += 0.16 * sin(31.0 * x + n + t * 4.1) * (0.65 + drive.z);
        float d = q.y - wave * envelope * (1.0 - 0.21 * n);
        float line = glow(d, px * 1.4 + 0.011) + 0.28 * glow(d, 0.08);
        color += ink(0.94 - n * 0.39) * line;
    }
    return color;
}

vec3 starfield(vec2 p, float t, float e) {
    vec3 color = shadow.rgb * (0.08 + 0.22 * grain(p * 2.1 + vec2(t * 0.18, 0.0)));
    for (int i = 0; i < 3; i++) {
        float z = float(i) * 0.5;
        vec2 grid = p * (7.5 - 5.1 * z) * pattern_scale + vec2(-t * (0.17 + z * 0.73), t * 0.12);
        vec2 cell = floor(grid);
        float id = seed(cell + 13.0 * z);
        vec2 local = fract(grid) - (0.2 + 0.6 * vec2(id, seed(cell - 7.0)));
        float sparkle = (0.5 + 0.5 * sin(id * 42.0 + t * (2.0 + id))) * (0.5 + e);
        float star = glow(length(local), 0.014 + 0.016 * sparkle);
        if (i == 2 && id > 0.55) {
            star += 0.8 * (glow(local.x, 0.008) + glow(local.y, 0.008)) * glow(length(local), 0.115);
        }
        color += ink(id * 0.6 + 0.38) * (star * (1.1 + sparkle) + glow(length(local), 0.096) * 0.19 * z);
    }
    return color;
}

vec3 flowing_noise(vec2 p, float t, float e) {
    vec2 v = p * (1.42 * pattern_scale) + vec2(-t * 0.31, t * 0.11);
    float low = grain(v);
    float swirl = grain(vec2(v.y, -v.x) * 1.77 + low * (2.3 + e) + t * 0.21);
    float detail = grain(v * 3.8 + swirl * 2.6);
    float fog = smoothstep(0.19, 0.87, low * 0.42 + swirl * 0.38 + detail * 0.20);
    return ink(fog) * fog + midtone.rgb * glow(fog - 0.49, 0.07) * 0.24;
}

vec3 voronoi(vec2 p, float t, float e) {
    vec2 grid = p * (2.7 * pattern_scale);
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
    return ink(id * 0.64) * (0.19 + 0.35 * first) +
        ink(0.82 + 0.18 * id) * (0.61 * glow(edge, 0.037 + 0.037 * e) + 0.23 * glow(edge, 0.17));
}

vec3 radial_pulse(vec2 p, float t, float e, float px) {
    float r = length(p);
    float ring = fract(r * pattern_scale * 1.72 - t * 0.58 - drive.w * 0.28);
    float tail = ring * ring * ring * (1.0 - smoothstep(0.90, 1.0, ring));
    float front = glow(ring - 0.88, 0.014 + px) * smoothstep(0.0, 0.12, 1.0 - ring);
    float radius = 1.4 + e;
    vec3 pulse = midtone.rgb * (0.55 * tail + 0.11) + highlight.rgb * front * 0.83;
    return pulse * (1.0 - smoothstep(0.0, radius, r)) +
        ink(0.9) * glow(r, 0.065 + 0.15 * e) + shadow.rgb * 0.30 * tail;
}

vec3 vortex(vec2 p, float t, float e) {
    float r = length(p);
    float depth = -log(max(r, 0.01));
    float angle = atan(p.y, p.x + 0.00001);
    float twist = angle + depth * 1.67 + t * 1.3 + e * 0.58;
    float lanes = abs(sin(twist * 5.0));
    float ribs = abs(sin(7.0 * pattern_scale * depth + 1.6 * t - 0.68 * sin(twist * 5.0)));
    float stream = glow(lanes, 0.23) + 0.46 * glow(ribs, 0.16);
    float fade = smoothstep(0.07, 0.52, r) * (1.0 - 0.62 * smoothstep(0.73, 2.0, r));
    return ink(0.33 + 0.27 * sin(twist * 3.0) + stream * 0.31) * (stream + 0.13) * fade +
        midtone.rgb * 0.33 * glow(r - 0.20, 0.12);
}

vec3 tessellation(vec2 p, float t, float e) {
    vec2 uv = vec2(p.x + p.y * 0.57735, p.y * 1.1547) * (3.3 * pattern_scale);
    vec2 f = fract(uv);
    float side = step(f.x, f.y);
    vec2 tile = floor(uv) + vec2(0.33 + 0.33 * (1.0 - side), 0.33 + 0.33 * side);
    float id = seed(tile);
    float wave = 0.5 + 0.5 * cos(length(tile) * 0.88 - t * 1.8 + id + e * 2.6);
    float edge = min(min(f.x, f.y), min(1.0 - f.x, 1.0 - f.y));
    edge = min(edge, abs(f.x - f.y));
    float facet = (0.28 + 0.61 * id) * (0.3 + 0.7 * wave);
    return ink(0.72 * wave + id * 0.29) * facet * smoothstep(0.0, 0.045, edge) +
        highlight.rgb * 0.21 * glow(edge, 0.017) * wave;
}

vec3 kaleidoscope(vec2 p, float t, float e, float px) {
    float a = atan(p.y, p.x + 0.00001) + 0.19 * t;
    float wedge = abs(mod(a + PI / 8.0, PI / 4.0) - PI / 8.0);
    vec2 v = length(p) * vec2(cos(wedge), sin(wedge)) * pattern_scale * 0.82;
    v.x = 1.0 - abs(mod(v.x, 2.0) - 1.0);
    float theta = 0.87 + 0.42 * sin(t * 0.74) + 0.45 * e;
    mat2 rot = mat2(vec2(cos(theta), sin(theta)), vec2(-sin(theta), cos(theta)));
    vec3 petals = vec3(0.0);
    for (int i = 0; i < 3; i++) {
        v = rot * (abs(v) * 1.66 - vec2(0.62, 0.24));
        float d = length(v) - 0.36 - 0.04 * sin(t + float(i));
        petals += ink(float(i) * 0.43 + 0.1) * (0.76 * glow(d, 0.026 + px) + 0.25 * glow(d, 0.16));
    }
    return petals * (1.0 - 0.41 * smoothstep(0.66, 2.1, length(p)));
}

// Piecewise-linear, multiscale displacement makes sharp corners at every joint.
float zig(float x, float frame) {
    float k = floor(x);
    return mix(seed(vec2(k, frame)), seed(vec2(k + 1.0, frame)), fract(x)) - 0.5;
}

float bolt(float x, float frame) {
    return 0.63 * zig(x * 5.0, frame) + 0.29 * zig(x * 14.0, frame + 9.0) +
        0.14 * zig(x * 35.0, frame) + 0.064 * zig(x * 79.0, frame + 7.0);
}

vec3 tesla_coil(vec2 q, float t, float e, float px) {
    float x = q.x * 0.5 + 0.5;
    float step_time = t * 5.1;
    float snap = floor(step_time);
    float u = x * pattern_scale;
    float wave = mix(bolt(u, snap), bolt(u, snap + 1.0), smoothstep(0.04, 0.83, fract(step_time)));
    float center = wave * (0.83 + 0.58 * e) + 0.11 * sin(5.0 * x + t * 1.7);
    float y = q.y - center;
    float width = max(0.009, 0.85 * px) + drive.w * 0.013;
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
    return shadow.rgb * (0.09 + 0.55 * glow(q.y - 0.11 * sin(5.0 * x + t * 1.7), 0.38)) +
        midtone.rgb * (aura * 0.83 + branches * 0.63) + highlight.rgb * (arc * 1.44 + branches * 0.79);
}

// Filaments split in a polar field, all sharing the same luminous origin.
vec3 plasma_globe(vec2 p, vec2 q, float t, float e, float px) {
    float r = length(p);
    float along = length(q);
    float a = atan(p.y, p.x + 0.00001);
    float bend = a + 0.27 * sin(3.0 * r - 1.24 * t + a * 2.0) +
        0.081 * sin(7.0 * r * pattern_scale + t + 3.0 * a);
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
    vec3 haze = shadow.rgb * (0.08 + 0.32 * glow(r, 0.72) + 0.23 * end);
    rays *= smoothstep(core * 0.86, core * 1.56, r);
    return haze + ink(0.51 + 0.37 * end) * rays * (0.99 + 0.34 * e) +
        highlight.rgb * (1.04 * glow(r, core * 0.46) + 0.56 * glow(r - core, 0.019)) +
        midtone.rgb * (0.42 * glow(r, 0.28) + 0.13 * rays);
}

vec3 lava_lamp(vec2 q, float aspect, float t, float e) {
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
        float radius = (0.145 + 0.122 * k + 0.035 * e) * sqrt(pattern_scale);
        float growth = smoothstep(0.0, 0.17, min(age, 1.0 - age));
        field += growth * radius * radius / (dot(d, d) + 0.011);
    }
    float wax = smoothstep(0.75, 1.06, field);
    float warmth = 0.54 + 0.25 * sin(q.x * 2.7 + t * 0.5) + 0.24 * q.y + 0.14 * e;
    return shadow.rgb * (0.11 + 0.29 * glow(field - 0.90, 0.53)) +
        ink(warmth) * wax * 0.95 + highlight.rgb * (0.24 * glow(field - 1.09, 0.14) + 0.13 * wax);
}

vec3 pattern(vec2 q, vec2 p, float aspect, float px) {
    float t = phase;
    float e = sat(dot(drive.xyz, vec3(0.46, 0.33, 0.21)) + drive.w);
    vec3 result;
    if (economy) {
        float wave = q.y + 0.43 * sin(q.x * 2.5 * pattern_scale - t) - 0.33 * e;
        result = ink(q.x * 0.4 + 0.5 + 0.25 * e) * glow(wave, 0.34 + 0.27 * e);
    } else if (algorithm == 0) {
        result = aurora(q, t, e);
    } else if (algorithm == 1) {
        result = plasma_field(p, t, e);
    } else if (algorithm == 2) {
        result = liquid(p, t, e);
    } else if (algorithm == 3) {
        result = circular_spectrum(p, t, e, px);
    } else if (algorithm == 4) {
        result = waveform(q, t, e, px);
    } else if (algorithm == 5) {
        result = starfield(p, t, e);
    } else if (algorithm == 6) {
        result = flowing_noise(p, t, e);
    } else if (algorithm == 7) {
        result = voronoi(p, t, e);
    } else if (algorithm == 8) {
        result = radial_pulse(p, t, e, px);
    } else if (algorithm == 9) {
        result = vortex(p, t, e);
    } else if (algorithm == 10) {
        result = tessellation(p, t, e);
    } else if (algorithm == 11) {
        result = kaleidoscope(p, t, e, px);
    } else if (algorithm == 12) {
        result = tesla_coil(q, t, e, px);
    } else if (algorithm == 13) {
        result = plasma_globe(p, q, t, e, px);
    } else {
        result = lava_lamp(q, aspect, t, e);
    }
    return result * (0.84 + 0.38 * e + 0.18 * drive.w);
}

void fragment() {
    vec2 span = max(quad_size, vec2(1.0));
    float radius = clamp(corner_radius, 0.0, min(span.x, span.y) * 0.5);
    vec2 q = (UV - 0.5) * 2.0;
    vec2 d = (abs(q) - 1.0) * span * 0.5 + radius;
    float sdf = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0) - radius;
    float mask = 1.0 - smoothstep(-2.2, -0.48, sdf);
    float aspect = mix(1.0, span.x / span.y, aspect_correction);
    vec2 p = q * vec2(max(aspect, 1.0), max(1.0 / aspect, 1.0));
    float px = 2.0 / min(span.x, span.y);
    COLOR = vec4(pattern(q, p, aspect, px), intensity * mask * COLOR.a);
}
