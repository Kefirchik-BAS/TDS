"""Unit tests for character manifest validation."""
from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image

from validate_character_assets import validate


def make_manifest(root: Path, *, atlas_name: str = "idle.png") -> Path:
    atlas = root / atlas_name
    atlas.parent.mkdir(parents=True, exist_ok=True)
    Image.new("RGBA", (64, 64), (0, 0, 0, 0)).save(atlas)
    data = {
        "schema_version": 1,
        "character_id": "test_operative",
        "direction_count": 32,
        "frames_per_animation": 32,
        "frame_size": [2, 2],
        "direction_order": "clockwise_from_east",
        "layers": [{
            "id": "body",
            "z_index": 0,
            "offset": [0, 0],
            "animations": {"idle": {"atlas": atlas_name, "fps": 12, "loop": True}},
        }],
    }
    manifest = root / "manifest.json"
    manifest.write_text(json.dumps(data), encoding="utf-8")
    return manifest


class CharacterManifestValidatorTests(unittest.TestCase):
    def test_accepts_valid_manifest_and_rgba_atlas(self):
        with tempfile.TemporaryDirectory() as temp:
            manifest = make_manifest(Path(temp))
            self.assertEqual(validate(manifest), [])

    def test_rejects_duplicate_layer_ids(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = make_manifest(root)
            data = json.loads(manifest.read_text())
            data["layers"].append(data["layers"][0])
            manifest.write_text(json.dumps(data))
            self.assertTrue(any("duplicate layer id" in e for e in validate(manifest)))

    def test_rejects_missing_atlas(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = make_manifest(root)
            data = json.loads(manifest.read_text())
            data["layers"][0]["animations"]["idle"]["atlas"] = "missing.png"
            manifest.write_text(json.dumps(data))
            self.assertTrue(any("missing atlas" in e for e in validate(manifest)))

    def test_rejects_atlas_path_traversal(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = make_manifest(root)
            data = json.loads(manifest.read_text())
            data["layers"][0]["animations"]["idle"]["atlas"] = "../outside.png"
            manifest.write_text(json.dumps(data))
            self.assertTrue(any("escapes manifest directory" in e for e in validate(manifest)))

    def test_rejects_wrong_atlas_dimensions(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = make_manifest(root)
            Image.new("RGBA", (63, 64)).save(root / "idle.png")
            self.assertTrue(any("expected 64x64" in e for e in validate(manifest)))

    def test_rejects_invalid_fps_and_loop(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = make_manifest(root)
            data = json.loads(manifest.read_text())
            data["layers"][0]["animations"]["idle"].update({"fps": 0, "loop": "yes"})
            manifest.write_text(json.dumps(data))
            errors = validate(manifest)
            self.assertTrue(any("fps must be a positive" in e for e in errors))
            self.assertTrue(any("loop must be a boolean" in e for e in errors))


if __name__ == "__main__":
    unittest.main()
