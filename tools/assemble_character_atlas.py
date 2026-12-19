#!/usr/bin/env python3
"""Assemble directional character frames into a Godot-ready PNG atlas.

Input layout:
  SOURCE/d00/000.png ... SOURCE/d00/031.png
  ...
  SOURCE/d31/000.png ... SOURCE/d31/031.png

The resulting atlas has frames on the X axis and directions on the Y axis.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

try:
    from PIL import Image
except ImportError as exc:  # pragma: no cover - environment diagnostic
    raise SystemExit(
        "Pillow is required. Install it with: python3 -m pip install Pillow"
    ) from exc


def assemble(
    source: Path,
    output: Path,
    frame_width: int = 96,
    frame_height: int = 96,
    directions: int = 32,
    frames: int = 32,
) -> None:
    if min(frame_width, frame_height, directions, frames) <= 0:
        raise ValueError("frame size, direction count and frame count must be positive")
    if not source.is_dir():
        raise ValueError(f"source directory does not exist: {source}")

    atlas = Image.new("RGBA", (frame_width * frames, frame_height * directions), (0, 0, 0, 0))
    try:
        for direction in range(directions):
            direction_dir = source / f"d{direction:02d}"
            if not direction_dir.is_dir():
                raise ValueError(f"missing direction directory: {direction_dir}")
            for frame in range(frames):
                frame_path = direction_dir / f"{frame:03d}.png"
                if not frame_path.is_file():
                    raise ValueError(f"missing frame: {frame_path}")
                try:
                    with Image.open(frame_path) as source_image:
                        source_image.load()
                        if source_image.size != (frame_width, frame_height):
                            raise ValueError(
                                f"{frame_path}: got {source_image.width}x{source_image.height}, "
                                f"expected {frame_width}x{frame_height}"
                            )
                        rgba = source_image.convert("RGBA")
                        atlas.paste(rgba, (frame * frame_width, direction * frame_height))
                except OSError as exc:
                    raise ValueError(f"cannot read {frame_path}: {exc}") from exc

        output.parent.mkdir(parents=True, exist_ok=True)
        atlas.save(output, format="PNG", optimize=True)
    finally:
        atlas.close()


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True, type=Path, help="directory containing d00..d31")
    parser.add_argument("--output", required=True, type=Path, help="destination PNG atlas")
    parser.add_argument("--frame-width", type=int, default=96)
    parser.add_argument("--frame-height", type=int, default=96)
    parser.add_argument("--directions", type=int, default=32)
    parser.add_argument("--frames", type=int, default=32)
    args = parser.parse_args(argv)
    try:
        assemble(args.input, args.output, args.frame_width, args.frame_height, args.directions, args.frames)
    except (OSError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1
    print(
        f"Created {args.output} ({args.frame_width * args.frames}x"
        f"{args.frame_height * args.directions}, RGBA)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
