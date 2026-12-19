# Character sprite and animation pipeline

## Rendering contract

The character renderer uses independent layers. Every layer shares the same direction index and animation state, so armor and weapons stay registered to the body without baking every equipment combination into a separate sprite sheet.

- Directions: 32, clockwise from east, 11.25° per step.
- Frames: 32 per animation and direction.
- Animation IDs: `<state>_d00` through `<state>_d31`.
- Atlas layout: 32 columns (frames) × 32 rows (directions).
- Frame rate is independent of frame count. Suggested starting rates: idle 12 fps, walk 24 fps, run 30 fps, hit 24 fps (non-looping).
- Layers use consistent canvas dimensions, pivot/origin, and frame bounds.

## Layer order

Suggested z-order, adjusted for the game's top-down sorting:

| Layer | Purpose |
|---|---|
| body | Base body silhouette |
| clothing | Uniform and clothing details |
| legs_gear | Boots, knee pads, lower-body equipment |
| armor | Plate carrier and armor |
| headgear | Head, helmet, face covering |
| backpack | Backpack and rear equipment |
| weapon_back | Slung weapon |
| weapon_hands | Active weapon and hands |
| muzzle_fx | Muzzle flash and transient effects |

For items that need to pass behind and in front of the torso, split them into rear/front layers rather than relying on a single overlay.

## Asset layout and memory

Store one atlas per animation per equipment layer, rather than a single enormous atlas containing every state. Each atlas is 32 frames wide and 32 directions high. At 96×96 pixels per frame, one atlas is 3072×3072; at 64×64 it is 2048×2048. Keep frame size consistent across all layers of one character.

Load only the states required by the current character and equipment. Avoid eagerly loading every weapon and armor variant. Godot's resource cache reuses loaded textures; when implementing a larger roster, add explicit loadout-level preloading and release unused loadouts between encounters. For Web builds, start with 64×64 or 96×96 atlases and profile memory before adopting 128×128.

## Runtime integration

`CharacterVisual.add_animation_atlas(layer_name, state, texture_path, frame_size, fps, loops, z_index, offset)` adds one state atlas to a layer without removing its other states. Call it for each available state. The older `set_layer_texture` API remains supported for legacy single-row layouts and combined atlases. To load a JSON loadout, create a `CharacterVisual` node and call `CharacterAssetLoader.apply_manifest(visual, "res://assets/characters/operative/manifest.json")`. Atlas paths are resolved relative to the manifest. The checked-in `player_manifest.example.json` is a schema example; its art paths are intentionally placeholders until production PNGs are delivered.

The renderer preserves animation progress when changing direction, preventing the animation from snapping back to frame zero during aim rotation. The existing `play_state`, `play_one_shot`, `play_hit`, `equip_layer`, and `remove_layer` interfaces remain available.

## Initial animation set

1. `idle` — relaxed breathing and subtle weight shift.
2. `walk` — grounded gait, weapon sway and foot contact.
3. `run` — faster gait, stronger torso lean and equipment movement.
4. `hit` — directional flinch; non-looping.
5. Next pass: `shoot`, `reload`, `weapon_swap`, `crouch_idle`, `crouch_walk`, `death`.

Weapon families should share the same body animation contract but use separate weapon/hand overlays and state variants: `pistol`, `rifle`, `shotgun`, `machine_gun`. Do not multiply the base body atlases by every weapon model. Add only the poses or overlays that materially differ.

## Art production requirements

- Render all 32 views from a consistent camera, orthographic projection, lighting setup, scale and character pivot.
- Use the same silhouette and pixel bounds across directions.
- Keep transparent backgrounds and avoid per-frame crop-to-content; this prevents visual jitter.
- Keep the feet/contact point aligned to one pivot in every frame.
- Export PNG atlases with alpha. Do not bake weapon muzzle flashes into body frames.
- Validate a full 32-direction turntable and all four base loops before producing armor variants.
