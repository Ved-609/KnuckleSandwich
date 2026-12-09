class_name Nomad
extends Character
 
@export var player : Player

func handle_input() -> void:
	if player != null and can_move() :
		var direction := (player.position - position).normalized()
		velocity = direction * speed
		update_facing(direction.x)
		character_sprite.flip_h = direction.x > 0
