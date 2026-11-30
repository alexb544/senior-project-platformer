# PROVENANCE - Pixel Cyberpunk Street Tileset 1.2.3

Release-candidate record: what made the files in this pack and under which terms. Checked against the build sources on the build machine (grep for network access, model weights, font and image inputs).

## Art and code
Every sprite, tile, object, character and map is drawn by the Python generator (`tools/` and the project's `art_*.py`; Pillow + numpy). 5x7 sign lettering is a hand-coded glyph table. Text in `previews/` was rendered with the Ninefold pixel font, an original font made by the same author (see Fonts); no font file is shipped.
- Generation: procedural Python 3.12 code written with AI assistance (Claude). No image-generation or other ML model was run, no model weights, LoRAs or datasets were used, and no external or downloaded artwork, textures, sprites or reference images were read by the generator (the only images it opens are its own outputs).
- Libraries used at build time (not bundled in the zip): Pillow 13.0.0 (HPND licence), NumPy 2.5.4 (BSD-3-Clause), standard-library xml.etree / zipfile / json.
- Licence of the files: see LICENSE.txt (commercial use allowed, no resale or redistribution of the files, no warranty).

## Fonts
- Shipped: none (no font files in the zip, verified).
- Preview/cover text: Ninefold Regular/Bold, an original pixel font made by the pack author (own product; its licence forbids redistributing the font files, which are not included; rendered text in images is within its licence).

## External assets
None. No CC0/CC-BY/third-party sprites, tiles, sounds, palettes or code snippets are included. (A fixed palette is defined in the generator code; it is not copied from a named public palette.)

## Open items
- None known. Ninefold is the author's own font, so rendered preview text carries no third-party rights.

