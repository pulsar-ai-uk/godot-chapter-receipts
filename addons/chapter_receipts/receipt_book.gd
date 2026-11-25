extends Node
## Accept a chapter receipt once and grant a named inventory item once across all chapters.
## Signals are emitted only after the receipt has been recorded.
signal chapter_recorded(chapter_id: StringName, item_id: StringName)
signal item_granted(item_id: StringName)

var _receipts: Dictionary = {}


func record(chapter_id: StringName, item_id: StringName) -> bool:
	var chapter := String(chapter_id).strip_edges()
	var item := String(item_id).strip_edges()
	if chapter.is_empty() or item.is_empty() or _receipts.has(chapter):
		return false
	var new_item := not _receipts.values().has(item)
	_receipts[chapter] = item
	if new_item:
		item_granted.emit(StringName(item))
	chapter_recorded.emit(StringName(chapter), StringName(item))
	return true


func has_chapter(chapter_id: StringName) -> bool:
	return _receipts.has(String(chapter_id).strip_edges())


func has_item(item_id: StringName) -> bool:
	return _receipts.values().has(String(item_id).strip_edges())


func snapshot() -> Dictionary:
	return {"version": 1, "receipts": _receipts.duplicate()}


func restore(data: Dictionary) -> bool:
	var version: Variant = data.get("version")
	if typeof(version) not in [TYPE_INT, TYPE_FLOAT] or version != 1:
		return false
	var incoming: Variant = data.get("receipts")
	if not incoming is Dictionary:
		return false
	var candidate: Dictionary = {}
	for chapter: Variant in incoming:
		var item: Variant = incoming[chapter]
		if typeof(chapter) != TYPE_STRING or typeof(item) != TYPE_STRING:
			return false
		var key := String(chapter).strip_edges()
		var value := String(item).strip_edges()
		if key.is_empty() or value.is_empty() or candidate.has(key):
			return false
		candidate[key] = value
	_receipts = candidate
	return true

