class_name WorldPropertySetter
extends Node

@export var properties_to_set_on: Dictionary
@export var properties_to_set_off: Dictionary


func on_bool_signal(is_on: bool):
	if is_on:
		_set_properties(properties_to_set_on)
	else:
		_set_properties(properties_to_set_off)


func on_void_signal():
	_set_properties(properties_to_set_on)


func _set_properties(properties_to_set: Dictionary) -> void:
	for property in properties_to_set:
		LevelManager.world_properties[property] = properties_to_set[property]
