extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_enemy_scaling.gd
# Menguji logika scaling jumlah musuh berdasarkan level atau data encounter.
# -----------------------------------------------------------------------------

var CombatManager = load("res://src/core/CombatManager.gd")

func test_generate_enemy_wave_returns_valid_count():
	var manager = CombatManager.new()
	add_child(manager)
	
	# Kita beri data monster yang valid via DataLoader
	var monster_id = "monster_goblin_warrior"
	manager.generate_enemy_wave(monster_id)
	
	assert_gt(manager.enemy_force.size(), 0, "Harus memunculkan minimal 1 monster.")
	assert_le(manager.enemy_force.size(), 20, "Tidak boleh melebihi kapasitas maksimal 20 monster.")
	
	manager.free()
