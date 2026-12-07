extends CanvasLayer
## Install as a child of a persistent host. A title or pause screen holds SceneTree.paused.
signal entered_game(first_visit: bool)
signal settings_applied(values: Dictionary)
signal screen_changed(screen: String)
@export var intro := "Tickets, please. The front doors open in five minutes."
@export var game_title := "The Matinee"
@export var start_label := "Open the ticket booth"
@export var resume_label := "Return to the booth"
@export var config_path := "user://matinee_menu_preferences.cfg"
@export var audio_bus: StringName = &"Master"
var preferences
var screen := "title"
var previous_screen := "title"
var has_started := false
var owns_pause := false
var return_focus: WeakRef

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	%Intro.text = intro
	%Chime.stream = _make_chime()
	preferences = preload("preferences.gd").new(config_path)
	%Enter.pressed.connect(enter_game)
	%OpenPause.pressed.connect(open_pause)
	%Resume.pressed.connect(enter_game)
	%TitleSettings.pressed.connect(open_settings)
	%PauseSettings.pressed.connect(open_settings)
	%ToTitle.pressed.connect(open_title)
	%Apply.pressed.connect(apply_settings)
	%Cancel.pressed.connect(cancel_settings)
	%Volume.value_changed.connect(func(value): %Amount.text = "%d%%" % roundi(value))
	%TestChime.pressed.connect(_preview_chime)
	_apply_values()
	open_title()

func _exit_tree() -> void:
	if owns_pause and is_inside_tree():
		get_tree().paused = false

func open_title() -> void:
	_hold_pause()
	screen = "title"
	%Heading.text = game_title
	%Enter.text = resume_label if has_started else start_label
	_set_screen(%Title, %Enter)

func enter_game() -> void:
	if screen not in ["title", "pause"]: return
	var first_visit := not has_started
	has_started = true
	screen = "game"
	%Shade.hide()
	%OpenPause.show()
	if owns_pause:
		get_tree().paused = false
		owns_pause = false
	if return_focus != null and return_focus.get_ref() != null:
		var old = return_focus.get_ref()
		if old.is_inside_tree() and old.is_visible_in_tree():
			old.grab_focus()
	return_focus = null
	entered_game.emit(first_visit)
	screen_changed.emit(screen)

func open_pause() -> void:
	if screen != "game" or get_tree().paused: return
	var current := get_viewport().gui_get_focus_owner()
	if current != null and current != %OpenPause:
		return_focus = weakref(current)
	_hold_pause()
	screen = "pause"
	%Heading.text = "Intermission"
	_set_screen(%Pause, %Resume)

func open_settings() -> void:
	if screen not in ["title", "pause"]: return
	previous_screen = screen
	screen = "settings"
	%Heading.text = "Settings"
	%Large.button_pressed = preferences.values.large_type
	%Contrast.button_pressed = preferences.values.high_contrast
	%Volume.value = preferences.values.volume
	%Amount.text = "%d%%" % preferences.values.volume
	%Notice.text = ""
	_set_screen(%Settings, %Large)

func cancel_settings() -> void:
	%Chime.stop()
	_apply_volume(preferences.values.volume)
	_return_from_settings()

func apply_settings() -> void:
	%Chime.stop()
	var error: Error = preferences.write({"large_type":%Large.button_pressed, "high_contrast":%Contrast.button_pressed, "volume":%Volume.value})
	if error != OK:
		%Notice.text = "Could not save preferences. Check the game data folder."
		return
	_apply_values()
	settings_applied.emit(preferences.values.duplicate())
	_return_from_settings()

func _return_from_settings() -> void:
	screen = previous_screen
	if screen == "title":
		%Heading.text = game_title
		_set_screen(%Title, %TitleSettings)
	else:
		%Heading.text = "Intermission"
		_set_screen(%Pause, %PauseSettings)

func _set_screen(page: Control, focus: Control) -> void:
	%Shade.show()
	var use_backdrop := screen == "title" or (screen == "settings" and previous_screen == "title")
	$Shade/Backdrop.visible = use_backdrop
	$Shade/Scrim.visible = not use_backdrop
	%OpenPause.hide()
	for candidate in [%Title, %Pause, %Settings]:
		candidate.visible = candidate == page
	focus.grab_focus()
	screen_changed.emit(screen)

func _hold_pause() -> void:
	if not get_tree().paused:
		owns_pause = true
		get_tree().paused = true

func _apply_values() -> void:
	var theme: Theme = %Shade.theme
	theme.default_font_size = 22 if preferences.values.large_type else 18
	var ink := Color("#120f14") if preferences.values.high_contrast else Color("#46313c")
	var paper := Color.WHITE if preferences.values.high_contrast else Color("#fff3d7")
	var panel: StyleBoxFlat = theme.get_stylebox("panel", "PanelContainer")
	panel.bg_color = paper
	theme.set_color("font_color", "Label", ink)
	for state in ["normal","hover","pressed"]:
		var box: StyleBoxFlat = theme.get_stylebox(state, "Button")
		box.bg_color = ({"normal":"#141116","hover":"#39333b","pressed":"#000000"} if preferences.values.high_contrast else {"normal":"#683244","hover":"#8e4250","pressed":"#40252f"})[state]
	_apply_volume(preferences.values.volume)

func _apply_volume(level: int) -> void:
	var index := AudioServer.get_bus_index(audio_bus)
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.001, level / 100.0)))
		AudioServer.set_bus_mute(index, level == 0)

func _make_chime() -> AudioStreamWAV:
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = 22050
	var samples := PackedByteArray()
	const LENGTH := 4410
	samples.resize(LENGTH * 2)
	for i in LENGTH:
		var t := float(i) / tone.mix_rate
		var envelope := pow(1.0 - float(i) / LENGTH, 2.0)
		var sample := int(sin(TAU * 523.25 * t) * envelope * 11000.0)
		samples.encode_s16(i * 2, sample)
	tone.data = samples
	return tone

func _preview_chime() -> void:
	if AudioServer.get_bus_index(audio_bus) >= 0:
		%Chime.bus = audio_bus
		_apply_volume(roundi(%Volume.value))
		if %Volume.value > 0:
			%Chime.play()
		else:
			%Chime.stop()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode in [KEY_ESCAPE, KEY_F10] or event.physical_keycode in [KEY_ESCAPE, KEY_F10]):
		match screen:
			"game":
				if get_tree().paused: return
				open_pause()
			"pause": enter_game()
			"settings": cancel_settings()
			_: return
		get_viewport().set_input_as_handled()
