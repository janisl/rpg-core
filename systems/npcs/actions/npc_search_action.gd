class_name NpcSearchAction
extends Node

@export var sight_detection: SightDetection
@export var searching_look_ahead_pivot: Node3D
@export var searching_look_ahead: Node3D

@export var reacquire_time := 0.5
@export var head_target_rotation_angle := 60.0
@export var wait_at_first_point := 5.0
@export var end_search_after_second_point := 3.0
@export var end_search_if_stuck_for := 10.0

var target_reacquired: bool
var given_up: bool

var _started: bool

var _head: LookAtModifier3D

@onready var npc: Npc = $".."


func save_state() -> Dictionary:
	var state := Dictionary()
	state[&"started"] = _started
	state[&"target_reacquired"] = target_reacquired
	state[&"given_up"] = given_up
	return state


func load_state(state: Dictionary) -> void:
	_started = state.get(&"started", false)
	target_reacquired = state.get(&"target_reacquired", false)
	given_up = state.get(&"given_up", false)


func start() -> void:
	npc.nav_agent.target_reached.connect(_on_reached_target)
	_head = npc.head_turner

	if _started:
		return
	_started = true
	target_reacquired = false
	given_up = false

	npc.set_navigation_target(npc.broken_los_point, Npc.TargetType.SEARCH1)

	npc.play_sound(npc.sounds.searching_sound)
	npc.set_walking_speed()
	_head.active = true
	_head.target_node = searching_look_ahead.get_path()


func stop() -> void:
	npc.nav_agent.target_reached.disconnect(_on_reached_target)

	npc.search_first_wait_timer = 0.0
	npc.search_second_wait_timer = 0.0
	npc.search_reacquire_timer = 0.0
	npc.search_stuck_timer = 0.0

	searching_look_ahead_pivot.rotation_degrees.y = 0
	_head.target_node = NodePath("")
	_head.active = false

	_started = false


func physics_process(delta: float) -> void:
	if not npc.has_valid_chase_target():
		_end_search()
		return

	if npc.search_first_wait_timer > 0:
		npc.search_first_wait_timer -= delta
		if npc.search_first_wait_timer <= 0.0:
			npc.search_first_wait_timer = 0.0
			_search_next_point()
	if npc.search_second_wait_timer > 0:
		npc.search_second_wait_timer -= delta
		if npc.search_second_wait_timer <= 0.0:
			npc.search_second_wait_timer = 0.0
			_end_search()
	if npc.search_reacquire_timer > 0:
		npc.search_reacquire_timer -= delta
		if npc.search_reacquire_timer <= 0.0:
			npc.search_reacquire_timer = 0.0
			_start_chasing()
	if npc.search_stuck_timer > 0:
		npc.search_stuck_timer -= delta
		if npc.search_stuck_timer <= 0.0:
			npc.search_stuck_timer = 0.0
			_end_search()

	_sight_detection_check()
	if npc.nav_agent.is_target_reached():
		npc.stop_moving(delta)
	else:
		if npc.search_reacquire_timer <= 0.0:
			_turn_head(delta)
			npc.move_npc_to_next_position(delta)

		if not npc.nav_agent.is_target_reachable() and npc.search_stuck_timer <= 0.0:
			npc.search_stuck_timer = end_search_if_stuck_for


func _sight_detection_check() -> void:
	if sight_detection.check_los_to(npc.chase_target):
		npc.search_stuck_timer = 0.0
		if npc.search_reacquire_timer <= 0.0:
			_head.target_node = npc.chase_target.head.get_path()
			npc.play_sound(npc.sounds.i_see_you_sound)
			npc.search_reacquire_timer = reacquire_time
	else:
		_head.target_node = searching_look_ahead.get_path()
		npc.search_reacquire_timer = 0.0


func _on_reached_target() -> void:
	if npc.need_to_check_broken_los_point:
		npc.need_to_check_broken_los_point = false
		npc.search_first_wait_timer = wait_at_first_point
	elif npc.need_to_check_last_known_target_point:
		npc.need_to_check_last_known_target_point = false
		npc.search_second_wait_timer = end_search_after_second_point


func _search_next_point() -> void:
	npc.set_navigation_target(npc.last_known_target_point, Npc.TargetType.SEARCH2)


func _turn_head(delta: float) -> void:
	if head_target_rotation_angle > 0:
		searching_look_ahead_pivot.rotate_y(deg_to_rad(180) * delta)
		if searching_look_ahead_pivot.rotation_degrees.y >= head_target_rotation_angle:
			head_target_rotation_angle *= -1
	else:
		searching_look_ahead_pivot.rotate_y(deg_to_rad(-180) * delta)
		if searching_look_ahead_pivot.rotation_degrees.y <= head_target_rotation_angle:
			head_target_rotation_angle *= -1


func _start_chasing() -> void:
	target_reacquired = true


func _end_search() -> void:
	given_up = true
