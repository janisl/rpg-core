@tool
extends BTAction

@export var target_ranged_distance_offset := 1.0
@export var can_see_var: StringName
@export var target_var: StringName


func _generate_name() -> String:
	return "CanFireWeapon %s (%s)" % [ LimboUtility.decorate_var(target_var), LimboUtility.decorate_var(can_see_var) ]


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	if blackboard.get_var(can_see_var, false):
		var distance_to_target := npc.global_position.distance_to(blackboard.get_var(target_var).global_position)
		var ranged_distance := _get_wieldable_range()
		if ranged_distance > 0 and distance_to_target <= ranged_distance - target_ranged_distance_offset:
			return SUCCESS
	return FAILURE


func _get_wieldable_range() -> float:
	var npc := agent as Npc
	if npc.wield_controller.is_using_weapon():
		return npc.wield_controller.get_weapon_range()
	return 0
