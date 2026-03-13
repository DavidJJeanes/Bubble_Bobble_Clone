extends Area2D

signal score
const speed: int = 150
var dir: int
var float_up: bool
var trapped_enemy: Node = null

func _ready() -> void:
	float_up = false
	$Sprites.play("blow")
	$PopTimer.start(2.5)
	$FloatTimer.start(1.5)

func _physics_process(delta: float) -> void:
	if float_up:
		position = Vector2(position.x, position.y - speed*delta)
	else:
		position = Vector2(position.x + speed*dir*delta, position.y)
		
	if trapped_enemy:
		trapped_enemy.position = position

func _on_pop_timer_timeout() -> void:
	if trapped_enemy:
		trapped_enemy.freed()
		trapped_enemy = null
	$Sprites.play("pop")
	$AudioStreamPlayer.play()

func _on_float_timer_timeout() -> void:
	float_up = true

func _on_sprites_animation_looped() -> void:
	if $Sprites.animation == "blow":
		# Will not collide with enemy until after blow animation completes
		set_collision_mask_value(2, true)
		$Sprites.play("default")
	elif $Sprites.animation == "pop":
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and !trapped_enemy:
		$Sprites.play("trap")
		trapped_enemy = body
		body.trapped(self)
	elif body.name == "Player" and trapped_enemy:
		trapped_enemy.queue_free()
		score.emit()
		$Sprites.play("pop")
		$AudioStreamPlayer.play()
