class_name SightDetection
extends Node3D

@export_group("References")
@export var npc: Npc

@export_group("Suspicion Build-Up")
@export var investigation_threshold := 3.0
@export var aggro_threshold := 5.0
@export var buildup_to_investigation_rate := 2.0
@export var buildup_to_aggro_rate := 3.0
@export var sight_range := 15.0
@export var max_distance_multiplier := 0.1
@export_range(0, 100) var minimum_visibility := 30
@export var visibility_modifier_curve := _linear_curve()
@export var delay_before_suspicion_decays := 2.0
@export var suspicion_decay_rate := 0.3

@export_flags_3d_physics var collision_mask := (
	PhysicsLayers.WORLD_MASK |
	PhysicsLayers.PLAYER_MASK |
	PhysicsLayers.NPCS_MASK |
	PhysicsLayers.DYNAMIC_OBJECTS_MASK
)

@export_group("Debug")
@export var show_detection_line := false

var detected_target: Actor
var player_sight_collision_point := Vector3.ZERO
var current_suspicion := 0.0

var _detection_area: Area3D
var _nodes_inside_detection_area: Array[Node3D] = []

var _suspicion_indicator: DetectionIndicator
var _decay_timer: Timer
var _is_decaying: bool = false


func _ready() -> void:
	_create_decay_timer()
	add_to_group("persist_component")


func initialize(rig: ActorRig) -> void:
	_connect_to_rig(rig)


func save_state() -> Dictionary:
	var state := Dictionary()
	SaveUtils.save_ref(state, &"detected_target", detected_target)
	state[&"player_sight_collision_point"] = player_sight_collision_point
	state[&"current_suspicion"] = current_suspicion
	SaveUtils.save_timer(state, &"decay_timer", _decay_timer)
	state[&"is_decaying"] = _is_decaying
	return state


func load_state(state: Dictionary) -> void:
	detected_target = SaveUtils.load_ref(state, &"detected_target")
	player_sight_collision_point = state.get(&"player_sight_collision_point", Vector3.ZERO)
	current_suspicion = state.get(&"current_suspicion", 0)
	SaveUtils.load_timer(state, &"decay_timer", _decay_timer)
	_is_decaying = state.get(&"is_decaying", false)


func update_suspicion(delta: float, is_idle: bool) -> void:
	_update_suspicion_indicator()

	for node:Node in _nodes_inside_detection_area:
		if _fire_raycast_at(node):
			_decay_timer.stop()
			_is_decaying = false
			var initial_amount := buildup_to_investigation_rate if is_idle else buildup_to_aggro_rate
			var amount := initial_amount * _get_distance_modifier_to(node) * _get_visibility_modifier(node) * delta
			current_suspicion = clamp(current_suspicion + amount, 0, aggro_threshold + 0.5)

	_decay_suspicion(delta)


func check_los_to(actor: Actor) -> bool:
	if not actor:
		return false
	if not _nodes_inside_detection_area.has(actor):
		return false
	return _fire_raycast_at(actor)


func is_aggro_to_target() -> bool:
	return current_suspicion >= aggro_threshold and detected_target


func is_suspicious_of_target() -> bool:
	return current_suspicion >= investigation_threshold and detected_target


func reset() -> void:
	current_suspicion = 0
	_suspicion_indicator.visible = false


static func _linear_curve() -> Curve:
	var curve := Curve.new()
	curve.max_domain = 100
	curve.min_domain = 0
	curve.max_value = 1
	curve.min_value = 0
	curve.add_point(Vector2(0, 0), 0, 1, Curve.TANGENT_FREE, Curve.TANGENT_LINEAR)
	curve.add_point(Vector2(100, 1), 1, 0, Curve.TANGENT_LINEAR, Curve.TANGENT_LINEAR)
	return curve


func _connect_to_rig(rig: ActorRig) -> void:
	_detection_area = rig.sight_detection_area
	_suspicion_indicator = rig.sight_indicator

	_detection_area.body_entered.connect(_on_body_entered)
	_detection_area.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_nodes_inside_detection_area.append(body)


func _on_body_exited(body: Node3D) -> void:
	_nodes_inside_detection_area.erase(body)


func _fire_raycast_at(node: Node3D) -> bool:
	if not npc.is_hostile_towards(node):
		return false

	var space_state := get_world_3d().direct_space_state
	var end: Vector3 = node.head.global_position if node is Actor else node.global_position
	var query := PhysicsRayQueryParameters3D.create(npc.head.global_position, end)
	query.collision_mask = collision_mask
	query.exclude = [npc.get_rid(), _detection_area.get_rid()]
	var result := space_state.intersect_ray(query)
	var last_raycasted_target: Node3D = result.collider if result else null
	if not last_raycasted_target:
		player_sight_collision_point = Vector3.ZERO
		return false
	if last_raycasted_target is not Player:
		var carry_interaction: CarryInteraction = last_raycasted_target.get_node_or_null("CarryInteraction")
		if carry_interaction and carry_interaction.carried_by:
			var player: Player = carry_interaction.carried_by
			return _fire_raycast_at_player_result(player.global_position, player)
		player_sight_collision_point = Vector3.ZERO
		return false
	else:
		var player := last_raycasted_target as Player
		return _fire_raycast_at_player_result(result.position, player)


func _fire_raycast_at_player_result(pos: Vector3, player: Player) -> bool:
	player_sight_collision_point = pos
	detected_target = player
	if show_detection_line:
		DevTools.debug_line.draw_3d_line(npc.head.global_position, player.global_position, Color(1,0,0), 0.1)
	if player.visibility_attribute:
		return player.visibility_attribute.value >= minimum_visibility
	else:
		return true


func _create_decay_timer() -> void:
	_decay_timer = Timer.new()
	_decay_timer.wait_time = delay_before_suspicion_decays
	_decay_timer.timeout.connect(func() -> void: _is_decaying = true)
	_decay_timer.one_shot = true
	add_child(_decay_timer)


func _update_suspicion_indicator() -> void:
	if _suspicion_indicator and current_suspicion > 0:
		if current_suspicion < investigation_threshold:
			_suspicion_indicator.is_investigating = false
			_suspicion_indicator.update(current_suspicion, investigation_threshold)
		else:
			_suspicion_indicator.is_investigating = true
			_suspicion_indicator.update(current_suspicion, aggro_threshold)


func _get_distance_modifier_to(node: Node3D) -> float:
	var cone_magnitude := sight_range * sight_range
	var distance_to := npc.global_position.distance_squared_to(node.global_position)
	return lerp(1.0, max_distance_multiplier, distance_to / cone_magnitude)


func _get_visibility_modifier(node: Node3D) -> float:
	if node is not Player:
		return 1.0
	elif node.visibility_attribute:
		return visibility_modifier_curve.sample(node.visibility_attribute.value)
	return 1.0


func _decay_suspicion(delta: float) -> void:
	if _decay_timer.is_stopped() and not _is_decaying:
		_decay_timer.start()
	elif _is_decaying and current_suspicion > 0:
		current_suspicion = maxf(current_suspicion - suspicion_decay_rate * delta, 0.0)
