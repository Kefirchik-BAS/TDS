# Tactical Arena

A Godot 4 top-down shooter prototype. The repository starts with a playable technical foundation rather than finished production art.

## Requirements

- Godot Engine 4.3 or newer (Compatibility renderer).
- No external assets are required for the first launch.

## Run

1. Download or clone this repository.
2. Open the folder in Godot using **Import**.
3. Open `project.godot` and press **F6/F5** (or Play).

## Controls

| Input | Action |
|---|---|
| WASD / Arrow keys | Move |
| Mouse | Aim |
| Left mouse button | Shoot |
| R | Reload |
| F1 | Toggle debug panel |
| F2 | Restore health |
| F3 | Toggle infinite ammunition |
| F4 | Spawn a training target |

## Included

- Bounded test arena with physical cover and floor grid.
- Top-down player movement, mouse aiming and magazine-based shooting.
- Basic enemy targets that approach and damage the player at close range.
- F1 debug panel and F2–F4 testing shortcuts.
- Performance HUD: FPS, current/rolling frame time, health, ammunition and session timer.
- Comments in scripts describing the purpose of each major function.

## Current limitations

This is an early prototype. It does not yet include final realistic art, recorded weapon sounds, animations, advanced enemy navigation, weapon variety, save/settings systems, or automated gameplay tests. The enemy AI is intentionally simple and does not pathfind around cover. Performance values are diagnostic estimates, not a full profiler.

## Project layout

- `scenes/main.tscn` — game entry scene.
- `scripts/main.gd` — arena construction and session bootstrap.
- `scripts/player.gd` — player movement and weapon.
- `scripts/enemy.gd` — basic target AI.
- `scripts/bullet.gd` — projectile collision and damage.
- `scripts/arena_grid.gd` — floor grid renderer.
- `ui/hud.gd` — performance display and debug shortcuts.

## Next development milestones

1. Run the project in Godot and fix any engine-reported issues.
2. Replace placeholder geometry with a coherent realistic 2D art set.
3. Add licensed/recorded sound effects and audio mixing.
4. Improve enemy navigation, combat feedback and balancing.
5. Add automated smoke tests and a reproducible build/export pipeline.
