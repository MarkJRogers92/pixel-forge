---
name: pixel-forge-draw
description: Hand-draw or patch a pixel-art sprite exactly, by writing a Pixel Forge sprite program (JSON) and rendering it locally. Free and deterministic, with no model or credit cost. Use for sketches and concepts, small exact edits to an existing sprite, or when no paid generation should run.
---

# Draw a sprite directly with a sprite program

A sprite program is JSON: canvas size, a palette of single-character keys, and
ops (rect, ellipse, poly, line, pixels, material, light, shade, outline, rim...)
that the renderer turns into exact pixels. Nothing leaves the machine.

## Loop
1. Read the language once: `./forge.sh guide` (full op list, painting passes and
   craft rules). Working examples: `examples/*.json`.
2. Start from the DEAD MALL palette in `profiles/dead-mall.json` (keys `a`-`F`),
   adding at most a few hue-shifted colours. Aim for 3-5 ramps of 3-5 steps each.
3. Write the program, then render with an 8x preview:
   ```bash
   ./forge.sh render sprite.json -o sprite.png --preview sprite@8x.png
   ```
   The JSON output lists `errors` (fix them all) and `qa`.
4. Look at the preview yourself, and judge it at 1x too (see the comparison sheet
   in the `pixel-forge-asset` skill). Fix the biggest problem first: silhouette,
   then light, then detail.
5. `./forge.sh lint sprite.png` until it reports no errors.

## Rules that matter most at 32x32
- Silhouette first: it must read as one solid shape at 1x, filling 60-90% of the
  height, with the subject on the bottom rows if it stands on the floor.
- One light direction (top-left by default); a shadow band on the far side, not a
  dark ring around every edge.
- Use `pixels` rows for faces, eyes and highlights. It is the most precise op.
- No stray single pixels and no text. Leave the background transparent.

## Editing an existing sprite
Set `"base": "current"` in the program and pass `--base existing.png`. The ops
then paint over the existing pixels instead of a blank canvas. Keep the original
untouched: write the result to a new file name.
