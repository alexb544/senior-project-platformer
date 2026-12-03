shader_type canvas_item;

// Scroll speed in screen pixels per second (based on your 640x360 base resolution).
uniform float scroll_speed = 20.0;
// Moves in whole-pixel steps so pixel art stays crisp instead of shimmering.
uniform bool pixel_snap = true;

void fragment() {
	// How much UV.x changes across one on-screen pixel.
	float uv_per_px = abs(dFdx(UV.x));

	float offset = TIME * scroll_speed * uv_per_px;
	if (pixel_snap) {
		offset = floor(offset / uv_per_px) * uv_per_px;
	}

	// Sampling further right over time makes the image move left.
	// fract() wraps it back to the start for the loop.
	vec2 uv = vec2(fract(UV.x + offset), UV.y);
	COLOR = texture(TEXTURE, uv);
}