extends BTAction

@export var head_target_rotation_angle := 60.0


func _enter() -> void:
	var npc := agent as Npc
	npc.head_turner.active = true
	npc.head_turner.target_node = npc.searching_look_ahead.get_path()


func _exit() -> void:
	var npc := agent as Npc
	npc.searching_look_ahead_pivot.rotation_degrees.y = 0
	npc.head_turner.target_node = NodePath("")
	npc.head_turner.active = false


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if not npc.nav_agent.is_target_reached():
		_turn_head(delta)
	return RUNNING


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
