@tool
extends BTAction

enum PointType {
	STARTING,
	NEXT,
}

@export var patrol_point_var: StringName
@export var point_type: PointType


func _generate_name() -> String:
	return "GetPatrolPoint %s %s" % [ PointType.find_key(point_type), LimboUtility.decorate_output_var(patrol_point_var) ]


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	assert(npc.patrol_path, "Entered patrol state without patrol path")
	match point_type:
		PointType.STARTING:
			blackboard.set_var(patrol_point_var, npc.patrol_path.starting_patrol_point.global_position)

		PointType.NEXT:
			blackboard.set_var(patrol_point_var, npc.patrol_path.target_next_patrol_point().global_position)
	return SUCCESS
