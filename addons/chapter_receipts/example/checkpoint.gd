extends RefCounted

const PATH := "user://chapter_receipts_example_v1.json"


static func write(state: Dictionary) -> Error:
	var temporary := "%s.%d.tmp" % [PATH, OS.get_process_id()]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var stored := file.store_string(JSON.stringify(state))
	file.flush()
	var error := file.get_error()
	file.close()
	if stored and error == OK:
		error = DirAccess.rename_absolute(temporary, PATH)
	elif error == OK:
		error = ERR_FILE_CANT_WRITE
	if error != OK:
		DirAccess.remove_absolute(temporary)
	return error


static func read() -> Variant:
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		return null
	return JSON.parse_string(file.get_as_text())
