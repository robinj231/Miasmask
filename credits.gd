extends Control

func _process(delta):
	if Input.is_action_just_pressed("quit"):
		get_tree().quit();
	if Input.is_action_just_pressed("restartCredits"):
		get_tree().change_scene_to_file("res://main_scene.tscn")
	if Input.is_action_just_pressed("fullscreen"):
		var fs = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN;
		if fs:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED);
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN);
