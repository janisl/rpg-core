extends BTAction

@export var wait_after_broken_los_time := 3.0


func _enter() -> void:
	var npc := agent as Npc
	if not npc.has_valid_chase_target():
		return

	npc.head_turner.target_node = npc.chase_target.get_path()


func _exit() -> void:
	var npc := agent as Npc
	npc.chase_los_broken_timer = 0.0


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if not npc.has_valid_chase_target():
		return FAILURE

	if npc.chase_los_broken_timer > 0:
		npc.chase_los_broken_timer -= delta
		if npc.chase_los_broken_timer <= 0.0:
			npc.chase_los_broken_timer = 0.0
			return FAILURE

	if npc.can_see_target:
		npc.head_turner.active = true
		npc.chase_los_broken_timer = 0.0
	else:
		npc.head_turner.active = false
		if npc.chase_los_broken_timer <= 0.0 and npc.chase_wait_timer <= 0.0:
			npc.broken_los_point = npc.chase_target.global_position
			npc.need_to_check_broken_los_point = true
			npc.chase_los_broken_timer = wait_after_broken_los_time

	return RUNNING
