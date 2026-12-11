extends Node

const SAVE_VERSION = 1
const TEMP_SLOT = "temp"
const SAVES_ROOT = "user://saves/"
const STATE_FILE_EXT = ".tres"
const TITLE_SCENE_PATH = "res://levels/title/title.tscn"

var current_player: Player
var is_loading := false

var world_properties: Dictionary

var _current_loading_level: String
var _current_connector_name: String


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_clear_slot(TEMP_SLOT)


func _process(_delta: float) -> void:
	if _current_loading_level:
		_process_loading_level()


func _exit_tree() -> void:
	_clear_slot(TEMP_SLOT)


func show_title() -> void:
	_clear_slot(TEMP_SLOT)
	_start_loading_level(TITLE_SCENE_PATH)


func start_new_game(level_name: String) -> void:
	_clear_slot(TEMP_SLOT)
	world_properties.clear()
	_start_loading_level(level_name)
	EventBus.new_game_started.emit()


func load_game(slot: String) -> void:
	if !_player_state_exists(slot):
		return

	if not _copy_slot(slot, TEMP_SLOT):
		return

	var state := _read_player_state(TEMP_SLOT)
	_start_loading_level(state.current_scene_path)


func save_game(slot: String, screenshot_image: Image) -> void:
	if not GameManager.can_save():
		return

	_save_to_temp(screenshot_image)
	_copy_slot(TEMP_SLOT, slot)


func delete_save(slot: String) -> bool:
	var path := _get_slot_path(slot)
	if not DirAccess.dir_exists_absolute(path):
		return false
	OS.move_to_trash(ProjectSettings.globalize_path(path))
	return true


func transition_to_level(level_path: String, connector_name: String) -> void:
	get_tree().paused = true
	await UserInterface.show_loading_screen(level_path)
	_save_to_temp(null)

	_current_connector_name = connector_name
	_start_loading_level(level_path)
	await EventBus.load_level_finished

	await UserInterface.hide_loading_screen()
	get_tree().paused = false


func list_save_slots() -> Array[SaveSlotInfo]:
	var result: Array[SaveSlotInfo]
	var dir := DirAccess.open(SAVES_ROOT)
	if not dir:
		return result

	dir.list_dir_begin()
	var slot_name := dir.get_next();
	while slot_name != "":
		if dir.current_is_dir() and slot_name != TEMP_SLOT:
			result.append(get_save_slot_info(slot_name))
		slot_name = dir.get_next()
	result.sort_custom(_compare_slot_infos)
	return result


func get_next_available_slot() -> String:
	for i in 1000:
		if not DirAccess.dir_exists_absolute(_get_slot_path(str(i))):
			return str(i)
	return "9999"


func get_save_slot_info(slot: String) -> SaveSlotInfo:
	if not _player_state_exists(slot):
		return null
	var state := _read_player_state(slot)
	var info := SaveSlotInfo.new()
	info.slot = slot
	info.current_scene_path = state.current_scene_path
	info.savetime = state.savetime
	return info


func get_slot_screenshot(slot: String) -> ImageTexture:
	var image := _read_screenshot(slot)
	return ImageTexture.create_from_image(image) if image else null


func _start_loading_level(level_path: String) -> void:
	is_loading = true
	EventBus.load_level_started.emit()
	_current_loading_level = level_path
	ResourceLoader.load_threaded_request(_current_loading_level, "", false, ResourceLoader.CACHE_MODE_IGNORE)


func _process_loading_level() -> void:
	var progress_array: Array[float]
	var status := ResourceLoader.load_threaded_get_status(_current_loading_level, progress_array)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_handle_level_loaded()
	elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		var progress_value := progress_array[0] if typeof(progress_array[0]) == TYPE_FLOAT else 0.0
		EventBus.load_level_progress.emit(progress_value)
	else:
		assert(false, "Level load failed")
		show_title()


func _handle_level_loaded() -> void:
	var packed_scene := ResourceLoader.load_threaded_get(_current_loading_level)
	var connector_name := _current_connector_name
	var is_title := _current_loading_level == TITLE_SCENE_PATH
	_current_loading_level = ""
	_current_connector_name = ""

	get_tree().change_scene_to_packed(packed_scene)
	await get_tree().scene_changed
	await get_tree().process_frame

	if not is_title:
		_load_from_temp()
		if connector_name:
			get_tree().current_scene.move_player_to_connector(current_player, connector_name)

	is_loading = false
	EventBus.load_level_finished.emit()


func _load_from_temp() -> void:
	_load_level_state(TEMP_SLOT, _get_current_level_state_name())
	_load_player_state(TEMP_SLOT, current_player)


func _save_to_temp(screenshot_image: Image) -> void:
	_save_level_state(TEMP_SLOT, _get_current_level_state_name())
	_save_player_state(TEMP_SLOT, current_player)
	_write_screenshot(TEMP_SLOT, screenshot_image)


func _load_player_state(slot: String, player: Player) -> void:
	if not _player_state_exists(slot):
		return
	var state := _read_player_state(slot)
	player.load_state(state.state)
	_load_persist_object_components(player, state.state)
	QuestManager.quests = state.quests
	world_properties = state.world_properties


func _save_player_state(slot: String, player: Player) -> void:
	var state := PlayerState.new()
	state.version = SAVE_VERSION
	state.current_scene_path = get_tree().current_scene.scene_file_path
	state.savetime = int(Time.get_unix_time_from_system())
	state.state = player.save_state()
	state.quests = QuestManager.quests
	state.world_properties = world_properties
	_save_persist_object_components(player, state.state)
	_write_player_state(slot, state)


func _load_level_state(slot: String, level_name: String) -> void:
	if not _level_state_exists(slot, level_name):
		return
	var state := _read_level_state(slot, level_name)
	_load_level_objects(state)


func _save_level_state(slot: String, level_name: String) -> void:
	var state := LevelState.new()
	state.version = SAVE_VERSION
	_save_level_objects(state)
	_write_level_state(slot, level_name, state)


func _load_level_objects(state: LevelState) -> void:
	var existing_objects := _gather_existing_persist_objects()
	_create_missing_persist_objects(existing_objects, state.saved_objects)
	_free_deleted_persist_objects(existing_objects, state.saved_objects)
	_load_persist_object_states(existing_objects, state.saved_objects)


func _gather_existing_persist_objects() -> Dictionary[NodePath, Node]:
	var existing_objects: Dictionary[NodePath, Node]
	for obj in get_tree().get_nodes_in_group("persist"):
		existing_objects[obj.get_path()] = obj
	return existing_objects


func _create_missing_persist_objects(existing_objects: Dictionary[NodePath, Node], saved_objects: Dictionary[NodePath, Dictionary]) -> void:
	for obj_path in saved_objects:
		if existing_objects.has(obj_path):
			continue

		var obj_state := saved_objects[obj_path]
		var parent := get_node(obj_state.parent_path)
		assert(parent, "Missing parent")
		assert(obj_state.scene_file_path, "Dynamic object without a scene")

		var obj: Node = load(obj_state.scene_file_path).instantiate()
		parent.add_child(obj)
		obj.name = obj_state.name
		existing_objects[obj_path] = obj


func _free_deleted_persist_objects(existing_objects: Dictionary[NodePath, Node], saved_objects: Dictionary[NodePath, Dictionary]) -> void:
	var paths := existing_objects.keys()
	for obj_path: NodePath in paths:
		if saved_objects.has(obj_path):
			continue
		existing_objects[obj_path].queue_free()
		existing_objects.erase(obj_path)


func _load_persist_object_states(existing_objects: Dictionary[NodePath, Node], saved_objects: Dictionary[NodePath, Dictionary]) -> void:
	for obj_path in saved_objects:
		var obj := existing_objects[obj_path]
		assert(obj.has_method("load_state"), "Missing load state method")
		obj.load_state(saved_objects[obj_path])
		_load_persist_object_components(obj, saved_objects[obj_path])


func _save_level_objects(state: LevelState) -> void:
	var objects_to_persist := get_tree().get_nodes_in_group("persist")
	for obj in objects_to_persist:
		assert(obj.has_method("save_state"), "Missing save_state method")
		var obj_state: Dictionary = obj.save_state()
		obj_state.scene_file_path = obj.scene_file_path
		obj_state.name = obj.name
		obj_state.parent_path = obj.get_parent().get_path()
		_save_persist_object_components(obj, obj_state)
		state.saved_objects[obj.get_path()] = obj_state


func _load_persist_object_components(object: Node, state: Dictionary) -> void:
	for node in object.get_children():
		if not node.is_in_group("persist_component"):
			continue
		var node_state := state.get(node.name, null) as Dictionary
		if not node_state:
			continue
		assert(node.has_method("load_state"), "Missing load state method")
		node.load_state(node_state)


func _save_persist_object_components(object: Node, state: Dictionary) -> void:
	for node in object.get_children():
		if not node.is_in_group("persist_component"):
			continue
		assert(node.has_method("save_state"), "Missing load state method")
		state[node.name] = node.save_state()


func _get_current_level_state_name() -> String:
	var path := get_tree().current_scene.scene_file_path
	return path.replace("res://", "").replace(".tscn", "").replace("/", "_")


func _get_player_state_file_name(slot: String) -> String:
	return _get_slot_path(slot) + "player" + STATE_FILE_EXT


func _read_player_state(slot: String) -> PlayerState:
	var path := _get_player_state_file_name(slot)
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


func _write_player_state(slot: String, state: PlayerState) -> void:
	_create_slot_dir(slot)
	var path := _get_player_state_file_name(slot)
	ResourceSaver.save(state, path, ResourceSaver.FLAG_CHANGE_PATH)


func _player_state_exists(slot: String) -> bool:
	var path := _get_player_state_file_name(slot)
	return FileAccess.file_exists(path)


func _get_level_state_file_name(slot: String, level_name: String) -> String:
	return _get_slot_path(slot) + level_name + STATE_FILE_EXT


func _read_level_state(slot: String, level_name: String) -> LevelState:
	var path := _get_level_state_file_name(slot, level_name)
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


func _write_level_state(slot: String, level_name: String, state: LevelState) -> void:
	_create_slot_dir(slot)
	var path := _get_level_state_file_name(slot, level_name)
	ResourceSaver.save(state, path, ResourceSaver.FLAG_CHANGE_PATH)


func _level_state_exists(slot: String, level_name: String) -> bool:
	var path := _get_level_state_file_name(slot, level_name)
	return FileAccess.file_exists(path)


func _get_screenshot_file_name(slot: String) -> String:
	return _get_slot_path(slot) + "screenshot.png"


func _read_screenshot(slot: String) -> Image:
	var path := _get_screenshot_file_name(slot)
	if FileAccess.file_exists(path):
		return Image.load_from_file(path)
	return null


func _write_screenshot(slot: String, image: Image) -> void:
	if not image:
		return
	_create_slot_dir(slot)
	var path := _get_screenshot_file_name(slot)
	image.save_png(path)


func _get_slot_path(slot: String) -> String:
	return SAVES_ROOT + slot + "/"


func _create_slot_dir(slot: String) -> void:
	var path := _get_slot_path(slot)
	DirAccess.make_dir_recursive_absolute(path)


func _clear_slot(slot: String) -> void:
	var path := _get_slot_path(slot)
	var dir := DirAccess.open(path)
	if not dir:
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if dir.remove(file_name) != OK:
			print("Deleting file " + file_name + " failed.")
		file_name = dir.get_next()

	if DirAccess.remove_absolute(path) != OK:
		print("Deleting slot dir failed.")


func _copy_slot(slot_from: String, slot_to: String) -> bool:
	_clear_slot(slot_to)
	_create_slot_dir(slot_to)

	var from_path := _get_slot_path(slot_from)
	var to_path := _get_slot_path(slot_to)
	var from_dir := DirAccess.open(from_path)
	if not from_dir:
		return false
	from_dir.list_dir_begin()
	var file_name := from_dir.get_next()
	while file_name != "":
		if from_dir.copy(from_path + file_name, to_path + file_name, -1) != OK:
			print("Copying file " + file_name + " failed.")
			return false
		file_name = from_dir.get_next()
	return true


func _compare_slot_infos(s1: SaveSlotInfo, s2: SaveSlotInfo) -> bool:
	return s1.savetime > s2.savetime
