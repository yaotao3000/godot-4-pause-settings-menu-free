extends SceneTree
var shell
var game

func _initialize() -> void: run.call_deferred()

func frames(number: int) -> void:
	for i in number: await process_frame

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event, true)
		await process_frame

func click(control: Control) -> void:
	var point := control.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
		await process_frame

func capture(path: String) -> void:
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(path, 0.94) == OK)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(not args.is_empty() and args[0] in ["write", "read"])
	# Run against a test-only config. This never references the user's real preferences.
	var scene = load("res://demo.tscn").instantiate()
	scene.get_node("Playbill").config_path = "user://small_hours_playbill_qa.cfg"
	root.add_child(scene)
	current_scene = scene
	game = current_scene
	shell = game.get_node("Playbill")
	await frames(4)
	assert(paused and shell.screen == "title" and game.elapsed == 0.0)
	var user_file: String = ProjectSettings.globalize_path(shell.config_path)
	if args[0] == "read":
		assert(shell.preferences.values == {"large_type":true,"high_contrast":true,"volume":0})
		assert(shell.get_node("%Shade").theme.default_font_size == 22)
		assert(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Master")))
		assert(DirAccess.remove_absolute(user_file) == OK)
		print("PASS R8 preferences survived a separate process; actual theme and audio bus applied")
		quit()
		return
	if args.size() >= 3: await capture(args[1])
	await key(KEY_ENTER)
	assert(not paused and shell.screen == "game")
	await click(game.get_node("%Ticket"))
	assert(game.tickets == 1 and game.elapsed > 0.0)
	await key(KEY_ESCAPE)
	assert(paused and shell.screen == "pause")
	var frozen: float = game.elapsed
	await frames(14)
	assert(game.elapsed == frozen)
	if args.size() >= 3: await capture(args[2])
	await click(shell.get_node("%PauseSettings"))
	assert(shell.screen == "settings")
	await click(shell.get_node("%Large"))
	await click(shell.get_node("%Contrast"))
	var draft_slider: HSlider = shell.get_node("%Volume")
	draft_slider.grab_focus()
	for i in 16: await key(KEY_LEFT)
	await click(shell.get_node("%TestChime"))
	assert(AudioServer.is_bus_mute(0))
	await key(KEY_ESCAPE)
	assert(shell.screen == "pause" and not AudioServer.is_bus_mute(0))
	assert(shell.preferences.values == {"large_type": false, "high_contrast": false, "volume": 80})
	assert(not FileAccess.file_exists(shell.config_path))
	await click(shell.get_node("%PauseSettings"))
	assert(not shell.get_node("%Large").button_pressed and not shell.get_node("%Contrast").button_pressed and shell.get_node("%Volume").value == 80)
	await click(shell.get_node("%Large"))
	await click(shell.get_node("%Contrast"))
	var slider = shell.get_node("%Volume")
	slider.grab_focus()
	for i in 20: await key(KEY_LEFT)
	assert(slider.value == 0)
	await click(shell.get_node("%TestChime"))
	assert(AudioServer.is_bus_mute(0))
	await click(shell.get_node("%Apply"))
	assert(shell.screen == "pause" and shell.preferences.values.high_contrast and FileAccess.file_exists(shell.config_path))
	await click(shell.get_node("%ToTitle"))
	assert(paused and shell.screen == "title" and shell.has_started)
	await key(KEY_ENTER)
	assert(not paused and shell.screen == "game" and game.tickets == 1)
	await frames(4)
	assert(game.elapsed > frozen)
	await click(shell.get_node("%OpenPause"))
	assert(paused and shell.screen == "pause")
	await key(KEY_F10)
	assert(not paused and shell.screen == "game")
	print("PASS R8 title, pointer/keyboard controls, engine pause/resume, settings cancel/apply, retained session, config write")
	quit()
