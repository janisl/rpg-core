class_name SecurityCamera
extends Node3D

enum DetectionMethod {
	TIME,
}

enum DetectorState {
	SEARCHING,
	DETECTING,
	DETECTED,
	OFFLINE
}

signal started_detecting
signal object_detected
signal send_detected_object(object: Node3D)
signal object_no_longer_detected
signal turned_off

@export var audio_stream_player_3d: AudioStreamPlayer3D

@export var detection_ray_cast_3d: RayCast3D
@export var indicator_light: OmniLight3D
@export var detection_area: Area3D 
@export var start_state: DetectorState

@export_category("Detection Settings")
@export var only_detect_player: bool = true
@export var detection_threshold: float = 4.0

@export var detection_method: DetectionMethod = DetectionMethod.TIME
@export var non_player_detection_list: Array[String] = []
@export var alarm_sound: AudioStream

@export_group("Detection indicator settings")
@export var indicator_mesh: MeshInstance3D
@export var color_offline: Color = Color.DARK_GRAY
@export var color_searching: Color = Color.GREEN
@export var color_detecting: Color = Color.YELLOW
@export var color_detected: Color = Color.RED

var _current_state: DetectorState
var _objects_in_detection_area: Array[Node3D]
var _detection_time: float = 0
var _light_tween: Tween


func _ready() -> void:
	add_to_group("persist")

	detection_area.body_entered.connect(_on_body_entered_detection)
	detection_area.body_exited.connect(_on_body_left_detection)

	if !audio_stream_player_3d:
		var players := find_children("", "AudioStreamPlayer3D")
		if len(players) > 0:
			audio_stream_player_3d = players[0]

	if audio_stream_player_3d:
		audio_stream_player_3d.stream = alarm_sound

	_current_state = start_state
	_update_indicator_mesh()


func _physics_process(delta: float) -> void:
	match _current_state:
		DetectorState.OFFLINE:
			return
		DetectorState.SEARCHING:
			_searching()
		DetectorState.DETECTING:
			_detecting(delta)
		DetectorState.DETECTED:
			return


func save_state() -> Dictionary:
	return {
		&"current_state" : _current_state,
		&"detection_time" : _detection_time,
	}


func load_state(state: Dictionary) -> void:
	_current_state = state.get(&"current_state", start_state)
	_detection_time = state.get(&"detection_time", 0.0)


func switch_to_searching() -> void:
	_detection_time = 0
	_current_state = DetectorState.SEARCHING
	if audio_stream_player_3d.playing:
		audio_stream_player_3d.stop()
	_stop_alarm_light()
	_update_indicator_mesh()


func turn_off() -> void:
	if audio_stream_player_3d.playing:
		audio_stream_player_3d.stop()
	_current_state = DetectorState.OFFLINE
	turned_off.emit()
	_update_indicator_mesh()
	_stop_alarm_light()
	indicator_light.light_energy = 0


func _searching() -> void:
	if _objects_in_detection_area.size() > 0:
		if _find_visible_targets_within_detection_area().size() > 0:
			_start_detecting()


func _start_detecting() -> void:
	_current_state = DetectorState.DETECTING
	started_detecting.emit()
	_update_indicator_mesh()


func _detecting(delta: float) -> void:
	var detected_objects := _find_visible_targets_within_detection_area()
	if detected_objects.size() <= 0:
		_stop_detecting()
		return

	_detection_time += delta
	if _detection_time >= detection_threshold:
		_current_state = DetectorState.DETECTED
		_start_alarm_light()
		if audio_stream_player_3d and !audio_stream_player_3d.playing:
			audio_stream_player_3d.play()

		send_detected_object.emit(detected_objects[0])
		object_detected.emit()

		_update_indicator_mesh()
 

func _stop_detecting() -> void:
	_detection_time = 0
	_current_state = DetectorState.SEARCHING
	object_no_longer_detected.emit()
	_update_indicator_mesh()


func _find_visible_targets_within_detection_area() -> Array[Node3D]:
	var visible_targets: Array[Node3D]
	visible_targets.clear()
	for target in _objects_in_detection_area:
		if _object_visibile_for_detector(target):
			visible_targets.append(target)

	return visible_targets


func _object_visibile_for_detector(target: Node3D) -> bool:
	detection_ray_cast_3d.set_target_position(detection_ray_cast_3d.to_local(target.global_position))
	detection_ray_cast_3d.force_raycast_update()
	return detection_ray_cast_3d.get_collider() == target


func _on_body_entered_detection(body: Node3D) -> void:
	if only_detect_player and body.is_in_group(&"player"):
		_objects_in_detection_area.append(body)
	elif !only_detect_player and !body.is_in_group(&"player"):
		if _is_relevant_non_player(body):
			_objects_in_detection_area.append(body)


func _on_body_left_detection(body: Node3D) -> void:
	if only_detect_player and body.is_in_group(&"player"):
		_objects_in_detection_area.erase(body)
	elif _is_relevant_non_player(body):
		_objects_in_detection_area.erase(body)


func _is_relevant_non_player(body: Node3D) -> bool:
	if body.name in non_player_detection_list:
		return true
	else:
		return false


func _start_alarm_light() -> void:
	if _light_tween:
		_stop_alarm_light()
	_light_tween = get_tree().create_tween()
	_light_tween.set_loops()
	_light_tween.tween_property(indicator_light, "light_energy", 6, 1).set_trans(Tween.TRANS_CUBIC)
	_light_tween.tween_property(indicator_light, "light_energy", .1, 1).set_trans(Tween.TRANS_CUBIC)


func _stop_alarm_light() -> void:
	_light_tween.kill()
	_light_tween = null
	indicator_light.light_energy = .1


func _update_indicator_mesh() -> void:
	var indicator_material := indicator_mesh.get_active_material(0)

	match _current_state:
		DetectorState.OFFLINE:
			indicator_material.set_albedo(color_offline)
			indicator_light.light_color = color_offline
		DetectorState.SEARCHING:
			indicator_material.set_albedo(color_searching)
			indicator_light.light_color = color_searching
		DetectorState.DETECTING:
			indicator_material.set_albedo(color_detecting)
			indicator_light.light_color = color_detecting
		DetectorState.DETECTED:
			indicator_material.set_albedo(color_detected)
			indicator_light.light_color = color_detected
