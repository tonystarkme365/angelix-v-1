extends SceneTree

func _initialize() -> void:
	var separator = "============================================================"
	print(separator)
	print("ANGELIX AUTOMATED TEST SUITE")
	print(separator)

	# Test 1: Load main menu scene
	var menu_scene = ResourceLoader.load("res://scenes/ui_menu.tscn")
	if menu_scene == null:
		push_error("FAILED: Could not load ui_menu.tscn")
		quit(1)
		return
	print("  ✓ ui_menu.tscn loads successfully")

	# Test 2: Load lesson presentation scene
	var lesson_scene = ResourceLoader.load("res://scenes/lesson_presentation.tscn")
	if lesson_scene == null:
		push_error("FAILED: Could not load lesson_presentation.tscn")
		quit(1)
		return
	print("  ✓ lesson_presentation.tscn loads successfully")

	# Test 3: Load 3D lesson scene
	var rational_scene = ResourceLoader.load("res://scenes/lessons/rational_numbers_3d.tscn")
	if rational_scene == null:
		push_error("FAILED: Could not load rational_numbers_3d.tscn")
		quit(1)
		return
	print("  ✓ rational_numbers_3d.tscn loads successfully")

	print(separator)
	print("ALL TESTS PASSED!")
	print(separator)
	quit(0)