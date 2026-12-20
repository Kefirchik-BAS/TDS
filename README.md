# Tactical Arena

> **🎮 PLAY THE LATEST BUILD:** [Open the browser version](https://kefirchik-bas.github.io/TDS/)
>
> The link above is permanent. Every successful push to `main` automatically rebuilds and publishes the latest version.

A Godot 4 top-down shooter prototype.

## Requirements

- Godot Engine 4.3 or newer (Compatibility renderer).
- No external assets are required for the first launch.

## Run locally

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
- Performance HUD: FPS, frame time, health, ammunition and session timer.
- Procedural positional sound effects for rifle fire, impacts, footsteps, reloads, hits and enemy alerts (generated at runtime; no external audio downloads).

## Browser build

The Web export is built by GitHub Actions and published with GitHub Pages whenever changes are pushed to `main`. The pipeline imports and validates the Godot project before exporting. The first deployment may take a few minutes. If the link is not live yet, check the **Actions** tab for the Pages deployment workflow.

## Current limitations

This is an early prototype. It does not yet include final realistic character art, recorded weapon samples, advanced enemy navigation, weapon variety, save/settings systems, or automated gameplay tests. Current character silhouettes and sound effects are temporary procedural placeholders. The enemy AI is intentionally simple and does not pathfind around cover.

## Project layout

- `scenes/main.tscn` — game entry scene.
- `scripts/main.gd` — arena construction and session bootstrap.
- `scripts/player.gd` — player movement and weapon.
- `scripts/enemy.gd` — basic target AI.
- `scripts/bullet.gd` — projectile collision and damage.
- `scripts/arena_grid.gd` — floor grid renderer.
- `ui/hud.gd` — performance display and debug shortcuts.
