class_name PlayerState
extends Resource

@export var version: int
@export var current_scene_path : String
@export var savetime : int

@export var state: Dictionary

@export var quests: Dictionary[QuestData, Dictionary]

@export var world_properties: Dictionary
