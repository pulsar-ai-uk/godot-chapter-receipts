extends Control

const PAPER := Color("#eedbb6")
const INK := Color("#293b39")
const RED := Color("#9c432d")
const RULE := Color("#ad9e80")

var archive_punched := false
var dispatch_punched := false
var key_held := false
var gate_open := false


func _ready() -> void:
	custom_minimum_size.y = 86
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func update_route(archive: bool, dispatch: bool, held: bool, opened: bool) -> void:
	archive_punched = archive
	dispatch_punched = dispatch
	key_held = held
	gate_open = opened
	queue_redraw()


func _draw() -> void:
	var width := size.x
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	var centers := [width * 0.16, width * 0.40, width * 0.65, width * 0.87]
	for x: float in [width * 0.535, width * 0.76]:
		for y in range(5, int(size.y) - 4, 6):
			draw_line(Vector2(x, y), Vector2(x, y + 2), RULE, 1.0)
	_punch(centers[0], archive_punched, "Archive")
	_punch(centers[1], dispatch_punched, "Dispatch")
	var key_pos := Vector2(centers[2], 30)
	if key_held:
		draw_arc(key_pos + Vector2(-12, 0), 7, 0, TAU, 28, INK, 3.0, true)
		draw_polyline(PackedVector2Array([key_pos + Vector2(-5, 0), key_pos + Vector2(15, 0), key_pos + Vector2(15, 7)]), INK, 3.0, true)
		draw_line(key_pos + Vector2(9, 0), key_pos + Vector2(9, 5), INK, 3.0, true)
	else:
		draw_line(key_pos + Vector2(-10, 0), key_pos + Vector2(10, 0), RULE, 2.0, true)
	var key_caption := "Spent key" if gate_open else ("Key held" if key_held else "No key")
	if width < 300.0:
		key_caption = "Spent" if gate_open else ("Held" if key_held else "No key")
	_caption(centers[2], key_caption)
	var hinge := Vector2(centers[3] - 14, 37)
	draw_line(hinge + Vector2(0, 9), hinge + Vector2(0, -9), INK, 3.0, true)
	draw_line(hinge + Vector2(28, 9), hinge + Vector2(28, -9), INK, 3.0, true)
	var end := hinge + (Vector2(17, -23) if gate_open else Vector2(28, 0))
	draw_line(hinge, end, RED if gate_open else INK, 4.0, true)
	draw_circle(hinge, 3, INK, true, -1, true)
	var gate_caption := "Open" if gate_open else "Locked"
	_caption(centers[3], gate_caption if width < 300.0 else gate_caption + " gate")


func _punch(x: float, punched: bool, caption: String) -> void:
	var center := Vector2(x, 30)
	if punched:
		draw_circle(center, 12, RED, true, -1, true)
		draw_polyline(PackedVector2Array([center + Vector2(-6, 0), center + Vector2(-2, 4), center + Vector2(6, -5)]), PAPER, 2.5, true)
	else:
		draw_arc(center, 11, 0, TAU, 32, RULE, 2.0, true)
	_caption(x, caption)


func _caption(x: float, caption: String) -> void:
	var font := ThemeDB.fallback_font
	var font_size := 13 if size.x < 390.0 else 16
	var length := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2(x - length / 2.0, 68), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, INK)
