shader_type canvas_item;
render_mode unshaded;
uniform sampler2D backdrop : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec2 quad_size = vec2(64.0);
uniform float corner_radius = 10.0;
uniform float sample_spacing = 7.0;
uniform bool diffusion_enabled = true;
uniform float opacity : hint_range(0.0, 1.0) = 0.94;
uniform vec4 tint : source_color = vec4(0.91, 0.93, 0.95, 1.0);
uniform float blur_lod : hint_range(0.0, 5.0) = 3.0;
uniform float rim_strength : hint_range(0.0, 1.0) = 1.0;
// Optional effects: independent, disabled by default. No extra screen samples.
uniform bool edge_light_enabled = false;
uniform bool frost_drift_enabled = false;
uniform float effect_time = 0.0;
uniform float edge_brightness = 0.28;
uniform float edge_spread = 42.0;
uniform float drift_amount = 0.035;
uniform float drift_speed = 0.16;
uniform int palette_count = 1;
uniform bool simultaneous = false;
uniform vec4 light_colors[8];
uniform float light_intensities[8];
float frost_field(vec2 p, float t) {
 vec2 warp = vec2(sin(p.y * 1.8 + t * 0.71), cos(p.x * 1.5 - t * 0.53));
 return (sin(p.x * 2.7 + warp.x + t) + cos(p.y * 2.3 + warp.y - t * 0.67) + sin((p.x + p.y) * 1.9 + t * 0.39)) / 3.0;
}
float rounded_distance(vec2 point, vec2 extent, float radius) {
 vec2 q = abs(point) - extent + vec2(radius);
 return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
}
// The exact SDF remains responsible for silhouette/rim/shadow. Only optional
// interior illumination smooths its nearest-side switch (the corner bisector).
float illumination_distance(vec2 point, vec2 extent, float radius, float spread) {
 vec2 q = abs(point) - extent + vec2(radius);
 float nearest = max(q.x, q.y);
 float band = max(spread * 0.25, 1.0);
 float blend = max(band - abs(q.x - q.y), 0.0) / band;
 float correction = blend * blend * band * 0.25;
 // Keep the rounded boundary and its immediate neighborhood exactly intact.
 correction *= smoothstep(0.0, band, max(-nearest, 0.0));
 return length(max(q, vec2(0.0))) + min(nearest + correction, 0.0) - radius;
}
float weight(int value) {
 if (value == 0 || value == 4) { return 1.0; }
 if (value == 1 || value == 3) { return 4.0; }
 return 6.0;
}
void fragment() {
 vec2 point = (UV - vec2(0.5)) * quad_size;
 vec2 extent = max(quad_size * 0.5, vec2(0.5));
 float radius = min(corner_radius, min(extent.x, extent.y));
 float distance = rounded_distance(point, extent, radius);
 if (distance > 0.5) {
  float shadow = (1.0 - smoothstep(0.0, 4.5, max(distance, 0.0))) * 0.13;
  COLOR = vec4(0.0, 0.0, 0.0, shadow);
 } else {
  vec3 diffuse = vec3(0.0);
  float variation = frost_drift_enabled ? frost_field(point / 150.0, effect_time * drift_speed) * max(drift_amount, 0.0) : 0.0;
  float diffusion_scale = max(1.0 + variation, 0.0);
  float local_lod = clamp(blur_lod * diffusion_scale, 0.0, 5.0);
  // Mip-filtered taps remove sparse-kernel ghosts; one shared scene copy supplies panels.
  if (diffusion_enabled) {
  for (int y = 0; y < 5; y++) {
   for (int x = 0; x < 5; x++) {
    vec2 offset = vec2(float(x - 2), float(y - 2)) * SCREEN_PIXEL_SIZE * sample_spacing * diffusion_scale;
    diffuse += textureLod(backdrop, clamp(SCREEN_UV + offset, vec2(0.0), vec2(1.0)), local_lod).rgb * weight(x) * weight(y);
   }
  }
  diffuse /= 256.0;
  } else { diffuse = textureLod(backdrop, SCREEN_UV, 0.0).rgb; }
  // Multiplicative tint preserves scene hue and cannot illuminate a black backdrop.
  vec3 frost = diffuse * tint.rgb;
  float rim = 1.0 - smoothstep(0.0, 1.7, abs(distance + 0.35));
  float inner = exp(-max(-distance, 0.0) * 0.38) * 0.05;
  float top_left = clamp(0.55 - point.y / max(extent.y, 1.0) * 0.24 - point.x / max(extent.x, 1.0) * 0.16, 0.15, 0.95);
  float scene_light = dot(diffuse, vec3(0.2126, 0.7152, 0.0722));
  frost += rim_strength * vec3(rim * (0.11 + 0.42 * top_left) + inner * scene_light);
  if (edge_light_enabled) {
   vec3 illumination = vec3(0.0);
   vec2 direction = point / max(extent, vec2(1.0));
   float total_weight = 0.0;
   for (int i = 0; i < 8; i++) {
    if (i >= palette_count) { break; }
    float angle = float(i) * 6.2831853 / float(max(palette_count, 1)) - 2.35;
    float locality = simultaneous ? pow(clamp(0.5 + 0.5 * dot(direction, vec2(cos(angle), sin(angle))), 0.0, 1.0), 2.0) : 1.0;
    float w = locality * max(light_intensities[i], 0.0);
    illumination += light_colors[i].rgb * w;
    total_weight += w;
   }
   illumination /= max(total_weight, 1.0);
   float glow_distance = illumination_distance(point, extent, radius, edge_spread);
   float inward = exp(-max(-glow_distance, 0.0) / max(edge_spread, 1.0));
   frost += illumination * max(edge_brightness, 0.0) * inward;
  }
  float alpha = (1.0 - smoothstep(-0.65, 0.65, distance)) * opacity * tint.a;
  COLOR = vec4(frost, alpha);
 }
}
