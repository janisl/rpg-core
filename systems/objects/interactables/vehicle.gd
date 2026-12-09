class_name Vehicle
extends Seat

signal vehicle_moved()

@export var move_speed: float = 5
@export var rotation_speed: float = 0.5
@export var momentum_damping: float = 0.95
@export var vehicle_node: Node

var _player: Player = null
var _velocity: Vector3 = Vector3.ZERO
var _rotation_momentum: float = 0.0
var _acceleration: Vector3 = Vector3.ZERO


func save_state() -> Dictionary:
	var state := super()
	SaveUtils.save_ref(state, &"player", _player)
	state[&"velocity"] = _velocity
	state[&"rotation_momentum"] = _rotation_momentum
	return state


func load_state(state: Dictionary) -> void:
	super(state)
	_player = SaveUtils.load_ref(state, &"player")
	_velocity = state.get(&"velocity", Vector3.ZERO)
	_rotation_momentum = state.get(&"rotation_momentum", 0.0)


func interact(player: Player) -> void:
	_player = player
	super(player)


func _physics_process(delta: float) -> void:
	if not _is_occupied or not vehicle_node:
		return

	handle_input(delta)
	apply_momentum()

	vehicle_node.global_translate(_velocity * delta)
	vehicle_node.rotate_y(_rotation_momentum * delta)

	vehicle_moved.emit()


func handle_input(delta: float) -> void:
	var input_vector := Vector3.ZERO
	input_vector.z = -_player.input_controller.move_input.y
	var rotation_input := -_player.input_controller.move_input.x

	var local_direction: Vector3 = vehicle_node.global_transform.basis * input_vector
	_acceleration = local_direction * move_speed * delta
	_rotation_momentum += rotation_input * rotation_speed


func apply_momentum() -> void:
	if _rotation_momentum != 0:
		_rotation_momentum *= momentum_damping
	_velocity += _acceleration
	_velocity *= momentum_damping
	_acceleration = Vector3.ZERO
