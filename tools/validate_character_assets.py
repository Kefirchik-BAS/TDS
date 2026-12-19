#!/usr/bin/env python3
"""Validate TDS character manifests and sprite atlas geometry using stdlib."""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path
from typing import Any

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def png_info(path: Path) -> tuple[int, int, int]:
    """Return PNG width, height and color type after validating its IHDR."""
    with path.open("rb") as stream:
        if stream.read(8) != PNG_SIGNATURE:
            raise ValueError("not a PNG file")
        length_data = stream.read(4)
        if len(length_data) != 4:
            raise ValueError("truncated PNG header")
        length = struct.unpack(">I", length_data)[0]
        kind = stream.read(4)
        if kind != b"IHDR" or length != 13:
            raise ValueError("missing PNG IHDR")
        header = stream.read(13)
        if len(header) != 13:
            raise ValueError("truncated PNG IHDR")
        width, height = struct.unpack(">II", header[:8])
        color_type = header[9]
        return width, height, color_type


def _positive_int(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool) and value > 0


def validate(manifest_path: Path) -> list[str]:
    errors: list[str] = []
    try:
        data = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        return [f"{manifest_path}: cannot read valid JSON: {exc}"]
    if not isinstance(data, dict):
        return [f"{manifest_path}: root must be an object"]

    if data.get("schema_version") != 1:
        errors.append("schema_version must be 1")
    if not isinstance(data.get("character_id"), str) or not data["character_id"].strip():
        errors.append("character_id must be a non-empty string")
    if data.get("direction_count") != 32:
        errors.append("direction_count must be 32")
    if data.get("frames_per_animation") != 32:
        errors.append("frames_per_animation must be 32")
    if data.get("direction_order") != "clockwise_from_east":
        errors.append("direction_order must be 'clockwise_from_east'")

    frame = data.get("frame_size")
    if not isinstance(frame, list) or len(frame) != 2 or not all(_positive_int(v) for v in frame):
        errors.append("frame_size must be [positive_width, positive_height]")
        return errors
    frame_width, frame_height = frame

    layers = data.get("layers")
    if not isinstance(layers, list) or not layers:
        errors.append("layers must be a non-empty array")
        return errors

    seen: set[str] = set()
    base_dir = manifest_path.resolve().parent
    for layer_index, layer in enumerate(layers):
        label = f"layers[{layer_index}]"
        if not isinstance(layer, dict):
            errors.append(f"{label} must be an object")
            continue
        layer_id = layer.get("id")
        if not isinstance(layer_id, str) or not layer_id.strip():
            errors.append(f"{label}.id must be a non-empty string")
            continue
        if layer_id in seen:
            errors.append(f"duplicate layer id: {layer_id}")
        seen.add(layer_id)

        z_index = layer.get("z_index", 0)
        if not isinstance(z_index, int) or isinstance(z_index, bool):
            errors.append(f"{layer_id}: z_index must be an integer")
        offset = layer.get("offset", [0, 0])
        if (not isinstance(offset, list) or len(offset) != 2
                or not all(isinstance(v, (int, float)) and not isinstance(v, bool) for v in offset)):
            errors.append(f"{layer_id}: offset must contain two numbers")

        animations = layer.get("animations")
        if not isinstance(animations, dict):
            errors.append(f"{layer_id}: animations must be an object")
            continue
        for state, spec in animations.items():
            state_label = f"{layer_id}/{state}"
            if not isinstance(state, str) or not state.strip():
                errors.append(f"{layer_id}: animation names must be non-empty strings")
                continue
            if not isinstance(spec, dict):
                errors.append(f"{state_label}: animation definition must be an object")
                continue
            atlas = spec.get("atlas")
            if not isinstance(atlas, str) or not atlas.strip():
                errors.append(f"{state_label}: atlas must be a non-empty relative path")
                continue
            atlas_path = (base_dir / atlas).resolve()
            if not atlas_path.is_relative_to(base_dir):
                errors.append(f"{state_label}: atlas path escapes manifest directory")
                continue
            if not atlas_path.is_file():
                errors.append(f"{state_label}: missing atlas {atlas_path}")
                continue
            fps = spec.get("fps", 24)
            if not isinstance(fps, (int, float)) or isinstance(fps, bool) or fps <= 0:
                errors.append(f"{state_label}: fps must be a positive number")
            if "loop" in spec and not isinstance(spec["loop"], bool):
                errors.append(f"{state_label}: loop must be a boolean")
            try:
                width, height, color_type = png_info(atlas_path)
                expected = (frame_width * 32, frame_height * 32)
                if (width, height) != expected:
                    errors.append(
                        f"{state_label}: atlas is {width}x{height}, "
                        f"expected {expected[0]}x{expected[1]}"
                    )
                if color_type not in (4, 6):
                    errors.append(f"{state_label}: PNG color type {color_type} has no alpha channel")
            except (OSError, ValueError, struct.error) as exc:
                errors.append(f"{state_label}: {exc}")
    return errors


def main(argv: list[str] | None = None) -> int:
    names = sys.argv[1:] if argv is None else argv
    if not names:
        print("Usage: python tools/validate_character_assets.py MANIFEST.json [...]", file=sys.stderr)
        return 2
    failed = False
    for name in names:
        errors = validate(Path(name))
        if errors:
            failed = True
            print(f"FAIL {name}")
            for error in errors:
                print(f"  - {error}")
        else:
            print(f"PASS {name}")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
