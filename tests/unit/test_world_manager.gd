extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_world_manager.gd
# Menguji fungsionalitas WorldManager, termasuk manajemen encounter.
# -----------------------------------------------------------------------------

func test_active_encounter_id_exists():
	assert_property(WorldManager, "active_encounter_id", "", "WorldManager harus memiliki properti active_encounter_id yang diinisialisasi sebagai string kosong.")
