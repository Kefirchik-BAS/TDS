# Audio assets and licences

All imported third-party audio in this folder is redistributed under CC0 1.0.

## Firearms

Files in `weapons/`:
- `rifle_556.mp3`
- `pistol_9mm.mp3`
- `shotgun_12ga.mp3`
- `smg_9mm.mp3`
- `suppressed.mp3`

Source: The Free Firearm Sound Library, OpenGameArt. Gunfire recordings by Ben Jaszczak, Brian Nelson, Kevin Heras and Matthew Nanney; suppressed recording by areniporgen. CC0 1.0. The source project documents that these are blast layers, with other weapon layers synthesized at runtime.

## Footsteps and impacts

Files in `foley/` and `impacts/` are selected from Kenney Impact Sounds, redistributed as CC0 1.0:
- grass and concrete footsteps
- generic light impact
- medium metal impact

Source repository: https://github.com/GeorgeQLe/assets-sfx-combat
Original publisher: https://kenney.nl/assets/impact-sounds

## Ambient beds

Files in `ambience/`:
- `bed_quiet.mp3`
- `bed_contact.mp3`

Source: bassimat, Freesound 854836 and 779184; CC0 1.0. Used as low-volume looping ambience, switching to the contact bed while enemies are alerted.

## Runtime

`scripts/audio_manager.gd` loads these assets and retains procedural fallbacks for actions without a selected recording yet (reload, alert, player hit). Spatial one-shots use `AudioStreamPlayer2D`.
