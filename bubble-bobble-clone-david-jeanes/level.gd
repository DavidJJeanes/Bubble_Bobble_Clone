extends Node2D

@onready var health_label = $HUD.get_node("Play/HBoxContainer/HealthLabel")
@onready var score_label = $HUD.get_node("Play/HBoxContainer/ScoreLabel")

const player = preload("res://Player.tscn")
const enemy  = preload("res://Enemy.tscn")
enum states {PLAY, MENU, GAME_OVER}

var health: int
var score: int = 0
var state: states
var rand = RandomNumberGenerator.new()

func _ready():
	await get_tree().physics_frame
	set_state(states.MENU)

func start_game():
	var game_player = player.instantiate()
	game_player.position = Vector2(350, 200)
	game_player.hit.connect(update_health)
	game_player.game_over.connect(_game_over)
	score = 0
	health = game_player.health
	add_child(game_player)
	$EnemySpawnTimer.start(rand.randf_range(1.5, 3.5))
	hud_display()

func set_state(new_state: states):
	state = new_state
	match state:
		states.MENU:
			$HUD.set_screen("Menu")
		states.PLAY:
			$HUD.set_screen("Play")
			start_game()
		states.GAME_OVER:
			$HUD.set_screen("GameOver")

func hud_display():
	health_label.text = "Health: " + str(health)
	score_label.text = "Score: " + str(score)

func update_health(new_health: int):
	health = new_health
	hud_display()

func score_up():
	score += 1
	hud_display()

func _game_over():
	$EnemySpawnTimer.stop()
	set_state(states.GAME_OVER)
	for node in get_tree().get_nodes_in_group("bolts"):
		node.queue_free()
	for node in get_tree().get_nodes_in_group("bubbles"):
		node.queue_free()
	for node in get_tree().get_nodes_in_group("enemies"):
		node.queue_free()

func _physics_process(_delta: float) -> void:
	match state:
		states.MENU:
			if Input.is_action_just_pressed("start"):
				set_state(states.PLAY)
		states.GAME_OVER:
			if Input.is_action_just_pressed("start") or Input.is_action_just_pressed("restart"):
				set_state(states.MENU)


func _on_enemy_spawn_timer_timeout() -> void:
	var new_enemy = enemy.instantiate()
	new_enemy.state = new_enemy.states.FALL
	new_enemy.position.x = (
		rand.randf_range(300, 450) if rand.randf() > 0.5 
		else rand.randf_range(800, 950) 
		)
	new_enemy.position.y = -50
	new_enemy.dir = -1 if rand.randf() > 0.5 else 1
	add_child(new_enemy)
	new_enemy.add_to_group("enemies")
	$EnemySpawnTimer.start(rand.randf_range(1.5, 3.0))
