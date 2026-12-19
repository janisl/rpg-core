extends BTAction

@export var head_target_rotation_angle := 60.0


func _enter() -> void:
	var npc := agent as Npc
	npc.rig.head_turn.active = true
	npc.rig.head_turn.target_node = npc.rig.look_target.get_path()


func _exit() -> void:
	var npc := agent as Npc
	npc.rig.look_pivot.rotation_degrees.y = 0
	npc.rig.head_turn.target_node = NodePath("")
	npc.rig.head_turn.active = false


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if not npc.nav_agent.is_target_reached():
		_turn_head(delta)
	return RUNNING


func _turn_head(delta: float) -> void:
	var npc := agent as Npc
	if head_target_rotation_angle > 0:
		npc.rig.look_pivot.rotate_y(deg_to_rad(180) * delta)
		if npc.rig.look_pivot.rotation_degrees.y >= head_target_rotation_angle:
			head_target_rotation_angle *= -1
	else:
		npc.rig.look_pivot.rotate_y(deg_to_rad(-180) * delta)
		if npc.rig.look_pivot.rotation_degrees.y <= head_target_rotation_angle:
			head_target_rotation_angle *= -1
