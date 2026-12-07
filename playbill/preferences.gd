extends RefCounted
## Versioned menu preferences, independent of playthrough/checkpoint state.
const DEFAULTS := {"large_type": false, "high_contrast": false, "volume": 80}
var path: String
var values := DEFAULTS.duplicate()

func _init(file_path: String) -> void:
	path = file_path
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(path) and cfg.load(path) == OK:
		if cfg.get_value("menu", "version", 0) == 1:
			values = validate({
				"large_type": cfg.get_value("menu", "large_type", false),
				"high_contrast": cfg.get_value("menu", "high_contrast", false),
				"volume": cfg.get_value("menu", "volume", 80)
			})

func validate(data: Dictionary) -> Dictionary:
	var next := DEFAULTS.duplicate()
	for key in ["large_type", "high_contrast"]:
		if data.get(key) is bool:
			next[key] = data[key]
	var level = data.get("volume")
	if typeof(level) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(level)):
		next.volume = clampi(roundi(level), 0, 100)
	return next

func write(data: Dictionary) -> Error:
	var next := validate(data)
	var cfg := ConfigFile.new()
	cfg.set_value("menu", "version", 1)
	for key in next:
		cfg.set_value("menu", key, next[key])
	var temporary := path + ".tmp"
	var result := cfg.save(temporary)
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path))
	if result == OK:
		values = next
	return result
