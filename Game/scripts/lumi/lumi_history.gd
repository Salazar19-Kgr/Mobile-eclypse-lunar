extends RefCounted
## Historial de lo que Lumi ha dicho, para consultar consejos y explicaciones mas tarde.

const MAX_ENTRIES := 50
const SAVE_PATH := "user://lumi_history.json"

var entries: Array = []

func add(id: String, text: String) -> void:
	entries.append({"id": id, "text": text})
	while entries.size() > MAX_ENTRIES:
		entries.pop_front()

func clear() -> void:
	entries.clear()

func save_to_disk(path: String = SAVE_PATH) -> int:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(entries))
	return OK

func load_from_disk(path: String = SAVE_PATH) -> void:
	if not FileAccess.file_exists(path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) == TYPE_ARRAY:
		entries = data.slice(maxi(0, data.size() - MAX_ENTRIES))
