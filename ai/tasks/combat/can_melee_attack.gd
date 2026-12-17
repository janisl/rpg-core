@tool
extends BTAction

@export var target_melee_distance := 1.5
@export var can_see_var: StringName
@export var target_var: StringName


func _generate_name() -> String:
	return "CanMeleeAttack %s (%s)" % [ LimboUtility.decorate_var(target_var), LimboUtility.decorate_var(can_see_var) ]


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	var target: Actor = blackboard.get_var(target_var)
	if blackboard.get_var(can_see_var, false) and target:
		var distance_to_target := npc.global_position.distance_to(target.global_position)
		if distance_to_target <= target_melee_distance:
			return SUCCESS
	return FAILURE
