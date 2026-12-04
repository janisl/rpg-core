class_name ProjectileController
extends Node

signal fired

@export var stick_on_impact := false
@export var die_on_impact := true
@export var death_sound: AudioStream
@export var death_sound_volume := 0.0
@export var spawn_on_death: Array[PackedScene] = []

var _rigid_body: RigidBody3D
var _source: CharacterBody3D
var _damage: float
var _spawn_position: Vector3
var _lifespan: Timer


func _ready() -> void:
	add_to_group("persist_component")
	_lifespan = get_node_or_null("Lifespan")


func setup(src: CharacterBody3D, vel: Vector3, dmg: float) -> void:
	_source = src
	_damage = dmg

	_set_up_rigid_body()
	_rigid_body.linear_velocity = vel

	fired.emit()


func save_state() -> Dictionary:
	var state := Dictionary()
	SaveUtils.save_ref(state, &"source", _source)
	state[&"damage"] = _damage
	state[&"was_fired"] = _rigid_body != null
	SaveUtils.save_timer(state, &"lifespan", _lifespan)
	return state


func load_state(state: Dictionary) -> void:
	_source = SaveUtils.load_ref(state, &"source")
	_damage = state.get(&"damage", 0)
	if state.get(&"was_fired", false):
		_set_up_rigid_body()
	SaveUtils.load_timer(state, &"lifespan", _lifespan)


func _set_up_rigid_body() -> void:
	_rigid_body = get_parent() as RigidBody3D
	_rigid_body.continuous_cd = true
	_rigid_body.contact_monitor = true
	_rigid_body.max_contacts_reported = 10
	_spawn_position = _rigid_body.global_position

	_rigid_body.body_entered.connect(_on_body_entered)

	if _lifespan:
		_lifespan.timeout.connect(_on_lifespan_timeout)
		_lifespan.start()


func _on_body_entered(body: Node3D) -> void:
	if body == _source:
		return

	var parent_object := get_parent() as DynamicObject
	if parent_object and parent_object.noise_magnitude_when_impacting and _source is Player:
		var noise := ObjectNoise.new()
		noise.set_parameters(ObjectNoise.NoiseType.Impact, parent_object.noise_magnitude_when_impacting, 0.5)
		get_tree().current_scene.add_child(noise)
		noise.global_position = _rigid_body.global_position

	_deal_damage(body, _rigid_body.linear_velocity.normalized(), _rigid_body.global_position)

	if stick_on_impact:
		_stick_to_object(body)

	if die_on_impact:
		_die()


func _deal_damage(body: Node3D, hit_direction: Vector3, hit_position: Vector3) -> void:
	var health_attribute := body.get_node_or_null("HealthAttribute") as HealthAttribute
	if not health_attribute:
		return

	var hit_info := HitInfo.new(_damage)
	hit_info.source = _source
	hit_info.source_position = _spawn_position
	hit_info.direction = hit_direction
	hit_info.impact_position = hit_position
	health_attribute.take_damage(hit_info)


func _die() -> void:
	AudioManager.play_sound_3d(death_sound, _rigid_body.global_position, death_sound_volume)

	for scene in spawn_on_death:
		if scene:
			var spawned_object := scene.instantiate()
			spawned_object.global_position = _rigid_body.global_position
			get_tree().current_scene.add_child(spawned_object)

	_rigid_body.queue_free()


func _on_lifespan_timeout() -> void:
	_die()


func _stick_to_object(collider: Node) -> void:
	_rigid_body.linear_velocity = Vector3.ZERO
	_rigid_body.angular_velocity = Vector3.ZERO
	var joint := PinJoint3D.new()
	joint.node_a = _rigid_body.get_path()
	joint.node_b = collider.get_path()
	joint.position = _rigid_body.global_position
	get_tree().root.add_child(joint)
