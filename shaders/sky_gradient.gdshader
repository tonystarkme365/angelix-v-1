shader_type canvas_item;

uniform vec4 top_color = vec4(0.02, 0.04, 0.12, 1.0);
uniform vec4 horizon_color = vec4(0.10, 0.20, 0.45, 1.0);

void fragment() {
    float h = 1.0 - UV.y;
    COLOR = mix(top_color, horizon_color, smoothstep(0.3, 0.9, h));
}
