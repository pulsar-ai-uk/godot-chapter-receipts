extends ColorRect

const CHECKPOINT := "user://moss_berry_receipt_v1.json"
const CHAPTER := &"orchard_gate"
const REWARD := &"wild_berry"

var berry_count := 0
var _standalone: Window
var _previous_size: Vector2i
var _previous_aspect: Window.ContentScaleAspect


func _ready() -> void:
	if get_parent() == get_tree().root:
		_standalone = get_window()
		_previous_size = _standalone.content_scale_size
		_previous_aspect = _standalone.content_scale_aspect
		_standalone.content_scale_size = Vector2i(320, 320)
		_standalone.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	%Book.item_granted.connect(_receive_reward)
	%Complete.pressed.connect(_complete_chapter)
	%Spend.pressed.connect(_spend_berry)
	%Save.pressed.connect(_save_checkpoint)
	%Load.pressed.connect(_load_checkpoint)
	%Reset.pressed.connect(_reset_example)
	resized.connect(_fit_page)
	_fit_page()
	_refresh()
	if %Load.disabled:
		%Complete.grab_focus()
	else:
		%Status.text = "A saved page is ready to load."
		%Load.grab_focus()


func _exit_tree() -> void:
	if is_instance_valid(_standalone):
		_standalone.content_scale_size = _previous_size
		_standalone.content_scale_aspect = _previous_aspect


func _fit_page() -> void:
	%Page.custom_minimum_size.x = clampf(size.x - 16.0, 270.0, 520.0)


func _receive_reward(item: StringName) -> void:
	if item == REWARD:
		berry_count += 1


func _complete_chapter() -> void:
	if %Book.record(CHAPTER, REWARD):
		%Status.text = "You picked one berry at the gate."
	else:
		%Status.text = "Already picked. The gate gives no second berry."
	_refresh()


func _spend_berry() -> void:
	if berry_count == 0:
		return
	berry_count -= 1
	if %Spend.has_focus():
		%Save.grab_focus()
	%Status.text = "Berry used. Its receipt stays in the ledger."
	_refresh()


func _refresh() -> void:
	var picked: bool = %Book.has_chapter(CHAPTER)
	%Count.text = "×%d" % berry_count
	%Berries.visible = berry_count > 0
	%Entry.text = "Gate reward recorded" if picked else "Gate reward unclaimed"
	%Complete.text = "Revisit chapter" if picked else "Finish chapter"
	%Spend.disabled = berry_count == 0
	%Spend.focus_mode = Control.FOCUS_NONE if %Spend.disabled else Control.FOCUS_ALL
	%Load.disabled = not FileAccess.file_exists(CHECKPOINT)
	%Load.focus_mode = Control.FOCUS_NONE if %Load.disabled else Control.FOCUS_ALL


func _save_checkpoint() -> void:
	var state := {"version": 1, "berry_count": berry_count, "book": %Book.snapshot()}
	var temporary := "%s.%d.tmp" % [CHECKPOINT, OS.get_process_id()]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		%Status.text = "Could not open the checkpoint for writing."
		return
	var stored := file.store_string(JSON.stringify(state))
	file.flush()
	var error := file.get_error()
	file.close()
	if stored and error == OK:
		error = DirAccess.rename_absolute(temporary, CHECKPOINT)
	if not stored or error != OK:
		DirAccess.remove_absolute(temporary)
		%Status.text = "Could not save. The previous checkpoint is intact."
		return
	%Status.text = "Saved. Reopen the scene and choose Load."
	_refresh()


func _load_checkpoint() -> void:
	var file := FileAccess.open(CHECKPOINT, FileAccess.READ)
	if file == null:
		%Status.text = "Could not open the checkpoint."
		return
	var decoded := JSON.new()
	var error := decoded.parse(file.get_as_text())
	file.close()
	var state: Variant = decoded.data
	if error != OK or not _valid_checkpoint(state) or not %Book.restore(state.book):
		%Status.text = "Invalid checkpoint. Your open ledger is intact."
		return
	berry_count = int(state.berry_count)
	%Status.text = "Checkpoint loaded. Try the orchard gate again."
	_refresh()


func _valid_checkpoint(state: Variant) -> bool:
	if not state is Dictionary or typeof(state.get("version")) not in [TYPE_FLOAT, TYPE_INT] or state.version != 1:
		return false
	var count: Variant = state.get("berry_count")
	if typeof(count) not in [TYPE_FLOAT, TYPE_INT] or (count != 0 and count != 1):
		return false
	var book: Variant = state.get("book")
	if not book is Dictionary:
		return false
	var entries: Variant = book.get("receipts")
	if not entries is Dictionary:
		return false
	if entries.is_empty():
		return count == 0
	return entries.size() == 1 and entries.get(String(CHAPTER)) == String(REWARD)


func _reset_example() -> void:
	if FileAccess.file_exists(CHECKPOINT) and DirAccess.remove_absolute(CHECKPOINT) != OK:
		%Status.text = "Could not clear the saved page."
		return
	%Book.restore({"version": 1, "receipts": {}})
	berry_count = 0
	%Slot.set_pressed_no_signal(false)
	%Status.text = "Cleared the example. The gate is ready."
	_refresh()
	%Complete.grab_focus()
