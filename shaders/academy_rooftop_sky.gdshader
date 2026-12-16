shader_type canvas_item;

uniform vec4 sky_tint : source_color = vec4(0.72, 0.78, 1.0, 1.0);
uniform float night_strength : hint_range(0.0, 1.0) = 0.0;
uniform float warm_strength : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	float sky_mask = 1.0 - smoothstep(0.33, 0.76, UV.y);
	vec3 day_tint = sky_tint.rgb;
	vec3 night_tint = vec3(0.48, 0.61, 0.92);
	vec3 tint = mix(day_tint, night_tint, night_strength * 0.54);
	tex.rgb = mix(tex.rgb, tex.rgb * tint, sky_mask * 0.5);
	tex.rgb += sky_mask * warm_strength * vec3(0.06, 0.018, -0.015);
	float grain = hash(floor(UV * vec2(420.0, 250.0))) - 0.5;
	tex.rgb += grain * 0.018;
	float star = step(0.9985, hash(floor(UV * vec2(240.0, 128.0))));
	tex.rgb += vec3(star * night_strength * sky_mask * 0.48);
	COLOR = tex;
}
