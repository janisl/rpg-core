class_name NpcAlertedAction
extends Node

@export var initial_shock_time := 1.5
@export var wait_time_once_reached := 5.0

var has_given_up: bool

var _started: bool

@onready var npc: Npc = $".."


func save_state() -> Dictionary:
	var state := Dictionary()
	state[&"started"] = _started
	state[&"has_given_up"] = has_given_up
	return state


func load_state(state: Dictionary) -> void:
	_started = state.get(&"started", false)
	has_given_up = state.get(&"has_given_up", false)


func start() -> void:
	if _started:
		return
	_started = true
	has_given_up = false
	npc.alerted_shock_timer = initial_shock_time


func stop() -> void:
	npc.alerted_shock_timer = 0.0
	npc.alerted_give_up_timer = 0.0
	_started = false


func physics_process(delta: float) -> void:
	if npc.alerted_shock_timer > 0:
		npc.alerted_shock_timer -= delta
		if npc.alerted_shock_timer <= 0.0:
			npc.alerted_shock_timer = 0.0
			_start_moving()
	if npc.alerted_give_up_timer > 0:
		npc.alerted_give_up_timer -= delta
		if npc.alerted_give_up_timer <= 0.0:
			npc.alerted_give_up_timer = 0.0
			_give_up()

	if npc.alerted_shock_timer > 0.0 or npc.alerted_give_up_timer > 0.0:
		npc.face_direction(npc.alert_target)

	if not npc.nav_agent.is_target_reached():
		npc.move_npc_to_next_position(delta)
	else:
		npc.stop_moving(delta)

	if npc.alerted_shock_timer <= 0.0 and (npc.nav_agent.is_target_reached() or not npc.nav_agent.is_target_reachable()) and npc.alerted_give_up_timer <= 0.0:
		npc.alerted_give_up_timer = wait_time_once_reached


func _start_moving() -> void:
	npc.set_navigation_target(npc.alert_target, Npc.TargetType.ALERT)


func _give_up() -> void:
	has_given_up = true
