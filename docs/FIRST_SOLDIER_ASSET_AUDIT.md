# First Soldier Asset Audit

Date: 2026-12-19

## Source materials inspected

Three user-provided images were inspected:
- Two composite sprite-sheet-style presentation boards (1536x1024 each).
- One isolated soldier render (1214x1296, RGBA).

## What is usable now

The isolated soldier image has a genuine alpha channel. It has been cropped to its non-transparent bounds and centered on a 1024x1024 transparent canvas as a visual reference. The prepared PNG and original sources are packaged in the accompanying local asset-preparation archive; they are not yet committed as binary files in this repository.

## Important limitations of the two composite boards

The boards are presentation layouts, not production atlases:
- They contain labels, panel borders, examples and decorative backgrounds.
- They do not provide a verifiable uniform 32-column by 32-row atlas per animation.
- The displayed direction labels/samples are insufficient to establish all 32 directions.
- Rows labeled Idle, Walk, Run, Shoot, Reload, Hit and Weapon Swap are visual previews, not verified 32-frame sequences.
- Equipment examples are not isolated, aligned layer atlases with a shared pivot and fixed cell bounds.
- Muzzle flash, tracer, shell and weapon-point illustrations are not precise per-direction coordinate data.

No missing frames have been fabricated, duplicated, or represented as complete.

## Next production steps

1. Produce a clean base body in the exact top-down camera and scale used by the game.
2. Produce independently aligned layers: body, clothing, legs gear, armor, headgear, backpack, weapon_back and weapon_hands.
3. Lock a common canvas size, pivot and frame bounds.
4. Create actual directional animation frames and validate atlas dimensions before connecting them to CharacterVisual.
5. Define muzzle and casing ejection anchors per weapon and direction, then test them in Godot.

## Current status

The supplied images are accepted as visual references. They are not yet suitable for direct runtime import as character animation atlases.
