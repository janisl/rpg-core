extends BTAction


func _enter() -> void:
	var npc := agent as Npc
	npc.set_navigation_target(npc.investigate_target, Npc.TargetType.INVESTIGATE)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.move_npc_to_next_position(delta)
	return RUNNING
