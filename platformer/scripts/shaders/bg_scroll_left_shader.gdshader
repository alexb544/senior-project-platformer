shader_type canvas_item;

uniform float scroll_speed = 20.0;
uniform bool pixel_snap = true;

void fragment() {
	// How much UV.x changes across one on-screen pixel.
	float uv_per_px = abs(dFdx(UV.x));

	float offset = TIME * scroll_speed * uv_per_px;
	if (pixel_snap) {
		offset = floor(offset / uv_per_px) * uv_per_px;
	}

	vec2 uv = vec2(fract(UV.x + offset), UV.y);
	COLOR = texture(TEXTURE, uv);
}