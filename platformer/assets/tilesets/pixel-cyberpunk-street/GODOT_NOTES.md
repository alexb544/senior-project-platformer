# Godot 4 setup notes (sample run-tested in Godot 4.7.2 headless; TileSet/Tiled import steps are notes only)

`godot/` is a tiny sample project (project.godot, main.tscn, cast.gd). It was run headless in Godot 4.7.2 for the 1.2.3 release check (scene instantiates, 70 animations build, no errors); treat it as a starting point.

## Pixel-perfect import
- Project Settings > Rendering > Textures > Default Texture Filter = Nearest (the sample sets `textures/canvas_textures/default_texture_filter=0`). Disable mipmaps and compression on the PNGs (Import dock: Mode Lossless, Mipmaps off).
- Render at an integer scale (viewport 640x360 stretched 2x or 1280x720 at 4x of 320x180, stretch mode `viewport`, scale mode `integer`).

## Tilesets
- `tiles.png`: TileSet with a TileSetAtlasSource, texture region size 16x16, 32 columns. Tile ids in `ids.json` are the Tiled ids: atlas coords = (id % 32, id / 32).
- `objects.png`: 16x16 cells (24 columns); a multi-cell object `name` with size w x h occupies cells starting at `ids.json -> objects.tsx -> name -> id`, row-major. Easiest in Godot: add each object as one big atlas tile (size w x h in the TileSetAtlasSource) or as Sprite2D with `region_rect`.
- Animated sprites end with `_f0.._f3` (frame time in `objects.tsx`/`tiles.tsx`). Use AnimatedTexture, an AnimatedSprite2D, or an AtlasTexture-per-frame SpriteFrames as `cast.gd` does for characters.
- Tiled maps (`maps/*.tmx`): Godot has no built-in TMX importer; use a Tiled importer addon (for example YATI or the Tiled Importer plugin from the Asset Library; compatibility with these maps is untested) or export the maps to JSON from Tiled.

## Characters
- `characters.png`: 21 columns x 14 rows of 64x32 cells (figure centred on x = 32, feet on the bottom pixel rows; 21+ px of room on each side for lunges and knock-backs); frames 0-5 walk, 6-9 idle, 10-13 attack, 14-15 hurt, 16-20 death (all face right; flip_h for left). `cast.gd` shows the SpriteFrames construction. Suggested fps: walk 9, idle 4.5, attack 11, hurt 6, death 7 (no loop).
- Feet rest on the bottom pixel row (31) in most walk/idle frames (a few use row 30); use an offset of (0, -16) with a centred AnimatedSprite2D to stand on a tile edge.

## Glow, bloom and light cones
- The `bloom_*` sprites (alpha ladders, 4 steps) and `cone_*` sprites are meant for a Sprite2D/TileMap layer above the world with `CanvasItemMaterial.blend_mode = Add` (or leave as normal alpha: they are authored to look right either way).
- Emissive pixels use exact palette colours (cyan 2ff3ff, magenta ff2fb0, yellow ffe94a, violet 9a5cff, green 4dff9a, orange ff8a2f, red ff3a4a). A WorldEnvironment with Glow enabled (Additive blend, HDR 2D on, bloom 0.05, HDR threshold about 0.8) blooms them; the sample creates this in code.
- Night ambient used in the previews is a CanvasModulate colour of about (0.80, 0.78, 0.92) on the world layers (not on characters or emissive tiles).
- Wet-street reflections and rain in the previews are a script post-process in `render.py` of the build (not shipped as an engine effect): in Godot use a `Light2D`/shader mirror below the ground line, or just the `puddle_*` tiles and the `rain` tiles.
