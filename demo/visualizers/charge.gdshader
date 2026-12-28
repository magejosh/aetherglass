shader_type canvas_item;
render_mode unshaded;

// Host example. The application names the uniform and decides what it means.
uniform float charge : hint_range(0.0, 1.0) = 0.65;
uniform vec4 healthy : source_color = vec4(0.41, 1.0, 0.85, 1.0);
uniform vec4 low : source_color = vec4(1.0, 0.52, 0.25, 1.0);

void fragment() {
    vec2 p = vec2((UV.x - 0.028) / 0.708, abs(UV.y - 0.126));
    float bounds = step(0.0, p.x) * step(p.x, 1.0);
    float tick = smoothstep(0.05, 0.12, fract(p.x * 32.0));
    float bar = bounds * tick * (1.0 - smoothstep(0.016, 0.023, p.y));
    float fill = 1.0 - smoothstep(charge - 0.001, charge + 0.001, p.x);
    vec3 accent = mix(low.rgb, healthy.rgb, step(0.35, charge));
    vec3 color = mix(vec3(0.18, 0.23, 0.32), accent, fill);
    COLOR = vec4(color, bar * COLOR.a);
}
