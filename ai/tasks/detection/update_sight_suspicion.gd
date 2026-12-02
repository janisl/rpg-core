extends BTAction

@export var awareness_var := &"awareness"


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.sight_detection.update_suspicion(delta, blackboard.get_var(awareness_var, 0) == Npc.Awareness.IDLE)
	return RUNNING
