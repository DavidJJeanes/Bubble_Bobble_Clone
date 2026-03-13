extends CharacterBody2D

var speed = 200
const gravity = 1200
const terminal_gravity = 600
const bolt = preload("res://Bolt.tscn")

var  dir: int = 1

enum states {MOVE, FALL, SHOOT, TRAPPED}

var state: states = states.FALL

func _ready():
	$ShootTimer.start()
	$Sprites.play("move_right")

func play_sound(sound_file: String):
	var loaded_file = load("res://sounds/" + sound_file + ".ogg")
	$AudioStreamPlayer.stream = loaded_file
	$AudioStreamPlayer.play()

func state_status():
	match state:
		states.MOVE, states.FALL:
			if dir == -1 and $Sprites.animation != "move_left":
				$Sprites.play("move_left")
			elif dir == 1 and $Sprites.animation != "move_right":
				$Sprites.play("move_right")
		states.SHOOT:
			if dir == -1 and $Sprites.animation != "shoot_left":
				$Sprites.play("shoot_left")
			elif dir == 1 and $Sprites.animation != "shoot_right":
				$Sprites.play("shoot_right")
		states.TRAPPED:
			$Sprites.hide()

func _physics_process(delta: float) -> void:
	if state != states.TRAPPED:
		if state != states.FALL:
			velocity.x = speed * dir
		velocity.y = 0 if is_on_floor() else min(velocity.y + (gravity*delta), terminal_gravity)
		
		if state != states.SHOOT:
			if is_on_floor() and state == states.FALL:
				state = states.MOVE
				play_sound("land1")
			elif !is_on_floor():
				state = states.FALL
	
		if move_and_slide() and is_on_wall():
			dir *= -1
	
	# Delete enemy when they fall below stage
	if position.y > get_viewport_rect().size.y + 50:
		queue_free()
	
	state_status()	

func trapped(bubble: Node):
	state = states.TRAPPED
	$Sprites.visible = false

func freed():
	state = states.MOVE
	$Sprites.visible = true
	speed *= 1.5

func _on_sprites_animation_looped() -> void:
	if $Sprites.animation in ["shoot_left", "shoot_right"]:
		state = states.MOVE if is_on_floor() else states.FALL
		$ShootTimer.start()

func _on_shoot_timer_timeout() -> void:
	if state != states.TRAPPED:
		state = states.SHOOT
		var new_bolt = bolt.instantiate()
		new_bolt.dir = dir
		new_bolt.position = Vector2(position.x + 30*dir, position.y)
		get_parent().add_child(new_bolt)
		new_bolt.add_to_group("bolts")
		play_sound("laser0")
