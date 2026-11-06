shader_type canvas_item;

uniform vec2 original_image_size = vec2(400.0, 300.0);
uniform vec2 crop_size = vec2(400.0, 288.0);

uniform float horizontal_tile_count = 10.0;
uniform float tile_scale = 1.0;

uniform vec2 direction = vec2(1.0, 1.0);
uniform float speed : hint_range(0.0, 1.0) = 0.05;

void fragment() {
    vec2 screen_pixel_size = 1.0 / TEXTURE_PIXEL_SIZE;
    vec2 base_uv = UV * (screen_pixel_size / crop_size) * tile_scale;

    float vertical_tile_count = horizontal_tile_count * (crop_size.y / crop_size.x);
    vec2 perfect_grid_ratio = vec2(horizontal_tile_count, vertical_tile_count);

    vec2 grid_uv = base_uv * perfect_grid_ratio;
    vec2 offset = TIME * speed * normalize(direction);
    vec2 wrapped_local_uv = fract(grid_uv + offset);

    vec2 local_crop_uv = wrapped_local_uv / perfect_grid_ratio;
    vec2 final_pixel = local_crop_uv * crop_size;
    vec2 final_uv = final_pixel / original_image_size;

    COLOR = texture(TEXTURE, final_uv);
}
