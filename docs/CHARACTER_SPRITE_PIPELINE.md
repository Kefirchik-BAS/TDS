# Character sprite and animation pipeline

## Active runtime: Top Down Survivor

The game currently uses the imported original PNG sequences in `assets/characters/top_down_survivor/source/Top_Down_Survivor`. The runtime adapter is `scripts/sprite_character.gd`; it creates synchronized upper-body and feet AnimatedSprite2D layers and is used by both the player and enemies.

The source is organized as individual numbered frames, not a directional atlas:
- Feet: idle (1 frame), walk (20), run (20), strafe left (20), strafe right (20).
- Weapon-specific upper-body sequences: idle (20), move (20), reload (20 for rifle/shotgun; 15 for handgun), shoot (3), melee attack (15), where provided.
- Current default weapon art: rifle.
- Runtime animation mapping: idle → idle; walk/run → upper-body move plus matching feet loop; shoot/reload → corresponding upper-body action plus idle feet.
- The supplied source has no dedicated hit-reaction animation. The runtime therefore returns to the authentic idle pose for hit feedback rather than inventing a fake hit sequence.

Keep original source filenames and numeric ordering. Do not pad short actions by duplicating frames. Do not assume all weapon families have identical action counts.

## Layer alignment and orientation

The upper-body and feet images are separate transparent PNGs with different canvas dimensions. They must be treated as two layers, not merged by resizing or cropping. The current runtime uses a single feet offset constant in `sprite_character.gd`; this is an initial alignment value and must be visually checked in the running game before being considered final. The source Spine editor files are preserved separately, but they are not exported Godot skeleton data.

The source artwork faces screen-right. The runtime rotates the layered character toward the aim/facing vector. Keep both layers under the same parent so they rotate together.

## Future modular equipment

The Spine archive contains separate body parts and equipment attachments. It may support more flexible equipment layering after a valid Spine export is obtained and its runtime compatibility is confirmed. Do not treat the editor `.spine` project as a Godot-ready skeleton.

The former 32-direction, 32-frame atlas contract is not the layout of the current source. It may be used for a future replacement asset pipeline only after a real conversion and visual validation. Do not generate fake 32×32 atlases by duplicating or stretching the supplied frames.

## Attribution

Top Down Survivor by Riley Gombart, CC BY 3.0. Preserve author credit and license while any of these source sprites remain in the project or its builds. See `assets/characters/README.md`.
