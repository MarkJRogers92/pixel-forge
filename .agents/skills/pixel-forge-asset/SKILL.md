---
name: pixel-forge-asset
description: Make, compare, fix and finalize a pixel-art asset for DEAD MALL with Pixel Forge (the preferred GPT reference → RD neural fixer → review → Aseprite route, or competing drafts). Use when asked for a new sprite, prop, enemy or item for the game, to redo or repair one, or to pick between candidate sprites.
---

# Make a DEAD MALL asset with Pixel Forge

Run everything from the repository root. `AGENTS.md` holds the rules and Mark's
art direction; read it first if you have not. Ask before spending credits on a
batch: every `prepare`, `--route` and `repair` call costs.

## 1. Brief → checklist
Write 3-6 `--check`s that must be visible at 1x, for example
`"frayed cord visible at 1x"`, `"clean dark outline, no speckle"`.
No text or letters in the art unless asked; the game renders signs.
Sizes: props are usually 32x48, wide props up to 120x70.

## 2. Generate
Preferred route (one GPT reference, free RD neural fixer, cleanup and QA):

```bash
./forge.sh prepare "<brief>" --project dead-mall -W 32 -H 48 --check "..." --check "..."
```

It prints JSON with a library id and returns `awaiting_visual_review`. When
the subject needs alternatives, use competing drafts instead (4-12 minutes; run
it in the background and read stderr):

```bash
./forge.sh make "<brief>" --project dead-mall -W 32 -H 48 -n 3 --rounds 2 \
  --check "..." --route rd --route pixellab
```

## 3. Review at game size
Never approve from the zoomed view alone. Put the candidates side by side on the
dark mall floor at 1x, 2x and 4x:

```bash
.venv/bin/python .agents/skills/pixel-forge-asset/scripts/compare.py out/compare.png \
  library/<id>/sprite.png library/<id>/work/draft_1.png other.png
```

Open `out/compare.png` and judge by the 1x row: can you tell what it is? Is the
outline clean, with no stray pixels? Is the one defining cue obvious?

## 4. Fix, never repaint
- One concrete problem: `./forge.sh repair <library-id> "<focused fix>"` (one
  Claude Opus patch into a new library item), then review again.
- Small manual changes: `./forge.sh open <library-id> --editor aseprite`, edit,
  then `./forge.sh from-aseprite <file.aseprite> --name "<asset edited>"`.

## 5. Check and finish
```bash
./forge.sh lint library/<id>/sprite.png   # fix every error (strays); 100 = clean
```
An outline warning caused by a deliberate soft floor shadow is fine. Finals go
to `~/Desktop/art/finals/<name>.png` plus an `@8x` nearest-neighbour preview.
Never overwrite there: pick a new name. Never write into the game repo
(`~/code/90s`) unless Mark asks to implement the art.

More detail: `docs/FIXER-WORKFLOW.md`, `docs/WORKFLOW.md`, `docs/PROMPT-BIBLE.md`.
