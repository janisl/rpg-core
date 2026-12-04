@tool
class_name DynamicObject
extends Node3D

@export var display_name: String

@export_group("Object Size and Shape")
@export var custom_aabb := AABB()

@export_group("Environment Interactions")
@export var noise_magnitude_when_impacting := 1.0
@export var minimum_velocity_to_inflict_damage := 2.0
@export var base_impact_damage := 1.0

var was_thrown := false
var throw_point: Vector3
var physics_frame_velocity_scalar := 0.0

var _rigid_body: RigidBody3D


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	add_to_group("persist")

	_rigid_body = self as Node3D as RigidBody3D
	if _rigid_body:
		_rigid_body.contact_monitor = true
		if _rigid_body.max_contacts_reported < 1:
			_rigid_body.max_contacts_reported = 1
		_rigid_body.body_entered.connect(_on_body_entered)


func _physics_process(_delta: float) -> void:
	if _rigid_body:
		physics_frame_velocity_scalar = _rigid_body.linear_velocity.length()


func save_state() -> Dictionary:
	var state := Dictionary()
	state[&"position"] = position
	state[&"rotation"] = rotation
	if _rigid_body:
		state[&"linear_velocity"] = _rigid_body.linear_velocity
		state[&"angular_velocity"] = _rigid_body.angular_velocity
	state[&"display_name"] = display_name
	state[&"was_thrown"] = was_thrown
	state[&"throw_point"] = throw_point
	return state


func load_state(state: Dictionary) -> void:
	position = state.get(&"position", position)
	rotation = state.get(&"rotation", rotation)
	if _rigid_body:
		_rigid_body.linear_velocity = state.get(&"linear_velocity", Vector3.ZERO)
		_rigid_body.angular_velocity = state.get(&"angular_velocity", Vector3.ZERO)
	display_name = state.get(&"display_name", "")
	was_thrown = state.get(&"was_thrown", false)
	throw_point = state.get(&"throw_point", Vector3.ZERO)


func get_aabb() -> AABB:
	if custom_aabb:
		return custom_aabb

	var aabb : AABB = AABB()
	for child in find_children("*", "MeshInstance3D", true, false):
		if child.visible:
			aabb = aabb.merge(child.transform * child.get_aabb())

	return aabb


func _on_body_entered(body: Node) -> void:
	if was_thrown and _rigid_body and noise_magnitude_when_impacting > 0:
		was_thrown = false
		var noise := ObjectNoise.new()
		noise.set_parameters(ObjectNoise.NoiseType.Impact, noise_magnitude_when_impacting * physics_frame_velocity_scalar, 0.5)
		get_tree().current_scene.add_child(noise)
		noise.global_position = global_position

	if physics_frame_velocity_scalar >= minimum_velocity_to_inflict_damage and base_impact_damage:
		var target_health: HealthAttribute = body.get_node_or_null("HealthAttribute")
		if target_health and _rigid_body:
			var hit_info := HitInfo.new(_calculate_damage())
			hit_info.impact_position = global_position
			hit_info.direction = global_position.direction_to(body.global_position)
			target_health.take_damage(hit_info)

		var own_health: HealthAttribute = get_node_or_null("HealthAttribute")
		if own_health:
			var hit_info := HitInfo.new(_calculate_damage())
			hit_info.impact_position = global_position
			hit_info.direction = body.global_position.direction_to(global_position)
			own_health.take_damage(hit_info)


func _calculate_damage() -> float:
	var damage := base_impact_damage
	damage *= physics_frame_velocity_scalar
	damage *= _rigid_body.mass
	return damage
