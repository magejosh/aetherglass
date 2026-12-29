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
uniform vec4 base_layer : source_color = vec4(0.0);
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
const float kernel[5] = float[5](1.0, 4.0, 6.0, 4.0, 1.0);
void fragment() {
 vec2 point = (UV - vec2(0.5)) * quad_size;
 vec2 extent = max(quad_size * 0.5, vec2(0.5));
 float radius = min(corner_radius, min(extent.x, extent.y));
 float distance = rounded_distance(point, extent, radius);
 float mask = 1.0 - smoothstep(-0.65, 0.65, distance);
 if (opacity <= 0.0 || tint.a <= 0.0) {
  COLOR = vec4(base_layer.rgb, base_layer.a * mask);
 } else if (distance > 0.5) {
  float shadow = (1.0 - smoothstep(0.0, 4.5, distance)) * 0.13;
  COLOR = vec4(0.0, 0.0, 0.0, shadow);
 } else {
  vec3 diffuse;
  if (base_layer.a >= 1.0) {
   diffuse = base_layer.rgb;
  } else if (!diffusion_enabled) {
   diffuse = textureLod(backdrop, SCREEN_UV, 0.0).rgb;
  } else {
   float scale = 1.0;
   if (frost_drift_enabled && drift_amount > 0.0) {
    scale = max(1.0 + frost_field(point / 150.0, effect_time * drift_speed) * drift_amount, 0.0);
   }
   float local_lod = clamp(blur_lod * scale, 0.0, 5.0);
   if (sample_spacing == 0.0) {
    diffuse = textureLod(backdrop, SCREEN_UV, local_lod).rgb;
   } else {
    // repeat_disable clamps at the viewport edges. Retain the full 5x5 mip-filtered kernel.
    vec2 stride = SCREEN_PIXEL_SIZE * sample_spacing * scale;
    diffuse = vec3(0.0);
    for (int y = 0; y < 5; y++) {
     for (int x = 0; x < 5; x++) {
      vec2 offset = vec2(float(x - 2), float(y - 2)) * stride;
      diffuse += textureLod(backdrop, SCREEN_UV + offset, local_lod).rgb * kernel[x] * kernel[y];
     }
    }
    diffuse *= 1.0 / 256.0;
   }
  }
  float rim = 1.0 - smoothstep(0.0, 1.7, abs(distance + 0.35));
  float inner = exp(-max(-distance, 0.0) * 0.38) * 0.05;
  float top_left = clamp(0.55 - point.y / max(extent.y, 1.0) * 0.24 - point.x / max(extent.x, 1.0) * 0.16, 0.15, 0.95);
  float scene_light = dot(diffuse, vec3(0.2126, 0.7152, 0.0722));
  vec3 reflection = rim_strength * vec3(rim * (0.11 + 0.42 * top_left) + inner * scene_light);
  if (edge_light_enabled && edge_brightness > 0.0) {
   vec3 illumination = vec3(0.0);
   vec2 direction = point / max(extent, vec2(1.0));
   float total_weight = 0.0;
   for (int i = 0; i < 8; i++) {
    if (i >= palette_count) { break; }
    float locality = 1.0;
    if (simultaneous) {
     float angle = float(i) * TAU / float(palette_count) - 2.35;
     float projection = clamp(0.5 + 0.5 * dot(direction, vec2(cos(angle), sin(angle))), 0.0, 1.0);
     locality = projection * projection;
    }
    float w = locality * max(light_intensities[i], 0.0);
    illumination += light_colors[i].rgb * w;
    total_weight += w;
   }
   illumination /= max(total_weight, 1.0);
   float glow_distance = illumination_distance(point, extent, radius, edge_spread);
   float inward = exp(-max(-glow_distance, 0.0) / max(edge_spread, 1.0));
   reflection += illumination * edge_brightness * inward;
  }
  float film = opacity * tint.a;
  vec3 transmitted = diffuse * tint.rgb;
  if (base_layer.a > 0.0) {
   // Backing blocks transmission, not surface reflections. Return straight alpha.
   float alpha = mix(film, 1.0, base_layer.a);
   vec3 color = mix(transmitted * film, base_layer.rgb, base_layer.a) + reflection * film;
   COLOR = vec4(color / alpha, mask * alpha);
  } else {
   COLOR = vec4(transmitted + reflection, mask * film);
  }
 }
}
