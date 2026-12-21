# TDS character art direction

## Current visual reference

Use the Riley Gombart top-down shooter/player sprite pack shared by UnLucky Studio as the visual and projection reference:
https://unluckystudio.com/free-top-down-shooterplayer-sprites/

The pack uses a genuine overhead/top-down character presentation, with separately animated feet/legs and upper-body/weapon layers. Match that top-down projection and readable silhouette. Do not use a rear-view, prone, crawling, or elevated third-person soldier illustration as the base character.

The pack is credited to Riley Gombart and is licensed CC-BY 3.0. Preserve attribution in the game credits if its art is integrated or adapted.

## Camera and composition

- Camera is directly overhead, looking down at the ground plane.
- Show the head, torso, arms, and legs as shapes seen from above; do not show the character's back as a vertical rear-facing portrait.
- Character stands upright on the ground. No prone or belly-down pose.
- Match the compact proportions, silhouette, outline weight, palette, and animation readability of the reference pack.
- Prefer separate legs/feet and upper-body/weapon layers, matching the source pack's structure.
- Keep a stable ground pivot and consistent scale between frames.

## Integration notes

The original pack's animation counts and layout do not match the project's temporary 32x32 atlas contract. Import and map its actual animation frames using their real dimensions and frame counts; do not stretch, duplicate, or pretend the pack is a 32-direction atlas.
