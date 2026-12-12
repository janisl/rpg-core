class_name DialogueInteraction
extends InteractionComponent

@export var dialogue: DialogueResource
@export var cue: String


func interact(_player: Player) -> void:
	UserInterface.show_dialogue(dialogue, cue, [ get_parent(), _player ])
