# Modular character sprites and animation pipeline

The project uses scripts/character_visual.gd as a layered 2D compositor. Body, armor, backpack, helmet, arms and weapon are authored independently. Do not bake every equipment and weapon combination into a separate sheet.

## Runtime API
- set_layer_texture(layer_name, texture_path, Vector2i(128, 128), layout, z_index, offset)
- equip_layer(...) / remove_layer(layer_name)
- set_layer_visible(layer_name, visible)
- play_state(idle, walk, run, hit, shoot, reload)
- set_facing_from_vector(direction)
- play_hit()

Each layout entry has row, frames, fps and loop. Frames are read left-to-right from a horizontal atlas row. Directional clip names use state_direction, e.g. walk_south_east. If absent, the compositor tries the generic state.

## Asset contract
- Initial frame canvas: 128x128 px, transparent PNG, identical pivot on every layer.
- Eight directions; see assets/character/animation_catalog.json.
- Suggested clips: idle 8 frames at 8 fps; walk 8 at 12 fps; run 10 at 15 fps; hit 5 at 18 fps; shoot 4 at 18 fps; reload 10 at 12 fps.
- Armor and clothing layers must share body timing and directional layout.
- Weapons are separate layers. Document muzzle, grip and support-hand anchors per weapon profile.
- Use distinct arm poses for pistols, rifles, shotguns and heavy machine guns. Reuse timing, not necessarily the same artwork.
- Avoid combinatorial sheets. Compose layers at runtime; author special pose sets only when an item materially changes handling or silhouette.

## Folder convention
assets/character/base/body.png
assets/character/base/legs.png
assets/character/base/arms_one_hand.png
assets/character/base/arms_two_hand_rifle.png
assets/character/armor/
assets/character/helmets/
assets/character/backpacks/
assets/character/weapons/pistol_01.png
assets/character/weapons/rifle_01.png
assets/character/weapons/shotgun_01.png
assets/character/weapons/machine_gun_01.png

No production art is included yet. The current procedural character remains visible until atlases are added and registered.