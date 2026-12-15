extends Node

enum FreeCameraMode {
	DISABLED,
	CONTROLLING,
	VIEWING,
}

var show_attention_markers := false
var show_noise_objects := false
var free_camera_mode: FreeCameraMode

@onready var debug_line: Node = $DebugLine
@onready var developer_overlay: CanvasLayer = $DeveloperOverlay
@onready var developer_console: CanvasLayer = $DeveloperConsole

var _free_camera: Camera3D


func _ready() -> void:
	developer_console.developer_overlay_visibility_changed.connect(_on_developer_overlay_visibility_changed)
	EventBus.load_level_started.connect(_on_load_level_started)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dev_exit"):
		get_tree().quit()

	if event.is_action_pressed("dev_reload"):
		get_tree().reload_current_scene()

	if event.is_action_pressed("toggle_free_camera"):
		free_camera_mode = wrapi(free_camera_mode + 1, 0, 3) as FreeCameraMode
		EventBus.free_camera_mode_changed.emit()
		if free_camera_mode == FreeCameraMode.DISABLED:
			LevelManager.current_player.camera_effects.current = true
			if _free_camera:
				_free_camera.queue_free()
		else:
			if not _free_camera:
				_free_camera = Camera3D.new()
				add_child(_free_camera)
				_free_camera.current = true
				_free_camera.global_transform = LevelManager.current_player.camera_effects.global_transform

	if event is InputEventMouseMotion and free_camera_mode == FreeCameraMode.CONTROLLING:
		var input: Vector2
		input.x = -event.relative.x * 0.002
		input.y = -event.relative.y * 0.002
		_free_camera.rotation.y += input.x
		_free_camera.rotation.x += input.y


func _process(delta: float) -> void:
	if free_camera_mode == FreeCameraMode.CONTROLLING:
		_control_free_camera(delta)


func _on_developer_overlay_visibility_changed(is_visible: bool) -> void:
	developer_overlay.visible = is_visible


func _on_load_level_started() -> void:
	free_camera_mode = FreeCameraMode.DISABLED
	if _free_camera:
		_free_camera.queue_free()


func _control_free_camera(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var dir := _free_camera.global_transform.basis * Vector3(input.x, 0, input.y)
	_free_camera.global_position += dir * 10 * delta
