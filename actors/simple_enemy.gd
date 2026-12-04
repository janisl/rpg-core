class_name SimpleEnemy
extends Enemy


func on_trigger(player: Player) -> void:
	notify_alerted(player.global_position)
