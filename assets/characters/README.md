# Character art assets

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
