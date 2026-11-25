extends Control

const BOOK = preload("../receipt_book.gd")
const CHAPTER = preload("chapter.gd")

var book := BOOK.new()
var editorial := CHAPTER.new()
var dispatch := CHAPTER.new()
var state_label: Label
var notice: Label
var ledger_events := 0
var item_events := 0


func _ready() -> void:
	add_child(book)
	for chapter in [editorial, dispatch]:
		add_child(chapter)
		chapter.completed.connect(_on_chapter_completed)
	editorial.chapter_id = &"archive"
	dispatch.chapter_id = &"dispatch"
	editorial.item_id = &"route_key"
	dispatch.item_id = &"route_key"
	book.chapter_recorded.connect(_on_recorded)
	book.item_granted.connect(_on_granted)
	_build_ui()
	_show_state()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 15)
	margin.add_child(column)
	var title := Label.new()
	title.text = "Chapter Receipts"
	title.add_theme_font_size_override("font_size", 43)
	column.add_child(title)
	var lead := Label.new()
	lead.text = "Two chapters offer the same route key. Complete either chapter twice, then finish the other."
	lead.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(lead)
	var first := _button("Complete archive", editorial.complete)
	var second := _button("Complete dispatch", dispatch.complete)
	first.name = "CompleteArchive"
	second.name = "CompleteDispatch"
	var actions := HBoxContainer.new()
	actions.add_child(first)
	actions.add_child(second)
	column.add_child(actions)
	column.add_child(HSeparator.new())
	state_label = Label.new()
	state_label.add_theme_font_size_override("font_size", 25)
	column.add_child(state_label)
	notice = Label.new()
	notice.text = "Awaiting first chapter."
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(notice)
	var restore_button := _button("Simulate save and reload", _round_trip)
	restore_button.name = "ReloadSnapshot"
	restore_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(restore_button)
	first.grab_focus()


func _button(caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.pressed.connect(action)
	return button


func _on_chapter_completed(chapter_id: StringName, item_id: StringName) -> void:
	var accepted := book.record(chapter_id, item_id)
	notice.text = "Recorded %s." % chapter_id if accepted else "Replay ignored. The existing receipt is intact."
	_show_state()


func _on_recorded(_chapter_id: StringName, _item_id: StringName) -> void:
	ledger_events += 1


func _on_granted(_item_id: StringName) -> void:
	item_events += 1


func _round_trip() -> void:
	var restored_data: Dictionary = JSON.parse_string(JSON.stringify(book.snapshot()))
	if book.restore(restored_data):
		notice.text = "Restored from JSON. Neither signal fired during loading."
	_show_state()


func _show_state() -> void:
	state_label.text = "%d chapter receipt(s)    ·    %d route key(s) granted" % [ledger_events, item_events]

