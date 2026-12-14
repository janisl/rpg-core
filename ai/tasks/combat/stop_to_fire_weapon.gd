extends BTAction

@export var can_attack_while_moving := false
@export var attack_duration := 1.0
@export var timer_var: StringName
@export var target_var: StringName


func _enter() -> void:
	blackboard.set_var(timer_var, attack_duration)


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.stop_moving(delta)
	var target: Actor = blackboard.get_var(target_var)
	if target:
		npc.face_direction(target.global_position)

	if _can_attack_now():
		return SUCCESS

	var timer: float = blackboard.get_var(timer_var, 0.0)
	if timer <= 0:
		return FAILURE
	else:
		blackboard.set_var(timer_var, timer - delta)
		return RUNNING


func _can_attack_now() -> bool:
	var npc := agent as Npc
	if can_attack_while_moving:
		return true
	return npc.velocity.length_squared() == 0
