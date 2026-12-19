"""Unit tests for the directional atlas assembler."""
from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

from PIL import Image

from assemble_character_atlas import assemble


class AssembleAtlasTests(unittest.TestCase):
    def _make_frames(self, root: Path, directions: int, frames: int, size=(2, 2)) -> None:
        for direction in range(directions):
            folder = root / f"d{direction:02d}"
            folder.mkdir()
            for frame in range(frames):
                image = Image.new("RGBA", size, (direction, frame, 17, 255))
                image.save(folder / f"{frame:03d}.png")

    def test_places_frames_in_columns_and_directions_in_rows(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            source, output = root / "source", root / "atlas.png"
            source.mkdir()
            self._make_frames(source, directions=3, frames=4)
            assemble(source, output, 2, 2, 3, 4)
            with Image.open(output) as atlas:
                self.assertEqual(atlas.size, (8, 6))
                self.assertEqual(atlas.getpixel((0, 0)), (0, 0, 17, 255))
                self.assertEqual(atlas.getpixel((6, 0)), (0, 3, 17, 255))
                self.assertEqual(atlas.getpixel((0, 4)), (2, 0, 17, 255))

    def test_rejects_missing_frame(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            source = root / "source"
            source.mkdir()
            (source / "d00").mkdir()
            with self.assertRaisesRegex(ValueError, "missing frame"):
                assemble(source, root / "atlas.png", 2, 2, 1, 1)

    def test_rejects_wrong_frame_size(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            source = root / "source"
            source.mkdir()
            folder = source / "d00"
            folder.mkdir()
            Image.new("RGBA", (3, 2)).save(folder / "000.png")
            with self.assertRaisesRegex(ValueError, "expected 2x2"):
                assemble(source, root / "atlas.png", 2, 2, 1, 1)


if __name__ == "__main__":
    unittest.main()
