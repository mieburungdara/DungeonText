extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_player_visuals.gd
# Menguji kehadiran dan inisialisasi visual karakter pemain di TransitMap.
# -----------------------------------------------------------------------------

var TransitMap = load("res://src/scenes/TransitMap.tscn")

func test_player_sprite_exists_in_transit_map():
	var map_instance = TransitMap.instantiate()
	add_child(map_instance)
	
	var player_sprite = map_instance.get_node_or_null("PlayerSprite")
	assert_not_null(player_sprite, "Node PlayerSprite harus ada di TransitMap.")
	
	map_instance.free()

func test_player_sprite_has_texture():
	var map_instance = TransitMap.instantiate()
	add_child(map_instance)
	
	var player_sprite = map_instance.get_node_or_null("PlayerSprite")
	if player_sprite:
		assert_not_null(player_sprite.texture, "PlayerSprite harus memiliki tekstur (atau placeholder).")
	
	map_instance.free()
