# Audio assets and licences

All third-party audio in this folder is used under the licences listed below.

## Firearms

Files in `weapons/`:
- `rifle_556.mp3`
- `pistol_9mm.mp3`
- `shotgun_12ga.mp3`
- `smg_9mm.mp3`
- `suppressed.mp3`

Source: The Free Firearm Sound Library, OpenGameArt. Gunfire recordings by Ben Jaszczak, Brian Nelson, Kevin Heras and Matthew Nanney; suppressed recording by areniporgen. CC0 1.0. The source project documents that the original library's weapon sound design may layer recordings.

## Footsteps and impacts

The original files in `foley/` and `impacts/` are selected from Kenney Impact Sounds (CC0 1.0):
- concrete and grass footsteps
- generic light impact
- medium metal impact

Additional recorded files in `foley/` were added from Kenney's CC0 packs:
- **Impact Sounds:** material impacts for wood, glass, metal and body hits; concrete, grass, wood and crunchy loose-ground footsteps.
- **RPG Audio:** knife slicing/drawing, cloth and belt handling, metal latch/clicks and additional footsteps.

Original pack pages:
- https://kenney.nl/assets/impact-sounds
- https://kenney.nl/assets/rpg-audio

The original CC0 licence notices are preserved in `licenses/`. The source files were obtained from the public mirror https://github.com/GeorgeQLe/assets-sfx-combat; the licence files and source pack names were checked before import.

## Ambient beds

Files in `ambience/`:
- `bed_quiet.mp3`
- `bed_contact.mp3`

Source: bassimat, Freesound 854836 and 779184; CC0 1.0. Used as low-volume looping ambience, switching to the contact bed while enemies are alerted.

## Runtime sound mapping

`scripts/audio_manager.gd` now loads audio files for every one-shot action; it no longer synthesizes PCM waveforms at runtime.
- firearm shots: recorded weapon files above
- ejected casings: quiet metallic clink on first impact or when the casing settles, using the existing CC0 metal-click/light-impact recordings (a dedicated cartridge recording is not present in the current library)
- enemy shots: rifle/SMG recordings
- reload and weapon handling: belt, cloth and mechanical latch recordings
- knife: recorded blade-slice and draw sounds
- body hits: recorded punch/soft-impact sounds
- glass, wood and metal: material-specific impact and break recordings
- footsteps: randomized recorded takes by surface
- ambience: recorded looping beds

Note: the selected CC0 packs do not contain a dedicated metal-boot step recording; metal footsteps use a recorded boot step with a quiet recorded metal contact layer. The loose-ground step uses the closest crunchy footstep takes in the available pack, not a bespoke gravel field recording.
