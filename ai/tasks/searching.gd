extends BTAction

@export var reacquire_time := 0.5
@export var head_target_rotation_angle := 60.0


func _enter() -> void:
	var npc := agent as Npc
	if npc.search_started:
		return
	npc.search_started = true

	npc.play_sound(npc.sounds.searching_sound)
	npc.set_walking_speed()
	npc.head_turner.active = true
	npc.head_turner.target_node = npc.searching_look_ahead.get_path()


func _exit() -> void:
	var npc := agent as Npc

	npc.search_reacquire_timer = 0.0

	npc.searching_look_ahead_pivot.rotation_degrees.y = 0
	npc.head_turner.target_node = NodePath("")
	npc.head_turner.active = false

	npc.search_started = false


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if not npc.has_valid_chase_target():
		return FAILURE

	if npc.search_reacquire_timer > 0:
		npc.search_reacquire_timer -= delta
		if npc.search_reacquire_timer <= 0.0:
			npc.search_reacquire_timer = 0.0
			return SUCCESS

	_sight_detection_check()
	if not npc.nav_agent.is_target_reached():
		if npc.search_reacquire_timer <= 0.0:
			_turn_head(delta)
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
