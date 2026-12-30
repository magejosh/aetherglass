shader_type canvas_item;
render_mode unshaded;

// Static scenery behind the design surface. Never packed into an exported layout.
uniform vec2 extent = vec2(672.0, 448.0);
uniform vec3 zenith : source_color = vec3(0.035, 0.070, 0.18);
uniform vec3 horizon : source_color = vec3(0.84, 0.49, 0.43);
uniform vec3 mist : source_color = vec3(0.16, 0.5, 0.61);

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.11369, 0.13787));
    q += dot(q, q.yzx + 19.19);
    return fract((q.x + q.y) * q.z);
}

float ridge(float x) {
    return abs(fract(x) * 2.0 - 1.0);
}

float mountain(float x, float frequency) {
    float k = x * frequency;
    return ridge(k) * 0.096 + ridge(k * 2.36) * 0.036 +
        ridge(k * 6.7) * 0.018 + ridge(k * 15.2) * 0.009 + ridge(k * 36.5) * 0.004;
}

void fragment() {
    vec2 xy = (UV - 0.5) * extent / min(extent.x, extent.y);
    float y = UV.y;
    float water = max(0.0, y - 0.67);
    float band = hash(vec2(floor(xy.x * 14.0), floor(xy.y * 260.0)));
    float x = xy.x + water * (band - 0.5) * 0.36;
    float sky_y = y - water * 2.0;
    float edge = abs(UV.x - 0.5);
    vec3 sky = mix(zenith, mist, smoothstep(-0.15, 0.62, sky_y));
    sky = mix(sky, horizon, smoothstep(0.41, 0.65, sky_y) * (0.8 - 0.35 * x));
    vec2 moon = vec2(x + 0.52, sky_y - 0.253);
    float d = length(moon);
    sky += vec3(0.28, 0.36, 0.40) * exp(-d * 6.0);
    sky += vec3(0.88, 0.85, 0.68) * (1.0 - smoothstep(0.075, 0.079, d));
    sky += vec3(0.58, 0.89, 1.0) * (1.0 - smoothstep(0.0006, 0.003, abs(d - 0.096))) * 0.65;
    vec2 stars = xy * 39.0;
    float sparkle = smoothstep(0.91, 1.0, hash(floor(stars))) *
        (1.0 - smoothstep(0.01, 0.075, length(fract(stars) - 0.5)));
    sky += vec3(0.76, 0.90, 1.0) * sparkle * (1.0 - smoothstep(0.22, 0.5, y));
    float far_line = 0.58 - mountain(x - 0.13, 2.19) - edge * 0.09;
    float mid_line = 0.67 - mountain(x + 0.38, 1.26) - edge * 0.18;
    float near_line = 0.73 - mountain(x, 1.72) - edge * edge * 1.18;
    vec3 ranges = mix(sky, mix(vec3(0.155, 0.257, 0.423), horizon, 0.18), smoothstep(far_line, far_line + 0.003, sky_y));
    ranges = mix(ranges, vec3(0.066, 0.17, 0.29), smoothstep(mid_line, mid_line + 0.003, sky_y));
    ranges = mix(ranges, vec3(0.024, 0.09, 0.156), smoothstep(near_line, near_line + 0.003, sky_y));
    if (water > 0.0) {
        ranges = mix(ranges, zenith, 0.33 + water * 1.56);
        ranges += vec3(0.31, 0.77, 0.81) * band * (0.085 + exp(-abs(x + 0.5) * 8.0) * 0.58);
    }
    ranges += (hash(floor(FRAGCOORD.xy)) - 0.5) / 180.0;
    COLOR = vec4(ranges, 1.0);
}
