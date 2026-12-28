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
const float kernel[5] = float[5](1.0, 4.0, 6.0, 4.0, 1.0);
void fragment() {
 vec2 point = (UV - vec2(0.5)) * quad_size;
 vec2 extent = max(quad_size * 0.5, vec2(0.5));
 float radius = min(corner_radius, min(extent.x, extent.y));
 float distance = rounded_distance(point, extent, radius);
 if (opacity <= 0.0 || tint.a <= 0.0) {
  COLOR = vec4(0.0);
 } else if (distance > 0.5) {
  float shadow = (1.0 - smoothstep(0.0, 4.5, distance)) * 0.13;
  COLOR = vec4(0.0, 0.0, 0.0, shadow);
 } else {
  vec3 diffuse;
  if (!diffusion_enabled) {
   diffuse = textureLod(backdrop, SCREEN_UV, 0.0).rgb;
  } else {
   if (sample_spacing == 0.0) {
    diffuse = textureLod(backdrop, SCREEN_UV, blur_lod).rgb;
   } else {
    // repeat_disable clamps at the viewport edges. Retain the full 5x5 mip-filtered kernel.
    vec2 stride = SCREEN_PIXEL_SIZE * sample_spacing;
    diffuse = vec3(0.0);
    for (int y = 0; y < 5; y++) {
     for (int x = 0; x < 5; x++) {
      vec2 offset = vec2(float(x - 2), float(y - 2)) * stride;
      diffuse += textureLod(backdrop, SCREEN_UV + offset, blur_lod).rgb * kernel[x] * kernel[y];
     }
    }
    diffuse *= 1.0 / 256.0;
   }
  }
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
