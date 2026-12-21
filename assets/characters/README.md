# Character art assets

## Current source: Top Down Survivor

The imported `top_down_survivor/source/Top_Down_Survivor` directory is the active character art source. It contains original numbered PNG sequences, not 32×32 atlases. The runtime renderer is `scripts/sprite_character.gd`.

The source separates the feet from the armed upper-body sequences:
- `feet/idle`: 1 frame.
- `feet/walk`, `feet/run`, `feet/strafe_left`, `feet/strafe_right`: 20 frames each.
- Weapon folders (`rifle`, `shotgun`, `handgun`, `knife`, `flashlight`) contain their own idle/move/action sequences where supplied.
- The active player/enemy renderer currently uses the rifle set, with upper-body and feet animations kept as separate synchronized sprites.

Do not rename or flatten source files. Frame indices are loaded in numeric order. Missing source actions must not be fabricated by repeating frames.

## Attribution — required while source art is used

The imported **Top Down Survivor** sprites are by **Riley Gombart**, licensed under **CC BY 3.0** ([license text](https://creativecommons.org/licenses/by/3.0/)). Preserve attribution and license information in distributions and project credits until every asset from this source has been replaced or redrawn. Do not imply that the original artwork was created for TDS.

## Spine source project

`top_down_survivor/spine_source` preserves the supplied Spine project and image attachments. The `.spine` files are editor project files, not Godot runtime resources. They have not been treated as exported Spine JSON/binary skeleton data. Keep this source archive intact until a verified export/import path is available.

## Future modular art contract

The earlier 32-direction, 32-frame atlas proposal is a future option only. It is not the layout of the currently imported Top Down Survivor art. Any future atlas conversion must preserve the original frame pivots and must be validated against the original animation sequences before replacing the current renderer.
