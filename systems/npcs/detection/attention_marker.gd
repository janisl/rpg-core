class_name AttentionMarker
extends Node3D

@onready var sprite: Sprite3D = $Sprite

var is_active: bool:
	set(value):
		is_active = value
		visible = is_active and DevTools.show_attention_markers


func _init() -> void:
	visible = false


func activate(pos: Vector3, color: Color) -> void:
	global_position = pos
	sprite.modulate = color
	is_active = true


func deactivate() -> void:
	is_active = false
