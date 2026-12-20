# Character runtime and weapon metadata

## Runtime contract
- CharacterVisual renders one AnimatedSprite2D layer per equipment slot.
- A directional atlas has 32 columns (animation frames) and 32 rows (facing directions).
- Direction index 0 is east; indices increase clockwise in screen coordinates.
- Each layer shares a fixed frame size and pivot. Layer order is controlled by z_index.
- Missing manifests are intentionally ignored by the player; the prototype remains playable with its temporary debug silhouette.

## Manifest
The example manifest is a schema template only. Atlas paths must point to real PNGs before the loader is enabled for production. Run:

    python tools/validate_character_assets.py assets/characters/player_manifest.example.json

The example currently references placeholder atlas paths, so validation is expected to report missing files until actual art is supplied.

## Weapon data
WeaponProfile stores fire cadence, magazine/reload values, damage, projectile speed and optional per-direction muzzle/casing offsets. Arrays must contain either zero or 32 entries. Empty arrays use a deterministic directional fallback, suitable only for prototyping. Production coordinates must be measured from the final aligned weapon atlases.

WeaponMounts converts configured local offsets into positions relative to the character origin. Keep the character visual unrotated when using directional sprites; facing is represented by the 32-way atlas selection.

## Validation limits
The Python validator checks manifest structure, referenced files, PNG dimensions and presence of alpha. It does not infer visual pivots, detect duplicated frames, or measure muzzle/ejection points. Those require real art and visual review.


## Persistent combat marks
The level creates one PersistentEffects manager. Spent casings, bullet impacts, blood stains and explosion scorch marks are procedural nodes without a lifetime; they remain until the current level is reloaded. Grenade and explosive weapon code should call PersistentEffects.create_explosion(world_position, radius, damage) to leave a scorch mark and apply radial damage. These placeholders can later be replaced by decal textures without changing the gameplay call sites.
