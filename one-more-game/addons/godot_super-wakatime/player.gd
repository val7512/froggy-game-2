extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -500.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var spawn_position: Vector2
var is_dead: bool = false

func _ready() -> void:
	spawn_position = global_position

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("left", "right")
	velocity.x = direction * SPEED

	if direction != 0:
		animated_sprite.flip_h = direction < 0

	if not is_on_floor():
		animated_sprite.play("jump")
	elif direction != 0:
		animated_sprite.play("run")
	else:
		animated_sprite.play("idle")

	move_and_slide()

func respawn() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	animated_sprite.play("hit")

	await get_tree().create_timer(1.0).timeout

	global_position = spawn_position
	is_dead = false
