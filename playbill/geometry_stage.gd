extends Control
## Geometric placeholder made of rectangles, lines and a circle.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var unit := size / Vector2(960.0, 620.0)
	draw_set_transform(Vector2.ZERO, 0.0, unit)
	draw_rect(Rect2(0, 0, 960, 620), Color("#32313e"))
	draw_rect(Rect2(0, 390, 960, 230), Color("#494253"))
	draw_circle(Vector2(745, 192), 140, Color("#514352"), true, -1.0, true)
	draw_rect(Rect2(586, 150, 321, 302), Color("#996668"))
	draw_rect(Rect2(599, 162, 295, 284), Color("#35303e"))
	draw_rect(Rect2(614, 174, 146, 212), Color("#ffd58b"))
	draw_rect(Rect2(624, 192, 126, 122), Color("#4b404e"))
	draw_rect(Rect2(769, 174, 113, 272), Color("#77556b"))
	draw_rect(Rect2(784, 190, 83, 242), Color("#493746"))
	draw_circle(Vector2(851, 323), 6, Color("#ffd58b"))
	draw_rect(Rect2(604, 202, 164, 13), Color("#e6a77a"))
	draw_rect(Rect2(600, 386, 169, 18), Color("#dda377"))
	for x in range(608, 760, 18):
		draw_line(Vector2(x, 232), Vector2(x, 261), Color("#92737e"), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(631, 294), "T I C K E T S", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffdf9e"))
	draw_line(Vector2(524, 447), Vector2(935, 447), Color("#c48981"), 4.0)
