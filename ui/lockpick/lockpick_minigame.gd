class_name LockpickMinigame
extends Node3D

const MIN_PICK_PIVOT_ANGLE := -90.0
const MAX_PICK_PIVOT_ANGLE := 90.0
const MAX_KEYHOLE_PIVOT_ANGLE := -90.0

signal unlocked
signal cancelled
signal lockpick_broke

@export var lockpick_move_sensitivity := 0.003

@export var lockpick_pivot: Node3D
@export var keyhole_pivot: Node3D

@export var lockpick_health_max := 5.0
@export_range(1, 10, 0.5, "Default = 2.0") var lockpick_damage_per_second_min := 2.0
@export_range(1, 10, 0.5, "Default = 8.0") var lockpick_damage_per_second_max := 8.0

@export var keyhole_rotation_speed := 4.0

@export_subgroup("Skill Settings")
@export var min_sweet_spot_width := 3.0
@export var max_sweet_spot_width := 45.0
@export var success_angle := -85.0
@export var attribute_influences_lockpick_health := false

@export_subgroup("Animations")
@export var start_animation := "start"
@export var grab_new_lockpick_animation := "grab_new_lockpick"
@export var jiggle_animation := "jiggle_lock"
@export var lockpick_break_animation := "lockpick_breaks"
@export var unlock_animation := "unlocking"

@export_subgroup("Audio")
@export var unlock_sound: AudioStream
@export var jiggle_sound: AudioStream
@export var lockpick_break_sound: AudioStream

var _lockpick_health: float:
	set(value):
		_lockpick_health = maxf(value, 0)

var _is_unlocked := false
var _is_turning_keyhole := false
var _is_changing_lockpicks := false
var _is_jiggling := false

var _effective_difficulty: float
var _sweet_spot_width: float
var _sweet_spot := 0.0

var _lockpick_attribute: BaseAttribute

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_lockpick_health = lockpick_health_max

	animation_player.play(start_animation)
	await animation_player.animation_finished

	_place_sweetspot()

	EventBus.in_game_screen_closed.connect(_on_in_game_screen_closed)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if not _is_turning_keyhole and not _is_changing_lockpicks and not _is_unlocked:
			lockpick_pivot.rotate_z(-event.relative.x * lockpick_move_sensitivity)
			lockpick_pivot.rotation.z = clampf(lockpick_pivot.rotation.z, deg_to_rad(MIN_PICK_PIVOT_ANGLE), deg_to_rad(MAX_PICK_PIVOT_ANGLE))


func _physics_process(delta: float) -> void:
	if not _is_unlocked:
		_handle_keyhole(delta)


func intialize(player: Player, difficulty: float) -> void:
	_lockpick_attribute = player.player_attributes.get(BaseAttribute.AttributeType.LOCKPICKING)
	_effective_difficulty = clampf(difficulty - _lockpick_attribute.value, 0.0, 100.0) / 100.0
	_set_attribute_dependencies()


func grab_new_lockpick() -> void:
	_is_changing_lockpicks = true

	if grab_new_lockpick_animation:
		animation_player.play(grab_new_lockpick_animation)
		await animation_player.animation_finished

	_lockpick_health = lockpick_health_max
	_is_changing_lockpicks = false


func exit_game() -> void:
	if start_animation:
		animation_player.play_backwards(start_animation)
		await animation_player.animation_finished

	cancelled.emit()


func _place_sweetspot() -> void:
	var rand_range: RandomNumberGenerator = RandomNumberGenerator.new()
	_sweet_spot = snappedf(rand_range.randf_range(MIN_PICK_PIVOT_ANGLE, MAX_PICK_PIVOT_ANGLE), 2)


func _set_attribute_dependencies() -> void:
	_sweet_spot_width = lerpf(max_sweet_spot_width, min_sweet_spot_width, _effective_difficulty)

	var normalized_lockpick_attribute := _lockpick_attribute.value / _lockpick_attribute.max_value

	if attribute_influences_lockpick_health:
		var adjusted_lockpick_health := lockpick_health_max * normalized_lockpick_attribute
		lockpick_health_max = adjusted_lockpick_health
		_lockpick_health = adjusted_lockpick_health


func _handle_keyhole(delta: float) -> void:
	if _is_jiggling or _is_changing_lockpicks:
		return

	if Input.is_action_pressed("move_right"):
		keyhole_pivot.rotate_z(-keyhole_rotation_speed * delta)
		_is_turning_keyhole = true
	else:
		keyhole_pivot.rotation.z = lerp_angle(keyhole_pivot.rotation.z, 0, 4 * delta)
		_is_turning_keyhole = false

	var distance := minf(absf(lockpick_pivot.rotation_degrees.z - _sweet_spot), _sweet_spot_width / 2)
	var grad_lock := snappedf(remap(distance, _sweet_spot_width / 2, 0, 0, MAX_KEYHOLE_PIVOT_ANGLE), 0.1)
	keyhole_pivot.rotation_degrees.z = clampf(keyhole_pivot.rotation_degrees.z, grad_lock, 0)

	if rad_to_deg(keyhole_pivot.rotation.z) <= success_angle:
		_unlock_lock()
	elif _is_turning_keyhole:
		if distance <= 1:
			if abs(grad_lock - rad_to_deg(keyhole_pivot.rotation.z)) <= 1:
				_jiggle_lock(delta, distance)
		else:
			_jiggle_lock(delta, distance)


func _jiggle_lock(delta: float, distance_to_unlock: float) -> void:
	if _is_changing_lockpicks:
		return

	_is_jiggling = true
	AudioManager.play_ui_sound(jiggle_sound)

	var lockpick_damage := remap(distance_to_unlock, 0, 10, lockpick_damage_per_second_min, lockpick_damage_per_second_max)
	_lockpick_health = _lockpick_health - (lockpick_damage * delta)

	if _lockpick_health == 0:
		_on_lockpick_break()
	else:
		animation_player.play(jiggle_animation)
		await animation_player.animation_finished

	_is_jiggling = false


func _unlock_lock() -> void:
	AudioManager.play_ui_sound(unlock_sound)

	_is_unlocked = true

	if unlock_animation:
		animation_player.play(unlock_animation)
		await animation_player.animation_finished

	unlocked.emit()


func _on_lockpick_break() -> void:
	_is_changing_lockpicks = true

	AudioManager.play_ui_sound(lockpick_break_sound)

	if lockpick_break_animation:
		animation_player.play(lockpick_break_animation)
		await animation_player.animation_finished

	lockpick_broke.emit()


func _on_in_game_screen_closed(_screen: Control) -> void:
	if not _is_unlocked:
		exit_game()
