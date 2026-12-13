extends BTAction

@export var initial_shock_time := 1.5


func _enter() -> void:
	var npc := agent as Npc
	npc.alerted_shock_timer = initial_shock_time


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	if npc.alerted_shock_timer > 0:
		npc.alerted_shock_timer -= delta
		if npc.alerted_shock_timer <= 0.0:
			npc.alerted_shock_timer = 0.0
			return SUCCESS

	npc.face_direction(npc.alert_target)
	npc.stop_moving(delta)
	return RUNNING
