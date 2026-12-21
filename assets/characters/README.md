# Character art assets

## Current source asset attribution

The imported `top_down_survivor` source sprites are from **Top Down Survivor** by **Riley Gombart**, licensed under **CC BY 3.0** ([license text](https://creativecommons.org/licenses/by/3.0/)). Preserve this attribution anywhere these assets are distributed or used. Keep it until every asset from this source has been replaced or redrawn. Do not imply that the original artwork was created for TDS.

This directory contains modular character atlases. Keep source art separate from generated/imported Godot resources.

## Naming

Use lowercase snake_case and stable equipment IDs:

- `base/operative_body_idle.png`
- `base/operative_body_walk.png`
- `base/operative_body_run.png`
- `base/operative_body_hit.png`
- `armor/plate_carrier_mk1_idle.png`
- `weapons/rifle_556_idle.png`

Each animation atlas is a 32-column by 32-row grid: columns are animation frames (0–31), rows are facing directions (0–31). The initial target cell size is 96×96 px; use 64×64 for lightweight props or 128×128 only when the art genuinely needs the extra detail.

Do not commit placeholder or generated test art as final character art. The renderer and manifest format are ready for production assets.

## Building an atlas from individual frames

The assembler accepts transparent PNG frames arranged by direction and frame index:

```text
source_frames/
  d00/000.png ... d00/031.png
  d01/000.png ... d01/031.png
  ...
  d31/000.png ... d31/031.png
```

Run:

```bash
python3 tools/assemble_character_atlas.py \
  --input source_frames \
  --output assets/characters/operative/base/operative_body_idle.png
```

The default output is 3072×3072 RGBA (96×96 cells). Every direction must contain exactly the indexed frames from 000.png through 031.png, and every image must have the same dimensions. The tool converts inputs to RGBA and never crops or resizes them, preserving the shared pivot and canvas.

For a non-production miniature test, dimensions can be overridden with `--frame-width`, `--frame-height`, `--directions`, and `--frames`. Production manifests remain fixed at 32 directions and 32 frames.
