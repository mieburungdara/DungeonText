extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_loading_screen.gd
# Menguji keberadaan dan komponen visual dari LoadingScreen.
# -----------------------------------------------------------------------------

var LoadingScreen = load("res://src/scenes/LoadingScreen.tscn")

func test_loading_screen_has_required_nodes():
	var screen = LoadingScreen.instantiate()
	add_child(screen)
	
	assert_not_null(screen.get_node_or_null("StatusLabel"), "LoadingScreen harus memiliki node StatusLabel.")
	
	screen.free()
