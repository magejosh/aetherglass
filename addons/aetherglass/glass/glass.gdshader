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
float rounded_distance(vec2 point, vec2 extent, float radius) {
 vec2 q = abs(point) - extent + vec2(radius);
 return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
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
  // Mip-filtered taps remove sparse-kernel ghosts; one shared scene copy supplies panels.
  if (diffusion_enabled) {
  for (int y = 0; y < 5; y++) {
   for (int x = 0; x < 5; x++) {
    vec2 offset = vec2(float(x - 2), float(y - 2)) * SCREEN_PIXEL_SIZE * sample_spacing;
    diffuse += textureLod(backdrop, clamp(SCREEN_UV + offset, vec2(0.0), vec2(1.0)), blur_lod).rgb * weight(x) * weight(y);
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
  float alpha = (1.0 - smoothstep(-0.65, 0.65, distance)) * opacity * tint.a;
  COLOR = vec4(frost, alpha);
 }
}
