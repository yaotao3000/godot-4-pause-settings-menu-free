# Godot 4 Pause & Persistent Settings Menu
Run the Matinee sample in Godot 4.6. Its code and geometric placeholder art are MIT licensed.
[Pause / Settings / Menu Shell on itch.io](https://yaotao3000.itch.io/achievement-milestone-icons) includes illustrated artwork and a Start Kit adapter ($2.94 on sale, $4.90 regular). [Get all eight Godot systems for $14.90](https://itch.io/s/230500/small-hours-godot-46-systems-launch-sale) through Dec 19 at 16:00 UTC (Dec 20 at 00:00 in Beijing).

![Godot 4.6 showing the Matinee menu and its display and volume settings](docs/matinee-settings.gif)

## Try the menu

Download the [v1.0.1 ZIP](https://github.com/yaotao3000/godot-4-pause-settings-menu-free/releases/tag/v1.0.1), extract it, import `project.godot` in Godot 4.6 Standard and press **F5**.

1. Open the booth and stamp a ticket. Press **Esc** or **F10** to pause the shift clock.
2. Open Settings. Change the font size, contrast and volume. **Test chime** plays a generated tone at the draft volume.
3. Select **Cancel** to discard the draft and restore the original audio level. Open Settings again to see the saved values.
4. Set the options and select **Apply**. Quit and reopen the project to verify the same preferences load.

The shift clock and ticket count belong to the running session. The three settings are written to `user://matinee_menu_preferences.cfg`.

## Project files

| File | Role |
| --- | --- |
| `demo.tscn`, `demo.gd` | Stamp tickets and run the pausable clock |
| `playbill/shell.tscn`, `playbill/shell.gd` | Title, pause, settings, focus, cancel and generated chime |
| `playbill/preferences.gd` | Validate the versioned ConfigFile and commit it after a successful write |
| `playbill/geometry_stage.gd`, `playbill/playbill.tres` | Simple code-drawn shapes and native Godot control styles |

Run `godot --headless --path . --script tests/acceptance.gd -- write` and then repeat with `-- read` to test across two processes. These commands use the test-only preferences file.

## License and production

The MIT [LICENSE](LICENSE) covers code, procedural art, documentation and captures in `docs/`. Codex assisted the GDScript adaptation, documentation and recording. The scene art is drawn by GDScript, the chime is synthesized by code, and the GIF is a Godot 4.6 recording.
