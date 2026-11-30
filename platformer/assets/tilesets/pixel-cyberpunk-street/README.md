# Pixel Cyberpunk Street Tileset (16x16), v1.2.3

Side-view 16x16 pixel-art cyberpunk city street kit: 640 single-tile entries, 298 multi-cell objects, 14 characters with full 5-clip animation sets (294 frames), 4 hand-placed maps, 69 colours in tiles/objects (neon on dark violet), 587 more in the shaded characters.

## Contents
- `tiles.png` + `tiles.tsx`: 512x400 atlas, 32 columns, stable ids (append-only), `name`/`category` properties, tile animations, Wang sets for the 8 wall styles.
- `objects.png` + `objects.tsx`: 384x2864 atlas of multi-cell objects (signs, shopfronts, vehicles, street furniture, light FX...). Animated objects are stored as `<name>_f0.._f3`; the .tsx animates every cell. `ids.json` lists all ids and sizes.
- `characters.png` + `characters.tsx`: 1344x448, 64x32 frames, 21 per row: 0-5 walk, 6-9 idle, 10-13 attack, 14-15 hurt, 16-20 death; facing right (flip for left; `sprites/characters/*_left_*.png` are pre-flipped sheets). One Tiled animation per clip.
- `sprites/characters/`: per character and clip an animated GIF (70 GIFs), a 21-frame sheet and pre-flipped left sheets. `sprites/<category>/*.png`, `sprites/multi_tile/<category>/*.png`: every tile and object as its own PNG.
- `backgrounds/`: 3 horizontally tileable parallax PNGs (sky, far skyline, mid skyline).
- `maps/`: 4 hand-placed maps (`street_showcase`, `neon_district`, `back_alley`, `rooftops`): .tmx, .png (lit preview, frame 0) and 24-frame animated .gif (rain, flicker, hover traffic, characters).
- `previews/`: integer-scale cover, screenshots, `cast_all_animations.gif`.
- `godot/` + `GODOT_NOTES.md`: Godot 4 sample/setup notes (run-tested headless in Godot 4.7.2, see Notes). `TILED_CHECK.txt`: output of `check_tiled.py` (Tiled parse + gid check).

## Measured table (script-counted)
| item | count |
|---|---|
| single-tile entries (incl. animation frames) | 769 |
| single-tile entries (animations counted once) | 640 |
| multi-cell sprites (incl. animation frames) | 693 |
| multi-cell objects (animations counted once) | 298 |
| animated sets (1x1 + multi-cell) | 172 |
| wall autotile styles x tiles | 8 x 47 (47-blob) |
| neon text signs / vertical signs / icon signs / big 5x7 signs | 26 / 7 / 30 / 8 |
| vehicles (distinct entries incl. colourways) | 52 = 26 facing right + 26 facing left (`_L`) |
| light FX sprites | 63 (54 bloom halos in 6 colours, 9 light cones in 3 colours) |
| characters (10 humanoids + 4 robots/animals) | 14, 21 frames each = 294 frames (6 walk, 4 idle, 4 attack, 2 hurt, 5 death) |
| character animation clips | 70 |
| pickups/items | 33 |
| colours used (measured, opaque pixels) | 628 distinct in total: 69 in tiles/objects (neon palette) and 587 in characters (shading ladders); 28 colours occur in both |
| individual sprite PNG files | 1546 |
| total distinct assets (tiles + objects + characters) | 952 |

### Sample maps (hand-placed; counts from the build script)
| map | size (tiles) | placed objects | light sprites | dressing tiles (windows, decals, pipes, fx) | characters |
|---|---|---|---|---|---|
| street_showcase | 40x20 | 57 | 20 | 74 | 8 |
| neon_district | 80x26 | 116 | 35 | 232 | 14 |
| back_alley | 48x26 | 69 | 20 | 213 | 8 |
| rooftops | 64x26 | 51 | 22 | 124 | 11 |

### Single tiles by category
| category | count |
|---|---|
| wall_autotile | 376 |
| street | 25 |
| floor | 24 |
| bgwall | 12 |
| window | 18 |
| platform | 23 |
| pipe | 41 |
| decal | 40 |
| fx | 92 |
| neon_sign_1x1 | 80 |
| props | 5 |
| item | 33 |

### Multi-cell sprites by category (animation frames counted separately)
| category | count |
|---|---|
| neon_sign | 332 |
| hologram | 32 |
| street_furniture | 63 |
| interior | 41 |
| rooftop | 17 |
| building | 13 |
| door | 14 |
| props | 12 |
| vehicle | 94 |
| glow | 12 |
| light_fx | 63 |

## Notes
- Known limits (measured): `tiles.tsx` ids 769-799 are 31 blank padding slots at the end of the atlas. Character cells are 64x32 (figure centred on x = 32, at least 2 transparent columns on each side in all 294 frames, measured). Feet rest on the bottom pixel row (31) in most walk/idle frames.
- Scale: 16 px tiles, storey = 3 tiles, door = 2 tiles, shopfront = 3 tiles, car = 4x2 tiles, character frames 64x32 (2 tiles tall, about 26 px figures).
- Vehicles: the base name faces right, `<name>_L` faces left (mirrored with lettering re-drawn: POLICE/NEON/FREIGHT read correctly). No wheel animation.
- Character shading: 4-step hue-shifted ladder per material (highlight, base, shade, deep), cyan rim light on the right edge, magenta on the left, emissive bits (visors, blades, beams) carry a 2-step bloom ring. Silhouettes differ on purpose (coat tails, riot shield, tall toque, box backpack, arm cannon, hood, bell-bottoms, four-legged and flying robots).
- Lighting in the previews: night ambient, `bloom_*` and `cone_*` sprites (they are in each map's `glow` layer), emissive bloom, wet-street reflections and rain are all quantised to 4 steps with a 4x4 Bayer matrix. The glow layer is in the .tmx; the ambient, emissive bloom, reflections and rain are a build-script post-process shown in the .png/.gif previews (see GODOT_NOTES.md for engine equivalents).
- Wall autotile mask bits in the name (`wall_<style>_m<mask>`): N=1 E=2 S=4 W=8 NE=16 SE=32 SW=64 NW=128 (47-blob, corners only when both neighbours are set).
- Tiled: `check_tiled.py` parses every .tsx/.tmx, verifies image sizes, animation/wang ids, gid ranges, blank-cell references and re-renders each .tmx from the gids and atlases alone, comparing it pixel-for-pixel with the scene (result in `TILED_CHECK.txt`: PASS). The Tiled application itself, Unity and Unreal were not run; a second independent parser re-validated all .tsx/.tmx (0 errors). Release check (Godot 4.7.2 stable, macOS arm64, headless, `godot/` opened as the project): `main.tscn` instantiates and runs, 14 characters x 5 clips = 70 animations / 294 frames build from `characters.png` with 0 regions outside the sheet and 0 empty frames, the glow WorldEnvironment is created, `street_showcase.png` loads. NOT tested: Godot 3, Unity, Unreal, the Tiled application, any Tiled importer add-on, visuals (headless), tile/object atlases inside a Godot TileSet.
- Made with procedural Python/Pillow/numpy code written with AI assistance. No image-generation models were used.
