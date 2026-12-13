extends BTAction

@export var reacquire_time := 0.5
@export var head_target_rotation_angle := 60.0
@export var wait_at_first_point := 5.0
@export var end_search_after_second_point := 3.0
@export var end_search_if_stuck_for := 10.0


func _enter() -> void:
	var npc := agent as Npc
	npc.nav_agent.target_reached.connect(_on_reached_target)

	if npc.search_started:
		return
	npc.search_started = true
	npc.search_target_reacquired = false
	npc.search_given_up = false

	npc.set_navigation_target(npc.broken_los_point, Npc.TargetType.SEARCH1)

	npc.play_sound(npc.sounds.searching_sound)
	npc.set_walking_speed()
	npc.head_turner.active = true
	npc.head_turner.target_node = npc.searching_look_ahead.get_path()


func _exit() -> void:
	var npc := agent as Npc
	npc.nav_agent.target_reached.disconnect(_on_reached_target)

	npc.search_first_wait_timer = 0.0
	npc.search_second_wait_timer = 0.0
	npc.search_reacquire_timer = 0.0
	npc.search_stuck_timer = 0.0

	npc.searching_look_ahead_pivot.rotation_degrees.y = 0
	npc.head_turner.target_node = NodePath("")
	npc.head_turner.active = false

	npc.search_started = false


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if not npc.has_valid_chase_target():
		_end_search()
		return FAILURE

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
	if agent.search_target_reacquired:
		return SUCCESS
	elif agent.search_given_up:
		return FAILURE
	return RUNNING


func _sight_detection_check() -> void:
	var npc := agent as Npc
	if npc.sight_detection.check_los_to(npc.chase_target):
		npc.search_stuck_timer = 0.0
		if npc.search_reacquire_timer <= 0.0:
			npc.head_turner.target_node = npc.chase_target.head.get_path()
			npc.play_sound(npc.sounds.i_see_you_sound)
			npc.search_reacquire_timer = reacquire_time
	else:
		npc.head_turner.target_node = npc.searching_look_ahead.get_path()
		npc.search_reacquire_timer = 0.0


func _on_reached_target() -> void:
	var npc := agent as Npc
	if npc.need_to_check_broken_los_point:
		npc.need_to_check_broken_los_point = false
		npc.search_first_wait_timer = wait_at_first_point
	elif npc.need_to_check_last_known_target_point:
		npc.need_to_check_last_known_target_point = false
		npc.search_second_wait_timer = end_search_after_second_point


func _search_next_point() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.last_known_target_point, Npc.TargetType.SEARCH2)


func _turn_head(delta: float) -> void:
	var npc := agent as Npc
	if head_target_rotation_angle > 0:
		npc.searching_look_ahead_pivot.rotate_y(deg_to_rad(180) * delta)
		if npc.searching_look_ahead_pivot.rotation_degrees.y >= head_target_rotation_angle:
			head_target_rotation_angle *= -1
	else:
		npc.searching_look_ahead_pivot.rotate_y(deg_to_rad(-180) * delta)
		if npc.searching_look_ahead_pivot.rotation_degrees.y <= head_target_rotation_angle:
			head_target_rotation_angle *= -1


func _start_chasing() -> void:
	var npc := agent as Npc
	npc.search_target_reacquired = true


func _end_search() -> void:
	var npc := agent as Npc
	npc.search_given_up = true
