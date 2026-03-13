extends CanvasLayer

func set_screen(new_screen: String):	
	for screen in ["Play", "Menu", "GameOver"]:
		get_node(screen).visible = false
	get_node(new_screen).visible = true
