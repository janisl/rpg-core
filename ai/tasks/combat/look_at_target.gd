@tool
extends BTAction

@export var wait_after_broken_los_time := 3.0
@export var target_var: StringName
@export var timer_var: StringName
@export var can_see_var: StringName
@export var save_target_var: StringName
@export var need_to_check_var: StringName


func _generate_name() -> String:
	return "LookAtTarget %s %s" % [ LimboUtility.decorate_var(target_var), LimboUtility.decorate_output_var(save_target_var) ]


func _enter() -> void:
	var npc := agent as Npc
	var target: Actor = blackboard.get_var(target_var)
	if target:
		npc.rig.head_turn.target_node = target.get_path()
	blackboard.set_var(timer_var, 0.0)


func _exit() -> void:
	var npc := agent as Npc
	npc.rig.head_turn.active = false
	npc.rig.head_turn.target_node = NodePath("")


func _tick(delta: float) -> Status:
	var npc := agent as Npc
	var timer: float = blackboard.get_var(timer_var, 0.0)
	if timer > 0:
		timer -= delta
		if timer <= 0.0:
			blackboard.set_var(timer_var, 0.0)
			return FAILURE

	if blackboard.get_var(can_see_var, false):
		npc.rig.head_turn.active = true
		timer = 0.0
	else:
		npc.rig.head_turn.active = false
		if timer <= 0.0:
			var target: Actor = blackboard.get_var(target_var)
			if target:
				blackboard.set_var(save_target_var, target.global_position)
				blackboard.set_var(need_to_check_var, true)
			timer = wait_after_broken_los_time

	blackboard.set_var(timer_var, timer)
	return RUNNING
