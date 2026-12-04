shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float amount : hint_range(0.0, 1.0, 0.01) = 0.2;
uniform float speed : hint_range(0.1, 5.0, 0.1) = 1.0;

float random(vec2 uv) {
	return fract(sin(dot(uv.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
	vec2 uv = UV + fract(TIME * speed);
	vec4 screen = texture(screen_tex, SCREEN_UV);
	float n = random(uv);

	// Note: Multiplying screen by vec4(..., amount) makes the entire screen semi-transparent.
	// If you want to blend noise onto the screen, use mix() instead:
	COLOR = mix(screen, vec4(vec3(n), screen.a), amount);
}
