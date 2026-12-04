class_name NpcIdleAction
extends Node

@onready var npc: Npc = $".."


func start() -> void:
	npc.set_upper_body_neutral()


func physics_process(delta: float) -> void:
	npc.stop_moving(delta)
