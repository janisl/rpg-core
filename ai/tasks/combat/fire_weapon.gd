extends BTAction

@export var can_attack_while_moving := false

@export var attack_duration := 1.0
@export var timer_var: StringName
@export var target_var: StringName


func _enter() -> void:
	var npc := agent as Npc
	blackboard.set_var(timer_var, npc.wield_controller.get_weapon_attack_time())
	npc.wield_controller.do_weapon_attack()


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	npc.stop_moving()
	var target: Actor = blackboard.get_var(target_var)
	if target:
		npc.face_direction(target.global_position)

	var timer: float = blackboard.get_var(timer_var, 0.0)
	if timer <= 0:
		return SUCCESS
	else:
		blackboard.set_var(timer_var, timer - delta)
		return RUNNING
