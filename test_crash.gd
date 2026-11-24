extends SceneTree
func _init():
	print("=== TESTING SCENE CHANGE ===")
func _init_loop():
	var err = root.change_scene_to_file("res://scenes/lesson_presentation.tscn")
	if err != OK:
		print("ERROR changing scene: ", err)
	else:
		print("Scene changed successfully")
	quit()
