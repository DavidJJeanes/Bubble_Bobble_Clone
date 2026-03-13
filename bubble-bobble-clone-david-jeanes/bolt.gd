extends Area2D

const speed = 350
var dir: int

func _physics_process(delta: float) -> void:
	if dir < 0 and $Sprites.animation != "left":
		$Sprites.play("left")
	elif dir > 0 and $Sprites.animation != "right":
		$Sprites.play("right")
	
	position.x += speed*dir*delta
	if abs(position.x) > 1500:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.hurt(dir)
		queue_free()
