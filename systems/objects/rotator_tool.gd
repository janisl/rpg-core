class_name RotatorTool
extends Node3D

@export var rotation_axis: Vector3 = Vector3(1, 0, 0)
@export_range(-360, 360, 0.1, "radians_as_degrees") var rotation_speed: float = 1

@export var is_rotating: bool

@export var check_world_state: bool
@export var world_state_property: String


func _ready() -> void:
	if check_world_state:
		_set_from_world_property.call_deferred()


func _process(delta: float) -> void:
	if is_rotating:
		rotate(rotation_axis, rotation_speed * delta)


func _set_from_world_property() -> void:
	var property_value: Variant = LevelManager.world_properties.get(world_state_property)

	if property_value == true:
		is_rotating = true
	else:
		is_rotating = false
