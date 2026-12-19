extends RefCounted
class_name CharacterAssetLoader
## Loads a modular character from a JSON manifest.
##
## Atlas paths in the manifest are relative to the manifest's directory.
## Example: CharacterAssetLoader.apply_manifest(visual, "res://assets/characters/operative/manifest.json")

static func apply_manifest(visual: CharacterVisual, manifest_path: String) -> bool:
	if not is_instance_valid(visual):
		push_error("CharacterAssetLoader: target CharacterVisual is invalid.")
		return false
	if not FileAccess.file_exists(manifest_path):
		push_error("CharacterAssetLoader: manifest not found: " + manifest_path)
		return false

	var file := FileAccess.open(manifest_path, FileAccess.READ)
	if file == null:
		push_error("CharacterAssetLoader: cannot read manifest: " + manifest_path)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("CharacterAssetLoader: manifest root must be a JSON object.")
		return false

	var manifest: Dictionary = parsed
	if int(manifest.get("schema_version", 0)) != 1:
		push_error("CharacterAssetLoader: unsupported manifest schema version.")
		return false
	if int(manifest.get("direction_count", 0)) != 32 or int(manifest.get("frames_per_animation", 0)) != 32:
		push_error("CharacterAssetLoader: this renderer expects 32 directions and 32 frames.")
		return false

	var frame_size_data: Array = manifest.get("frame_size", [96, 96])
	if frame_size_data.size() != 2:
		push_error("CharacterAssetLoader: frame_size must contain [width, height].")
		return false
	var frame_size := Vector2i(int(frame_size_data[0]), int(frame_size_data[1]))
	if frame_size.x <= 0 or frame_size.y <= 0:
		push_error("CharacterAssetLoader: frame dimensions must be positive.")
		return false

	var base_dir := manifest_path.get_base_dir()
	var all_ok := true
	var layers: Array = manifest.get("layers", [])
	for layer_data in layers:
		if not layer_data is Dictionary:
			all_ok = false
			continue
		var layer: Dictionary = layer_data
		var layer_id := str(layer.get("id", ""))
		if layer_id.is_empty():
			push_warning("CharacterAssetLoader: skipped layer without an id.")
			all_ok = false
			continue
		var z_index := int(layer.get("z_index", 0))
		var offset_data: Array = layer.get("offset", [0, 0])
		var offset := Vector2.ZERO
		if offset_data.size() >= 2:
			offset = Vector2(float(offset_data[0]), float(offset_data[1]))

		var animations: Dictionary = layer.get("animations", {})
		for state_name in animations:
			var animation_data: Variant = animations[state_name]
			if not animation_data is Dictionary:
				all_ok = false
				continue
			var animation: Dictionary = animation_data
			var atlas_relative := str(animation.get("atlas", ""))
			if atlas_relative.is_empty():
				continue
			var atlas_path := base_dir.path_join(atlas_relative)
			var fps := float(animation.get("fps", 24.0))
			var loops := bool(animation.get("loop", true))
			if not visual.add_animation_atlas(
				layer_id, str(state_name), atlas_path, frame_size, fps, loops, z_index, offset
			):
				all_ok = false
	return all_ok
