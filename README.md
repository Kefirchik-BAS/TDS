# Tactical Arena (TDS)

A top-down tactical shooter prototype built with Godot 4.3.

> **Play the latest published build:** https://kefirchik-bas.github.io/TDS/

Every successful push to `main` triggers the Web export and GitHub Pages deployment.

## Requirements

- Godot Engine 4.3 (Compatibility / GL renderer).
- No external runtime dependencies.

## Run locally

1. Clone or download this repository.
2. Import the project in Godot 4.3.
3. Run `scenes/main.tscn` (F6) or the project (F5).

## Controls

| Input | Action |
|---|---|
| WASD / Arrow keys | Move |
| Shift | Run |
| Mouse | Aim |
| Left mouse button | Fire / melee |
| 1 / 2 / 3 or mouse wheel | Rifle / pistol / knife |
| R | Reload |
| Esc | Pause / resume |
| F1 | Toggle debug panel |
| F2 | Restore health |
| F3 | Toggle infinite ammunition |
| F4 | Spawn a training target |
| F5 | Restart session |
| F6 | Test explosion |
| F7 | Test sound |
| F11 | Toggle fullscreen |

## Current systems

- Bounded industrial training arena with walls, collision, cover props, floor markings and local lighting.
- World-axis player movement, mouse aiming, running and surface-dependent footsteps.
- Rifle, pistol and knife with independent ammunition pools, weapon switching, reload timers and melee.
- Projectiles with swept collision, wall blocking, impact effects and persistent impact marks.
- Guard patrol, line-of-sight checks, pursuit, ranged attacks, damage and persistent corpses.
- Positional recorded weapon, movement, impact and environment sounds.
- Physical shell casings, muzzle flashes, tracers, blood and explosion marks.
- HUD with performance, health, ammunition, kills, timer, pause and debug controls.
- Character rendering currently combines the Top Down Survivor source animation sequences with the in-progress modular character renderer.

## Architecture

See [docs/architecture.md](docs/architecture.md) for the module map, responsibilities, audit findings and refactoring plan.

## Known limitations

- Enemy navigation is intentionally simple; guards do not perform full pathfinding around cover.
- The current weapon set is rifle, pistol and knife; additional weapon classes are not integrated yet.
- Weapon detail layers and hand-to-weapon interaction are not yet modularly animated.
- Automated gameplay / visual regression tests are not yet present. CI validates project import, script parsing, asset manifests and Python asset-tool tests; this is not a substitute for in-game playtesting.

## Third-party asset attribution

Character sprites from **Top Down Survivor** by **Riley Gombart** are currently used in this project. They are licensed under **Creative Commons Attribution 3.0 Unported (CC BY 3.0)**: https://creativecommons.org/licenses/by/3.0/ .

The original sprite files are retained under `assets/characters/top_down_survivor/`. Keep this attribution while any of these sprites remain in use. Modifications made for TDS are not claimed as original artwork.

## Project structure

- `scenes/` — Godot scene entry points.
- `scripts/arena_builder.gd` — static arena geometry, props, floor dressing and lighting.
- `scripts/player_movement.gd`, `scripts/player_health.gd` — player locomotion/footsteps and health/death state.
- `scripts/enemy_perception.gd`, `scripts/enemy_combat.gd` — guard vision/line-of-sight and projectile firing.
- `scripts/main.gd` — level/session composition and actor lifecycle.
- `scripts/player.gd` — player actor and gameplay state.
- `scripts/weapon_catalog.gd`, `scripts/weapon_profile.gd`, `scripts/weapon_mounts.gd` — weapon definitions and attachment/effect anchors.
- `scripts/enemy.gd` — guard AI and enemy lifecycle.
- `scripts/bullet.gd`, `scripts/weapon_effect.gd`, `scripts/persistent_effects.gd` — combat simulation and effects.
- `scripts/audio_manager.gd` — positional audio playback.
- `scripts/sprite_character.gd`, `scripts/character_visual.gd`, `scripts/character_asset_loader.gd` — character rendering and asset loading.
- `ui/hud.gd` — HUD, pause and debug controls.
- `assets/` — licensed source sprites, audio, visual effects and supporting assets.
- `tools/` — character asset validation, atlas assembly and Python tests.
