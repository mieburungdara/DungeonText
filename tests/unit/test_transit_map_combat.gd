extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_transit_map_combat.gd
# Menguji inisialisasi combat dari TransitMap.
# -----------------------------------------------------------------------------

var TransitMap = load("res://src/ui/TransitMap.gd")

func test_start_combat_sets_active_encounter_id():
	var map = TransitMap.new()
	add_child(map)
	
	map._start_combat("monster_test_id")
	
	assert_eq(WorldManager.active_encounter_id, "monster_test_id", "WorldManager.active_encounter_id harus diatur ke ID monster pemicu.")
	
	map.free()
