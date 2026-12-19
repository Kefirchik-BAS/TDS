# TDS character art direction

## Required visual style

All character art for TDS must use **stylized realism**: polished, detailed 2D game artwork with realistic anatomy, believable military equipment, material definition, soft lighting, controlled highlights and subtle 3D-like volume.

The intended result should resemble a high-quality rendered character from a modern tactical video game, presented as a clean 2D sprite. The artwork must remain readable at the final in-game size without becoming simplistic.

### Required characteristics

- Natural human anatomy and believable body proportions.
- Detailed tactical clothing, armor, straps, pouches, helmet and weapons.
- Distinct material response for fabric, leather, rubber, polymer and metal.
- Soft, consistent light and restrained contact shadows.
- Smooth anti-aliased contours and clean alpha edges.
- Muted military palette: olive, dark green, khaki, earth brown, charcoal and restrained metal highlights.
- Strong silhouette and readable equipment at 96x96 pixels.
- Consistent rendering, camera perspective, scale, lighting and pivot across every frame.

### Forbidden styles

Do not use pixel art, 8-bit/16-bit art, pixel clusters, retro arcade sprites, deliberately pixelated edges, low-resolution pixel shading, flat vector art, chibi proportions, anime, comic-book outlines or exaggerated cartoon anatomy.

**Do not make the art look pixelated just because the final sprite cell is 96x96.** Render or generate at a larger resolution and downsample consistently with a high-quality filter. Preserve smooth edges, material shading and readable detail.

## Camera and composition

- Fixed elevated top-down three-quarter tactical view.
- Consistent view direction and elevation across all generated assets.
- Character fully visible, centered on a fixed ground/contact pivot.
- Character occupies most of the cell but never touches or crosses its borders.
- Use the same apparent scale and camera framing for all directions and animations.
- No per-frame crop-to-content, zoom, perspective changes or independent camera shifts.
- Transparent background for final production frames.

## Direction convention

- 32 directions, separated by 11.25 degrees.
- D00 = east.
- D01–D31 advance clockwise in screen coordinates.
- Never mirror a sprite to fake another direction.
- Every direction must depict the same character and equipment from a genuinely different viewing angle.

## Animation and atlas contract

- Frame size: 96x96 pixels.
- PNG RGBA with transparency.
- One animation atlas: 32 columns (chronological frames F00–F31) by 32 rows (directions D00–D31).
- Full atlas size: 3072x3072 pixels.
- Every cell shares the same pivot, bounds and character scale.
- Generate frames in small batches when a model cannot maintain exact full-atlas structure.
- Use a canonical character reference and direction reference consistently across batches.
- Do not duplicate a still frame to fill an animation.
- Do not assemble a contact sheet and claim it is a production atlas unless every cell is correctly aligned and independently usable.

## Recommended generation prompt

> Create a polished stylized-realistic 2D game character sprite for a modern top-down tactical shooter. The character must have realistic human anatomy, detailed military clothing and equipment, believable fabric/metal/polymer materials, subtle 3D-like volume, soft consistent lighting, smooth anti-aliased contours and a clean transparent background. Match the supplied canonical character reference exactly. Use the fixed elevated top-down three-quarter tactical camera, fixed scale and fixed ground pivot. This is not pixel art: do not use pixel clusters, pixelated edges, retro sprite shading, flat cartoon shapes, anime or comic outlines. Render as high-quality modern tactical video game artwork, readable at 96x96 pixels.

## Negative prompt

pixel art, 8-bit, 16-bit, pixelated, pixel clusters, retro arcade, low-resolution pixel shading, flat vector art, cartoon, chibi, anime, manga, comic-book outlines, exaggerated anatomy, inconsistent character design, inconsistent equipment, inconsistent lighting, different camera angle, perspective distortion, cropped limbs, changing scale, changing pivot, background scenery, text, watermark, frame borders.

## Production rule

Approve the canonical character and 32-direction reference before generating the full animation set. Reject batches that drift in identity, proportions, equipment, camera, scale, lighting or pivot. Technical validation and visual review are both required before an atlas is considered production-ready.
