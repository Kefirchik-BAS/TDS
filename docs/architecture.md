# TDS architecture and audit

## Audit scope

Reviewed the current Godot project configuration, main scene, gameplay scripts, character/weapon systems, audio manager, asset tooling and the GitHub Actions Web build workflow.

The audit is static. A successful CI run verifies the configured import/export and script-validation pipeline; it does not prove that every gameplay interaction or visual effect behaves correctly at runtime.

## Module map

```text
scenes/
  main.tscn                 Entry scene
scripts/
  player_movement.gd        Player world-axis locomotion and footsteps
  player_health.gd          Player health, death state and invulnerability
  weapon_inventory.gd       Per-weapon loaded/reserve ammunition pools
  enemy_perception.gd       Guard field-of-view and line-of-sight queries
  enemy_combat.gd           Guard projectile and muzzle-effect creation
  main.gd                   Session composition, actor spawning, session counters
  arena_builder.gd          Arena geometry, props, surface regions, lighting
  player.gd                 Player actor composition, visuals and combat orchestration
  weapon_catalog.gd         Central weapon tuning data
  weapon_profile.gd         Runtime weapon profile and directional anchors
  weapon_mounts.gd          Local-to-world muzzle / casing anchor conversion
  enemy.gd                  Guard AI, detection, attacks and death lifecycle
  bullet.gd                 Projectile travel and impact resolution
  weapon_effect.gd          Muzzle flash, tracer and physical casing behavior
  persistent_effects.gd     Persistent combat marks and radial explosion damage
  audio_manager.gd          Positional audio and ambience
  sprite_character.gd       Top Down Survivor animation renderer
  character_visual.gd       Layered directional character renderer
  character_asset_loader.gd Manifest-driven character asset loading
  factory_object.gd         Static / destructible arena props
  persistent_mark.gd        Persistent decal drawing
  arena_grid.gd             Floor grid drawing
ui/
  hud.gd                    Status HUD, pause, debug and test shortcuts
assets/
  characters/               Source sprites and character assets
  audio/                    Recorded sounds and license notices
  vfx/                      Shared visual effect textures
tools/
  validate_character_assets.py
  assemble_character_atlas.py
  test_*.py                 Asset-tool unit tests
.github/workflows/
  deploy-web.yml            Import, validation, Web export and Pages deploy
```

## Changes in this refactoring branch

### 1. Arena construction extracted

The previous `main.gd` mixed session lifecycle with a large block of static map construction. Static arena work now lives in `ArenaBuilder`:

- floor and grid setup;
- building shells, walls and occluders;
- industrial props and placement overlap checks;
- surface-material regions;
- local industrial lights.

`main.gd` now creates the builder and remains responsible for session composition, player/enemy spawning, kill tracking and restart behavior.

### 2. Weapon configuration centralized

Weapon statistics previously lived inside a `match` statement in `player.gd`. `WeaponCatalog` is now the single place defining rifle, pistol and knife tuning. The player retains runtime state such as loaded ammunition, reserve ammunition, cooldowns and reload progress.

### 3. Player locomotion and health extracted

- `PlayerMovement` now owns world-axis movement, speed selection and footstep cadence; `player.gd` consumes its movement result for animation.
- `PlayerHealth` now owns health, death and invulnerability timing. The player actor retains compatibility properties and remains responsible for hit presentation, blood marks and the `died` signal.

### 4. Guard perception and firing extracted

- `EnemyPerception` performs range, field-of-view and wall line-of-sight checks.
- `EnemyCombat` creates guard projectiles and muzzle effects. The enemy AI still decides when to patrol, pursue and fire.

### 5. Weapon ammunition state extracted

- `WeaponInventory` owns the independent loaded/reserve ammunition pools for rifle, pistol and knife.
- The player actor exposes compatibility properties used by the HUD while inventory state is stored in the dedicated component.

### 6. Documentation corrected

The previous README described procedural sound synthesis and claimed recorded samples and weapon variety were absent. It also omitted current controls and systems. The README now reflects the implemented code and explicitly distinguishes CI validation from gameplay testing.

## Audit findings / remaining refactoring work

### High priority

1. **Player actor is still a large coordinator.** Locomotion, health and ammunition storage are extracted, but input, weapon switching, firearm firing, melee, reload, visual orchestration, surface audio and effect spawning remain in `player.gd`. Extract the remaining combat workflow while preserving the player as the composition root.
2. **Enemy AI owns too many concerns.** Perception queries and projectile creation are extracted, but patrol/pursuit decisions, damage, corpse creation, drawing and audio still share `enemy.gd`.
3. **HUD owns debug actions.** Move debug shortcuts and test commands behind a debug controller so the HUD only presents state and emits UI intent.
4. **Scene composition is runtime-generated.** The arena is now isolated, but actor setup and service creation should gradually move to explicit scene composition / factories.

### Medium priority

5. **Two character rendering paths coexist.** `SpriteCharacter` renders the currently used Top Down Survivor sequences; `CharacterVisual` and `CharacterAssetLoader` provide a separate manifest-driven layered renderer. Define one stable visual interface and avoid initializing unused systems.
6. **Weapon anchors are partly hard-coded.** Move per-weapon source dimensions, muzzle and ejection-port anchors into weapon resources/metadata. Validate anchors against source PNGs and a runtime screenshot before tuning them.
7. **Surface lookup is coupled to the current scene.** Introduce a small surface-query service/interface rather than having actors query methods on the scene root.
8. **Audio calls use string names and dynamic method checks.** Add a typed facade or documented event identifiers to catch invalid sound events earlier.

### Test coverage gaps

- No automated gameplay tests for movement, damage, line-of-sight, weapon switching, reload, projectile obstruction or casing placement.
- No visual regression test for sprite orientation, scale, muzzle position or ejection port.
- CI checks project import/script parsing and Python asset tooling; it does not launch and interact with the game.

## Refactoring rules

- Keep gameplay behavior unchanged while extracting modules.
- One responsibility per component; avoid splitting into tiny wrappers with no independent state or behavior.
- Keep weapon tuning data separate from live ammo/cooldown state.
- Keep source art and attribution intact until replacement assets are actually integrated.
- Validate each structural change with Godot headless import/script validation and the Web export workflow.
- Do not call a gameplay issue fixed until it has been checked in a running build.

## Suggested next sequence

1. Extract player weapon switching, firing and reload operations into a combat component; ammunition storage is now separated.
2. Separate enemy patrol/pursuit decision-making from enemy presentation and damage lifecycle.
3. Separate debug controls from HUD presentation.
4. Introduce a surface-query interface and a shared character-renderer interface.
5. Add headless gameplay tests for deterministic systems, then visual/runtime checks for animation and weapon anchors.
