extends CharacterBody2D

signal hit
signal game_over

const speed = 400
const jump_velocity = 600
const gravity = 1500
const terminal_gravity = 600
const bubble = preload("res://Bubble.tscn")

var run_dir: int
var dir: int = 1
var health: int = 3

enum states {STAND, RUN, JUMP, FIRE, HIT, DEATH}

var state: states = states.STAND if is_on_floor() else states.JUMP

func _ready():
	$CollisionShape2D.shape.extents = Vector2(31, 35)

func play_sound(sound_file: String):
	var loaded_file = load("res://sounds/" + sound_file + ".ogg")
	$AudioStreamPlayer.stream = loaded_file
	$AudioStreamPlayer.play()

func state_status():
	match state:
		states.STAND:
			$Sprites.play("default")
		states.RUN:
			if dir < 0 and $Sprites.animation != "run_left":
				$Sprites.play("run_left")
			elif dir > 0 and $Sprites.animation != "run_right":
				$Sprites.play("run_right")
		states.JUMP:
			if dir < 0:
				$Sprites.play("jump_left")
			else:
				$Sprites.play("jump_right")
		states.FIRE:
			velocity.x = 0
			if dir < 0:
				$Sprites.play("blow_left")
			else:
				$Sprites.play("blow_right")
			if Input.is_action_just_pressed("fire"):
				var new_bubble = bubble.instantiate()
				new_bubble.position = Vector2(position.x + 30*dir, position.y)
				new_bubble.dir = dir
				get_parent().add_child(new_bubble)
				new_bubble.add_to_group("bubbles")
				new_bubble.score.connect(get_parent().score_up)
		states.HIT:
			if dir < 0 and $Sprites.animation != "recoil_left":
				$Sprites.play("recoil_left")
			elif dir > 0 and $Sprites.animation != "recoil_right":
				$Sprites.play("recoil_right")
		states.DEATH:
			velocity.x = 0
			if $Sprites.animation != "fall":
				$Sprites.play("fall")

func _physics_process(delta:float) -> void:
	velocity.y += gravity*delta if velocity.y < terminal_gravity else 0.0
	if state not in [states.HIT, states.DEATH]:
		run_dir = int(Input.get_axis("move_left", "move_right"))
		dir = run_dir if run_dir != 0 else dir
		velocity.x = run_dir * speed
		if is_on_floor():
			if state == states.JUMP:
				play_sound("land0")
			velocity.y = 0
			if Input.is_action_just_pressed("jump"):
				velocity.y = -jump_velocity
				play_sound("jump0")
			if Input.is_action_pressed("fire"):
				state = states.FIRE
				play_sound("blow0")
			elif velocity == Vector2(0,0):
				state = states.STAND
			else:
				state = states.RUN
		elif velocity.y != 0:
			state = states.JUMP
	elif is_on_floor() and velocity.y > 0:
		dir *= -1
		state = states.STAND
	
	if position.y > get_viewport_rect().size.y + 50:
		if state != states.DEATH:
			position.y = -100
		else:
			game_over.emit()
			queue_free()
	
	state_status()
	move_and_slide()

func hurt(bolt_dir: int):
	state = states.HIT
	health -= 1
	if health <= 0:
		death()
	else:
		$HurtTimer.start()
	dir = bolt_dir
	velocity = Vector2(250*dir, -500)
	play_sound("ouch" + str(health))
	hit.emit(health)

func death():
	state = states.DEATH
	collision_mask = 0
	velocity = Vector2(0, -200)

func _on_hurt_timer_timeout() -> void:
	dir *= -1
	state = states.STAND if is_on_floor() else states.JUMP
