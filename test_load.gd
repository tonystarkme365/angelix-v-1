extends Node
func _init():
    var res = ResourceLoader.Load("res://scripts/core/game_session.gd")
    print("Load result: ", res)
    quit()
