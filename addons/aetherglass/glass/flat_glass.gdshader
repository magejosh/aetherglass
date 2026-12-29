shader_type canvas_item;
render_mode unshaded;
uniform vec2 quad_size = vec2(64.0);
uniform float corner_radius = 12.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.94;
uniform vec4 tint : source_color = vec4(0.91, 0.93, 0.95, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 1.0;
uniform vec4 base_layer : source_color = vec4(0.0);
void fragment() {
 vec2 extent = max(quad_size * 0.5, vec2(0.5));
 float radius = min(corner_radius, min(extent.x, extent.y));
 vec2 q = abs((UV - vec2(0.5)) * quad_size) - extent + vec2(radius);
 float distance = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
 float rim = (1.0 - smoothstep(0.0, 1.7, abs(distance + 0.35))) * rim_strength;
 float film = opacity * tint.a;
 float alpha = mix(film, 1.0, base_layer.a);
 vec3 face = tint.rgb * 0.16 + vec3(rim * 0.2);
 if (base_layer.a > 0.0) {
  face = (mix(tint.rgb * 0.16 * film, base_layer.rgb, base_layer.a) + vec3(rim * 0.2 * film)) / alpha;
 }
 COLOR = vec4(face, (1.0 - smoothstep(-0.65, 0.65, distance)) * alpha);
}
