shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.2, 0.6, 1.0, 1.0);
uniform float split_y = 12.0; // Adjust this pixel height in the Inspector

varying float local_y;

void vertex() {
	local_y = VERTEX.y;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec4 final_color = mix(top_color, bottom_color, step(split_y, local_y));

	// Keep the gradient only for the white fill pass; preserve shadow/outline passes
	if (distance(COLOR.rgb, vec3(1.0)) < 0.01) {
		COLOR = vec4(final_color.rgb, base.a * final_color.a * COLOR.a);
	} else {
		COLOR = vec4(COLOR.rgb, base.a * COLOR.a);
	}
}
