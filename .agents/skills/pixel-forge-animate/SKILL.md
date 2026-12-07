---
name: pixel-forge-animate
description: Turn frames into a game-ready animation with Pixel Forge, either by importing a downloaded ChatGPT GIF, stabilising ordered PNG frames into a clip, or exporting a sprite sheet + GIF (optionally a Phaser or Godot descriptor). Use for idle loops, flickers, walk cycles and any multi-frame sprite.
---

# Animate with Pixel Forge

Pick the entry point by what you have. All three write into a new output folder
and never overwrite one.

| You have | Command | Needs Aseprite |
|---|---|---|
| A GIF downloaded from ChatGPT | `./forge.sh gif-import anim.gif -o out/<name> -W 64 -H 64 --colors 62` | no (only with `--project`) |
| Ordered PNG frames, same canvas | `./forge.sh clip f0.png f1.png f2.png -o out/<name> --fps 10` | no |
| Frames to ship as a sheet | `./forge.sh animate f0.png f1.png -o out/<name> --fps 12 --game phaser` | yes |
| One drawing plus per-frame edits | `./forge.sh animate --program prog.json -o out/<name>` | yes |

## Notes
- `gif-import`: keep `--colors 62` to preserve the source look; use
  `--profile dead-mall` only when asked to map onto the game palette. Background
  keying is opt-in (`--background-color`) because it can eat outlines. Open the
  generated `review.html` to check playback, frames and transparency.
- `clip`: frames must share one canvas size; it reports QA and a review sheet.
- `animate`: `--library <id>` uses library sprites as frames; `--trim` plus
  `--extrude` gives a compact sheet without bleeding. `--game phaser` writes a
  drop-in descriptor for DEAD MALL (a Phaser game). `./forge.sh godot-frames`
  converts a sheet's JSON for Godot 4.
- Program animation (`--program`): each frame starts from the same shared
  drawing and applies only its own edits; see `docs/PXL-IDEAS.md` and
  `examples/part-flicker.json`.

## Before a batch
Trial one asset first: preview it at game size on the dark floor, and check that
scale and appearance stay stable, feet meet the ground and the loop reads
cleanly. Numeric QA is not visual approval.

More detail: `docs/GIF-WORKFLOW.md`, `docs/CLIP-WORKFLOW.md`.
