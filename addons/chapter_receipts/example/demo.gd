extends Control

const BOOK = preload("../receipt_book.gd")
const CHAPTER = preload("chapter.gd")
const CHECKPOINT = preload("checkpoint.gd")
const ROUTE_STRIP = preload("route_strip.gd")
const ROUTE_KEY := "route_key"

var book := BOOK.new()
var editorial := CHAPTER.new()
var dispatch := CHAPTER.new()
var inventory: Array[String] = []
var route_strip := ROUTE_STRIP.new()
var gate_open := false
var ledger_events := 0
var item_events := 0
var state_label: Label
var notice: Label
var unlock_button: Button
var load_button: Button


func _ready() -> void:
	add_child(book)
	for chapter in [editorial, dispatch]:
		add_child(chapter)
		chapter.completed.connect(_on_chapter_completed)
	editorial.chapter_id = &"archive"
	dispatch.chapter_id = &"dispatch"
	editorial.item_id = ROUTE_KEY
	dispatch.item_id = ROUTE_KEY
	book.chapter_recorded.connect(_on_recorded)
	book.item_granted.connect(_on_granted)
	_build_ui()
	_show_state()


func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	scroll.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	margin.add_child(column)
	var title := _label("Chapter Receipts", 38)
	column.add_child(title)
	column.add_child(_label("The archive and dispatch desk issue the same route key. Collect it at either desk and spend it to open the departure gate.", 18))
	column.add_child(route_strip)
	var actions := _actions(column)
	var first := _button(actions, "CompleteArchive", "Complete archive", editorial.complete)
	_button(actions, "CompleteDispatch", "Complete dispatch", dispatch.complete)
	unlock_button = _button(actions, "UnlockGate", "Unlock gate", _unlock_gate)
	column.add_child(HSeparator.new())
	state_label = _label("", 21)
	state_label.add_theme_color_override("font_color", Color("#f6ce8e"))
	column.add_child(state_label)
	notice = _label("Visit either desk to collect the route key.", 17)
	column.add_child(notice)
	column.add_child(HSeparator.new())
	column.add_child(_label("Checkpoint", 23))
	column.add_child(_label("Save, close the game, then reopen it and load your checkpoint. The gate and your inventory are saved together.", 16))
	var checkpoints := _actions(column)
	_button(checkpoints, "SaveCheckpoint", "Save checkpoint", _save_checkpoint)
	load_button = _button(checkpoints, "LoadCheckpoint", "Load checkpoint", _load_checkpoint)
	_button(checkpoints, "ReloadSnapshot", "Test in-memory reload", _round_trip)
	first.grab_focus()


func _label(caption: String, size_px: int) -> Label:
	var label := Label.new()
	label.text = caption
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size_px)
	return label


func _actions(column: VBoxContainer) -> HFlowContainer:
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", 10)
	actions.add_theme_constant_override("v_separation", 8)
	column.add_child(actions)
	return actions


func _button(row: HFlowContainer, node_name: String, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.custom_minimum_size.y = 44
	button.pressed.connect(action)
	row.add_child(button)
	return button


func _on_chapter_completed(chapter_id: StringName, item_id: StringName) -> void:
	var had_key := book.has_item(item_id)
	if not book.record(chapter_id, item_id):
		notice.text = "Already recorded. Revisiting this desk grants nothing."
	elif had_key:
		notice.text = "Second desk recorded. Both desks issue the same key, so you keep your current inventory."
	else:
		notice.text = "Route key received. You can now unlock the departure gate."
	_show_state()


func _on_recorded(_chapter_id: StringName, _item_id: StringName) -> void:
	ledger_events += 1


func _on_granted(item_id: StringName) -> void:
	item_events += 1
	inventory.append(String(item_id))


func _unlock_gate() -> void:
	if gate_open or not inventory.has(ROUTE_KEY):
		return
	inventory.erase(ROUTE_KEY)
	gate_open = true
	notice.text = "Gate unlocked. Try the second desk or revisit the first. The spent key stays spent."
	_show_state()


func _game_state() -> Dictionary:
	return {"version": 1, "book": book.snapshot(), "inventory": inventory.duplicate(), "gate_open": gate_open}


func _restore_game(state: Variant) -> bool:
	if not state is Dictionary or state.get("version") != 1:
		return false
	var saved_book: Variant = state.get("book")
	var saved_items: Variant = state.get("inventory")
	var saved_gate: Variant = state.get("gate_open")
	if not saved_book is Dictionary or not saved_items is Array or not saved_gate is bool:
		return false
	if saved_items != [] and saved_items != [ROUTE_KEY]:
		return false
	var candidate := BOOK.new()
	var valid := candidate.restore(saved_book)
	var held: bool = not saved_items.is_empty()
	valid = valid and candidate.has_item(ROUTE_KEY) == (held or saved_gate) and not (held and saved_gate)
	candidate.free()
	if not valid:
		return false
	book.restore(saved_book)
	inventory.assign(saved_items)
	gate_open = saved_gate
	return true


func _save_checkpoint() -> void:
	var error := CHECKPOINT.write(_game_state())
	if error == OK:
		notice.text = "Checkpoint saved. Close and reopen the game, then choose Load checkpoint."
	else:
		notice.text = "Could not save checkpoint (%s). Your current game is still open." % error_string(error)
	_show_state()


func _load_checkpoint() -> void:
	if _restore_game(CHECKPOINT.read()):
		notice.text = "Checkpoint loaded. The gate and inventory are restored. No reward was granted."
	else:
		notice.text = "Could not load this checkpoint. Your current game is intact."
	_show_state()


func _round_trip() -> void:
	if _restore_game(JSON.parse_string(JSON.stringify(_game_state()))):
		notice.text = "Restored from memory. No reward was granted."
	_show_state()


func _show_state() -> void:
	route_strip.update_route(book.has_chapter(&"archive"), book.has_chapter(&"dispatch"), inventory.has(ROUTE_KEY), gate_open)
	var count: int = book.snapshot().receipts.size()
	var receipts := "%d chapter receipt" % count if count == 1 else "%d chapter receipts" % count
	var key := "Key in inventory" if inventory.has(ROUTE_KEY) else "No key in inventory"
	var gate := "Gate open" if gate_open else "Gate locked"
	state_label.text = "%s   ·   %s   ·   %s" % [receipts, key, gate]
	unlock_button.disabled = gate_open or inventory.is_empty()
	load_button.disabled = not FileAccess.file_exists(CHECKPOINT.PATH)
