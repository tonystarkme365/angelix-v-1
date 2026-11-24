shader_type canvas_item;

uniform sampler2D bubble_texture;
uniform float fog_density : hint_range(0.0, 1.0) = 0.35;
uniform vec4 fog_color : source_color = vec4(0.92, 0.94, 1.0, 0.88);
uniform float edge_softness = 0.18;
uniform float noise_scale = 0.025;
uniform float time_speed = 0.4;
uniform float opacity = 0.95;
uniform float glow_intensity : hint_range(0.0, 1.0) = 0.15;

varying vec2 uv;

float fog_noise(vec2 p) {
    vec2 n = fract(p * 0.5);
    return fract(sin(dot(n, vec2(12.9898, 78.233))) * 43758.5453);
}

float smooth_edge(float d, float softness) {
    return smoothstep(0.5 - softness, 0.5 + softness, d);
}

void fragment() {
    vec4 base = texture(bubble_texture, uv);
    
    // Distance from center for edge softening
    float dist = length(uv - 0.5) * 2.0;
    float edge = smooth_edge(dist, edge_softness);
    
    // Procedural fog noise with multiple octaves
    float noise1 = fog_noise(uv * noise_scale + TIME * time_speed);
    float noise2 = fog_noise(uv * noise_scale * 2.0 + TIME * time_speed * 0.7) * 0.5;
    float noise3 = fog_noise(uv * noise_scale * 4.0 + TIME * time_speed * 0.3) * 0.25;
    float noise = noise1 + noise2 + noise3;
    
    // Fog intensity varies with distance from center
    float fog = fog_density * (1.0 - dist * 0.7) * (0.4 + 0.6 * noise);
    
    // Subtle color variation in fog
    vec3 dynamic_fog_color = mix(fog_color.rgb, vec3(1.0, 0.95, 0.85), sin(TIME * 0.5) * 0.1);
    
    // Foggy color blend
    vec3 final_color = mix(base.rgb, dynamic_fog_color, fog);
    
    // Subtle glow at edges
    float glow = glow_intensity * (1.0 - dist) * (1.0 + sin(TIME * 2.0) * 0.3);
    final_color += vec3(glow * 0.5, glow * 0.6, glow * 0.4);
    
    // Alpha with edge fade and fog transparency
    float alpha = base.a * opacity * (1.0 - edge * 0.4) * (1.0 - fog * 0.15);
    
    COLOR = vec4(final_color, alpha);
}