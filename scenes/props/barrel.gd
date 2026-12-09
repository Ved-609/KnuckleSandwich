extends StaticBody2D

@onready var damage_receiver := $DamageReceiver

func _ready() -> void:
	damage_receiver.damage_received.connect(on_receive_damage.bind())
	
func on_receive_damage(damage: int, direction: Vector2) -> void:
	print (damage)
	$CollisionShape2D.set_deferred("disabled", true)
	$DamageReceiver/CollisionShape2D.set_deferred("disabled", true)
	$AnimationPlayer.play("destroy")
	await $AnimationPlayer.animation_finished
	queue_free()
