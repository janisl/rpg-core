extends BTAction

@export var target_var: StringName
@export var can_see_var: StringName


func _enter() -> void:
	var npc := agent as Npc
	npc.wield_controller.start_fire()


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	npc.stop_moving()
	var target: Actor = blackboard.get_var(target_var)
	if target:
		npc.face_direction(target.global_position)

	if not blackboard.get_var(can_see_var, false):
		npc.wield_controller.stop_fire()

	if npc.wield_controller.state == NpcWieldController.State.PRE_FIRE or npc.wield_controller.state == NpcWieldController.State.FIRE:
		return RUNNING
	return SUCCESS
