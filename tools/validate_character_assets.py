#!/usr/bin/env python3
"""Validate TDS character manifests and sprite atlas geometry using stdlib."""
from __future__ import annotations
import json, struct, sys
from pathlib import Path

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"

def png_size(path: Path):
    with path.open("rb") as f:
        if f.read(8) != PNG_SIGNATURE:
            raise ValueError("not a PNG file")
        length = struct.unpack(">I", f.read(4))[0]
        kind = f.read(4)
        if kind != b"IHDR" or length != 13:
            raise ValueError("missing PNG IHDR")
        width, height = struct.unpack(">II", f.read(8))
        f.read(2)
        color_type = f.read(1)[0]
        return width, height, color_type

def validate(manifest_path: Path) -> list[str]:
    errors = []
    try:
        data = json.loads(manifest_path.read_text(encoding="utf-8"))
    except Exception as exc:
        return [f"{manifest_path}: invalid JSON: {exc}"]
    if not isinstance(data, dict):
        return [f"{manifest_path}: root must be an object"]
    if data.get("schema_version") != 1: errors.append("schema_version must be 1")
    if data.get("direction_count") != 32: errors.append("direction_count must be 32")
    if data.get("frames_per_animation") != 32: errors.append("frames_per_animation must be 32")
    frame = data.get("frame_size", [96, 96])
    if not isinstance(frame, list) or len(frame) != 2 or not all(isinstance(v, int) and v > 0 for v in frame):
        return errors + ["frame_size must be [positive_width, positive_height]"]
    fw, fh = frame
    layers = data.get("layers", [])
    if not isinstance(layers, list): return errors + ["layers must be an array"]
    seen = set()
    for li, layer in enumerate(layers):
        if not isinstance(layer, dict):
            errors.append(f"layers[{li}] must be an object"); continue
        lid = layer.get("id")
        if not isinstance(lid, str) or not lid:
            errors.append(f"layers[{li}] has no valid id"); continue
        if lid in seen: errors.append(f"duplicate layer id: {lid}")
        seen.add(lid)
        animations = layer.get("animations", {})
        if not isinstance(animations, dict):
            errors.append(f"{lid}: animations must be an object"); continue
        for state, spec in animations.items():
            if not isinstance(spec, dict):
                errors.append(f"{lid}/{state}: animation definition must be an object"); continue
            atlas = spec.get("atlas")
            if not atlas: continue
            path = (manifest_path.parent / atlas).resolve()
            if not path.is_file():
                errors.append(f"{lid}/{state}: missing atlas {path}"); continue
            try:
                w, h, color = png_size(path)
                expected = (fw * 32, fh * 32)
                if (w, h) != expected:
                    errors.append(f"{lid}/{state}: atlas is {w}x{h}, expected {expected[0]}x{expected[1]}")
                if color not in (4, 6):
                    errors.append(f"{lid}/{state}: PNG color type {color} has no alpha channel")
            except Exception as exc:
                errors.append(f"{lid}/{state}: {exc}")
    return errors

def main():
    if len(sys.argv) < 2:
        print("Usage: python tools/validate_character_assets.py MANIFEST.json [...]")
        return 2
    failed = False
    for name in sys.argv[1:]:
        errors = validate(Path(name))
        if errors:
            failed = True
            print(f"FAIL {name}")
            for error in errors: print(f"  - {error}")
        else: print(f"PASS {name}")
    return 1 if failed else 0

if __name__ == "__main__":
    raise SystemExit(main())
