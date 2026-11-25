extends Node
## Stand-in for a chapter that may replay after a player revisits a room.
signal completed(chapter_id: StringName, item_id: StringName)

var chapter_id: StringName
var item_id: StringName


func complete() -> void:
	completed.emit(chapter_id, item_id)

