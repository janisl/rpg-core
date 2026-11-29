class_name DialogueInteraction
extends InteractionComponent

@export var dialogue: DialogueResource


func interact(_player: Player) -> void:
	UserInterface.show_dialogue(dialogue)
