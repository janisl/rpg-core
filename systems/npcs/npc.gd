class_name Npc
extends Actor

enum Awareness {
	IDLE,
	ALERT,
	INVESTIGATING,
	IN_COMBAT,
}

enum TargetType {
	IDLE,
	ALERT,
	INVESTIGATE,
	SEARCH1,
	SEARCH2,
	CHASE,
}

const ATTENTION_MARKER = preload("uid://de4wqr4onwgie")

@export var display_name: String

@export var patrol_path: PatrolPath
@export var sounds: NpcSounds

@export_group("Movement")
@export var walk_speed := 2.0
@export var sprint_speed := 4.0
@export var acceleration := 15.0
@export var deceleration := 30.0
@export var rotation_speed := 0.2

@export_group("NPC Behaviour")
@export_enum("Friendly", "Neutral", "Hostile") var response_to_player := "Neutral"
@export var weapon_stack: ItemStack

@export_group("Head LookAt")
@export var head_turner: LookAtModifier3D

@export_group("Footstep Player")
@export var footsteps_enabled := true
@export var walk_volume_db := -38.0
@export var sprint_volume_db := -30.0
@export var wiggle_on_walking_speed := 8.0
@export var wiggle_on_sprinting_speed := 12.0

var need_to_check_alert_target: bool:
	get:
		return behavior.blackboard.get_var(&"need_to_check_alert_target", false)
	set(value):
		behavior.blackboard.set_var(&"need_to_check_alert_target", value)
var alert_target: Vector3:
	get:
		return behavior.blackboard.get_var(&"alert_target", Vector3.ZERO)
	set(value):
		behavior.blackboard.set_var(&"alert_target", value)
var investigate_target: Vector3:
	get:
		return behavior.blackboard.get_var(&"investigate_target", Vector3.ZERO)
	set(value):
		behavior.blackboard.set_var(&"investigate_target", value)
var chase_target: Actor:
	get:
		return behavior.blackboard.get_var(&"chase_target")
	set(value):
		behavior.blackboard.set_var(&"chase_target", value)

var move_speed := 2.0
var last_reachable_path: Vector3

var need_to_check_broken_los_point: bool:
	get:
		return behavior.blackboard.get_var(&"need_to_check_broken_los_point", false)
	set(value):
		behavior.blackboard.set_var(&"need_to_check_broken_los_point", value)
var broken_los_point: Vector3:
	get:
		return behavior.blackboard.get_var(&"broken_los_point", Vector3.ZERO)
	set(value):
		behavior.blackboard.set_var(&"broken_los_point", value)
var need_to_check_last_known_target_point: bool:
	get:
		return behavior.blackboard.get_var(&"need_to_check_last_known_target_point", false)
	set(value):
		behavior.blackboard.set_var(&"need_to_check_last_known_target_point", value)
var last_known_target_point: Vector3:
	get:
		return behavior.blackboard.get_var(&"last_known_target_point", Vector3.ZERO)
	set(value):
		behavior.blackboard.set_var(&"last_known_target_point", value)

var patrol_wait_timer: float:
	get:
		return behavior.blackboard.get_var(&"patrol_wait_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"patrol_wait_timer", value)
var alerted_shock_timer: float:
	get:
		return behavior.blackboard.get_var(&"alerted_shock_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"alerted_shock_timer", value)
var alerted_give_up_timer: float:
	get:
		return behavior.blackboard.get_var(&"alerted_give_up_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"alerted_give_up_timer", value)
var chase_wait_timer: float:
	get:
		return behavior.blackboard.get_var(&"chase_wait_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"chase_wait_timer", value)
var chase_los_broken_timer: float:
	get:
		return behavior.blackboard.get_var(&"chase_los_broken_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"chase_los_broken_timer", value)
var search_first_wait_timer: float:
	get:
		return behavior.blackboard.get_var(&"search_first_wait_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"search_first_wait_timer", value)
var search_second_wait_timer: float:
	get:
		return behavior.blackboard.get_var(&"search_second_wait_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"search_second_wait_timer", value)
var search_reacquire_timer: float:
	get:
		return behavior.blackboard.get_var(&"search_reacquire_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"search_reacquire_timer", value)
var search_stuck_timer: float:
	get:
		return behavior.blackboard.get_var(&"search_stuck_timer", 0.0)
	set(value):
		behavior.blackboard.set_var(&"search_stuck_timer", value)
var attack_count_down: float:
	get:
		return behavior.blackboard.get_var(&"attack_count_down", 0.0)
	set(value):
		behavior.blackboard.set_var(&"attack_count_down", value)

var patrol_started: bool:
	get:
		return behavior.blackboard.get_var(&"patrol_started", false)
	set(value):
		behavior.blackboard.set_var(&"patrol_started", value)
var chase_task_started: bool:
	get:
		return behavior.blackboard.get_var(&"chase_task_started", false)
	set(value):
		behavior.blackboard.set_var(&"chase_task_started", value)
var search_started: bool:
	get:
		return behavior.blackboard.get_var(&"search_started", false)
	set(value):
		behavior.blackboard.set_var(&"search_started", value)
var attack_did_attack: bool:
	get:
		return behavior.blackboard.get_var(&"attack_did_attack", false)
	set(value):
		behavior.blackboard.set_var(&"attack_did_attack", value)
var search_target_reacquired: bool:
	get:
		return behavior.blackboard.get_var(&"search_target_reacquired", false)
	set(value):
		behavior.blackboard.set_var(&"search_target_reacquired", value)
var search_given_up: bool:
	get:
		return behavior.blackboard.get_var(&"search_given_up", false)
	set(value):
		behavior.blackboard.set_var(&"search_given_up", value)

var patrol_current_travel_status: int:
	get:
		return behavior.blackboard.get_var(&"patrol_current_travel_status", 0)
	set(value):
		behavior.blackboard.set_var(&"patrol_current_travel_status", value)
var current_chase_status: int:
	get:
		return behavior.blackboard.get_var(&"current_chase_status", 0)
	set(value):
		behavior.blackboard.set_var(&"current_chase_status", value)

var _health: HealthAttribute

var _weapon_data: WeaponData
var _weapon: Weapon
var _weapon_third_person: ThirdPersonWieldable

var _can_play_footstep := true
var _wiggle_vector := Vector2.ZERO
var _wiggle_index := 0.0

var _attention_marker: AttentionMarker

@onready var velocity_debug_shape: MeshInstance3D = $VelocityDebugShape
@onready var sight_detection: SightDetection = $SightDetection
@onready var hearing_detection: HearingDetection = $HearingDetection
@onready var hand_slot: Node3D = %HandSlot
@onready var nav_agent: NavigationAgent3D = $NavAgent
@onready var state_chart: StateChart = $StateChart
@onready var footstep_player: FootstepPlayer = $FootstepPlayer
@onready var audio: AudioStreamPlayer3D = $Audio
@onready var behavior: BTPlayer = $Behavior
@onready var patrol_action: NpcPatrolAction = $PatrolAction
@onready var chase_action: NpcChaseAction = $ChaseAction
@onready var attack_action: NpcAttackAction = $AttackAction
@onready var search_action: NpcSearchAction = $SearchAction
@onready var alerted_action: NpcAlertedAction = $AlertedAction
@onready var collision_shape: CollisionShape3D = $CollisionShape
@onready var physical_bone_simulator: PhysicalBoneSimulator3D = $Rig/GeneralSkeleton/PhysicalBoneSimulator
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var physical_bone_chest: PhysicalBone3D = $"Rig/GeneralSkeleton/PhysicalBoneSimulator/Physical Bone Chest"
@onready var ragdoll_skeleton_modifier: RagdollSkeletonModifier = $Rig/GeneralSkeleton/RagdollSkeletonModifier
@onready var ragdoll_carry_interaction1: CarryInteraction = $"Rig/GeneralSkeleton/PhysicalBoneSimulator/Physical Bone LeftLowerArm/CarryInteraction"
@onready var ragdoll_carry_interaction2: CarryInteraction = $"Rig/GeneralSkeleton/PhysicalBoneSimulator/Physical Bone RightLowerLeg/CarryInteraction"
@onready var attack_impact_zone: ImpactZone = $Rig/GeneralSkeleton/HandAttachment/ImpactZone
@onready var searching_look_ahead_pivot: Node3D = $Rig/GeneralSkeleton/LookingPivot
@onready var searching_look_ahead: Node3D = %LookAtWhileSearching


func _ready() -> void:
	add_to_group("persist")
	_spawn_weapon()
	_find_health_attribute()
	_create_attention_marker.call_deferred()
	nav_agent.velocity_computed.connect(_on_velocity_computed)
	_enable_interactions(false)


func _physics_process(delta: float) -> void:
	if not _health.is_alive:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if footsteps_enabled:
		_npc_footsteps(delta)


func _exit_tree() -> void:
	if _attention_marker:
		_attention_marker.queue_free()


func face_direction(target_position: Vector3) -> void:
	var direction := global_position.direction_to(target_position)
	direction.y = 0.0
	if direction.is_zero_approx():
		return

	var target_basis := Basis.looking_at(direction, Vector3.UP, false)
	basis = basis.slerp(target_basis, rotation_speed)


func play_sound(sound: AudioStream) -> void:
	if audio and sound:
		audio.stream = sound
		audio.play()


func is_using_weapon() -> bool:
	return _weapon != null


func equip_weapon() -> void:
	if _weapon_third_person:
		_weapon_third_person.show()


func unequip_weapon() -> void:
	if _weapon_third_person:
		_weapon_third_person.hide()


func get_weapon_range() -> float:
	return _weapon_data.weapon_range


func get_weapon_attack_time() -> float:
	return _weapon.get_attack_time()


func do_weapon_attack() -> void:
	if not _can_attack_with_weapon():
		return

	var player_sight_collision_point := sight_detection.player_sight_collision_point
	if player_sight_collision_point != Vector3.ZERO:
		var from_position := head.global_position
		var forward_direction := from_position.direction_to(player_sight_collision_point)
		_weapon.update(from_position, forward_direction, false, false, false, false)
		_weapon.state_chart.send_event("onFiring")


func set_walking_speed() -> void:
	move_speed = walk_speed
	state_chart.send_event("body_walk")


func set_running_speed() -> void:
	move_speed = sprint_speed
	state_chart.send_event("body_run")


func set_navigation_target(pos: Vector3, target_type: TargetType) -> void:
	nav_agent.target_position = pos
	if not _attention_marker:
		return

	match target_type:
		TargetType.IDLE:
			_attention_marker.activate(pos, Color.GREEN)
		TargetType.ALERT:
			_attention_marker.activate(pos, Color.BLUE)
		TargetType.INVESTIGATE:
			_attention_marker.activate(pos, Color.YELLOW)
		TargetType.SEARCH1:
			_attention_marker.activate(pos, Color.ORANGE)
		TargetType.SEARCH2:
			_attention_marker.activate(pos, Color.ORANGE)
		TargetType.CHASE:
			_attention_marker.activate(pos, Color.RED)


func move_npc_to_next_position(_delta: float) -> void:
	var next_position := nav_agent.get_next_path_position()
	if nav_agent.is_target_reachable():
		last_reachable_path = next_position

	var direction := global_position.direction_to(next_position)
	if direction:
		var face_dir := global_position + velocity
		face_direction(face_dir)
		nav_agent.velocity = direction * move_speed
	else:
		nav_agent.velocity = Vector3.ZERO
	if not nav_agent.avoidance_enabled:
		_on_velocity_computed(nav_agent.velocity)

	move_and_slide()


func stop_moving(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, delta * deceleration)
	velocity.z = move_toward(velocity.z, 0, delta * deceleration)
	nav_agent.velocity = Vector3.ZERO
	if _attention_marker:
		_attention_marker.deactivate()
	move_and_slide()


func set_upper_body_neutral() -> void:
	state_chart.send_event("ubody_neutral")


func set_upper_body_raised_weapon() -> void:
	state_chart.send_event("ubody_raise_weapon")


func set_upper_body_attack() -> void:
	state_chart.send_event("ubody_attack")


func notify_alerted(pos: Vector3) -> void:
	alert_target = pos
	need_to_check_alert_target = true


func start_chasing(target: Actor) -> void:
	chase_target = target


func remember_lost_target() -> void:
	last_known_target_point = last_reachable_path
	need_to_check_last_known_target_point = true
	sight_detection.current_suspicion -= sight_detection.aggro_threshold / 4


func is_hostile_towards(node: Node3D) -> bool:
	if not node:
		return false

	var health: BaseAttribute = node.get_node_or_null("HealthAttribute")
	if health and not health.is_alive:
		return false

	if node is Player:
		return response_to_player == "Hostile"
	return false


func has_valid_chase_target() -> bool:
	if not chase_target:
		return false
	if not is_hostile_towards(chase_target):
		chase_target = null
		return false
	return true


func save_state() -> Dictionary:
	var state := super()
	SaveUtils.save_behavior_tree(state, &"behavior", behavior)
	SaveUtils.save_state_chart(state, &"state_chart", state_chart)

	state[&"move_speed"] = move_speed
	state[&"last_reachable_path"] = last_reachable_path

	state[&"weapon_equiped"] = _weapon_third_person && _weapon_third_person.visible
	state[&"nav_agent_target"] = nav_agent.target_position
	if head_turner:
		state[&"head_turner_active"] = head_turner.active
		state[&"head_turner_target"] = head_turner.target_node

	state[&"is_ragdoll"] = physical_bone_simulator.active
	if physical_bone_simulator.active:
		state[&"ragdoll"] = ragdoll_skeleton_modifier.save_state()
		state[&"ragdoll_carry_interaction1"] = ragdoll_carry_interaction1.save_state()
		state[&"ragdoll_carry_interaction2"] = ragdoll_carry_interaction2.save_state()
	return state


func load_state(state: Dictionary) -> void:
	super(state)
	SaveUtils.load_behavior_tree(state, &"behavior", behavior)
	SaveUtils.load_state_chart(state, &"state_chart", state_chart)

	move_speed = state.get(&"move_speed", move_speed)
	last_reachable_path = state.get(&"last_reachable_path", Vector3.ZERO)

	if _weapon_third_person:
		_weapon_third_person.visible = state.get(&"weapon_equiped", false)
	nav_agent.target_position = state.get(&"nav_agent_target", Vector3.ZERO)
	if head_turner:
		head_turner.active = state.get(&"head_turner_active", false)
		head_turner.target_node = state.get(&"head_turner_target", head_turner.target_node)

	var is_ragdoll: bool = state.get(&"is_ragdoll", false)
	if is_ragdoll:
		_set_ragdoll_state()
		ragdoll_skeleton_modifier.load_state(state.get(&"ragdoll", Dictionary()))
		ragdoll_carry_interaction1.load_state(state.get(&"ragdoll_carry_interaction1", Dictionary()))
		ragdoll_carry_interaction2.load_state(state.get(&"ragdoll_carry_interaction2", Dictionary()))


func _spawn_weapon() -> void:
	if not weapon_stack:
		return

	_weapon_data = weapon_stack.item
	_weapon = _weapon_data.controller_scene.instantiate()
	add_child(_weapon)
	_weapon.initialize(self, null, weapon_stack)

	_weapon_third_person = _weapon_data.third_person_scene.instantiate()
	hand_slot.add_child(_weapon_third_person)
	_weapon_third_person.initialize(_weapon, 1)
	_weapon_third_person.hide()


func _can_attack_with_weapon() -> bool:
	if _weapon_data.weapon_range <= 0.0:
		return true
	sight_detection.check_los_to(chase_target)
	var detected_target := sight_detection.detected_target
	if not detected_target:
		return false
	return not _weapon._fire_rate_timer > 0 and global_position.distance_to(detected_target.global_position) <= _weapon_data.weapon_range


func _find_health_attribute() -> void:
	_health = find_children("", "HealthAttribute", true).front()


func _on_health_attribute_damage_taken(hit_info: HitInfo) -> void:
	if sight_detection.check_los_to(hit_info.source):
		start_chasing(hit_info.source)
	elif not hit_info.direction.is_zero_approx():
		notify_alerted(hit_info.source_position)


func _npc_footsteps(delta: float) -> void:
	var volume: float
	var widdle_speed: float
	if round(velocity.length()) >= sprint_speed:
		widdle_speed = wiggle_on_sprinting_speed
		volume = sprint_volume_db
	elif velocity.length() >= 0.2:
		widdle_speed = wiggle_on_walking_speed
		volume = walk_volume_db

	_wiggle_vector.y = sin(_wiggle_index)
	_wiggle_index += widdle_speed * delta

	if _can_play_footstep and _wiggle_vector.y > 0.9:
		footstep_player.play_footstep(volume, 1)
		_can_play_footstep = false

	if !_can_play_footstep and _wiggle_vector.y < 0.9:
		_can_play_footstep = true


func _create_attention_marker() -> void:
	_attention_marker = ATTENTION_MARKER.instantiate()
	get_tree().current_scene.add_child(_attention_marker)


func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var target_velocity := Vector3(safe_velocity.x, velocity.y, safe_velocity.z)
	var accel := acceleration if not safe_velocity.is_zero_approx() else deceleration
	velocity.x = move_toward(velocity.x, target_velocity.x, accel * get_physics_process_delta_time())
	velocity.z = move_toward(velocity.z, target_velocity.z, accel * get_physics_process_delta_time())


func _on_health_attribute_died(hit_info: HitInfo) -> void:
	_set_ragdoll_state()
	if not hit_info.direction.is_zero_approx():
		physical_bone_chest.apply_central_impulse(hit_info.direction * 50)


func _set_ragdoll_state() -> void:
	behavior.active = false
	state_chart.freeze()
	collision_shape.disabled = true
	animation_tree.process_mode = Node.PROCESS_MODE_DISABLED
	animation_player.stop()
	animation_player.process_mode = Node.PROCESS_MODE_DISABLED
	physical_bone_simulator.active = true
	physical_bone_simulator.physical_bones_start_simulation()
	velocity = Vector3.ZERO
	_enable_interactions(true)
	if _attention_marker:
		_attention_marker.deactivate()


func _enable_interactions(is_dead: bool) -> void:
	var nodes := physical_bone_simulator.find_children("", "InteractionComponent", true)
	for n in nodes:
		n.is_disabled = not is_dead
	for n in get_children():
		if n is InteractionComponent:
			n.is_disabled = is_dead
