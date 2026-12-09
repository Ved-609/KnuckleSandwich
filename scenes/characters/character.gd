class_name Character
extends CharacterBody2D

const GRAVITY := 600.0

@export var damage : int
@export var full_health : int
@export var jump_intensity : float
@export var knockback_intensity :float
@export var speed : float

@onready var animation_player := $AnimationPlayer
@onready var character_sprite := $"character sprite"
@onready var damage_emitter := $DamageEmitter
@onready var damage_receiver : DamageReceiver = $DamageReceiver
@onready var sprite_ground_position: Vector2 = character_sprite.position
@onready var sprite_facing_scale: float = character_sprite.scale.x

enum State {IDLE, WALK, ATTACK, TAKEOFF, JUMP, LAND, JUMPATTACK, DAMAGED, DEATH}

var anim_map := {
	State.IDLE: "idle",
	State.WALK: "walk",
	State.ATTACK: "punch",
	State.TAKEOFF: "takeoff",
	State.JUMP: "jump",
	State.LAND: "land",
	State.JUMPATTACK: "jumpattack",
	State.DAMAGED: "damaged",
	State.DEATH: "death",
	}
var current_health := 0
var height := 0.0
var height_speed := 0.0
var state = State.IDLE

func _ready() -> void:
	damage_emitter.area_entered.connect(on_emit_damage.bind())
	damage_receiver.damage_received.connect(on_receive_damage.bind())
	current_health = full_health

func _physics_process(delta: float) -> void:
	handle_input()
	handle_movement()
	handle_air_time(delta)
	handle_animations()
	character_sprite.position = sprite_ground_position + Vector2.UP * height
	move_and_slide()

func handle_movement():
	if can_move():
		if velocity.length() == 0:
			state = State.IDLE
		else:
			state = State.WALK


func handle_input() -> void:
	pass
	
func handle_animations() -> void:
	if animation_player.has_animation(anim_map[state]):
		animation_player.play(anim_map[state])

func handle_air_time(delta: float) -> void:
	if state == State.JUMP or state == State.JUMPATTACK:
		height += height_speed * delta
		if height < 0:
			height = 0
			state = State.LAND
		else:
			height_speed -= GRAVITY * delta

func update_facing(direction: float) -> void:
	if direction > 0:
		character_sprite.flip_h = false
		damage_emitter.scale.x = 1
	elif direction < 0:
		character_sprite.flip_h = true
		damage_emitter.scale.x = -1

func can_move() -> bool:
	return state == State.IDLE or state == State.WALK

func can_attack() -> bool:
	return state == State.IDLE or state == State.WALK

func can_jump() -> bool:
	return state == State.IDLE or state == State.WALK

func can_jumpattack() -> bool:
	return state == State.JUMP

func on_action_complete() -> void:
	state = State.IDLE

func on_takeoff_complete() -> void:
	state = State.JUMP
	height_speed = jump_intensity

func on_land_complete() -> void:
	state = State.IDLE

func on_receive_damage(damage: int, direction: Vector2) -> void:
	current_health = clamp(current_health - damage, 0, full_health)
	if current_health <= 0:
		queue_free()
	else :
			state = State.DAMAGED
			velocity = direction * knockback_intensity

func on_emit_damage(damage_receiver: DamageReceiver) -> void:
	var direction = (damage_receiver.global_position - global_position).normalized()
	damage_receiver.damage_received.emit(damage, direction)
	print(damage_receiver)
