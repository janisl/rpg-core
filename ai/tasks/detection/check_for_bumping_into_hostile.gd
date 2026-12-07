extends BTAction

@export var target_var: StringName


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	for i in npc.get_slide_collision_count():
		var collider := npc.get_slide_collision(i).get_collider()
		if npc.is_hostile_towards(collider):
			blackboard.set_var(target_var, collider)
			return SUCCESS
	return FAILURE
