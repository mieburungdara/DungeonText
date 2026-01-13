extends Node

# -----------------------------------------------------------------------------
# TestCombatSystem.gd - Versi Final dengan Autoload
# Skrip ini sekarang membutuhkan scene utama yang telah memuat Autoloads
# untuk berjalan dengan benar. Ini lebih baik dijalankan dari dalam editor.
# -----------------------------------------------------------------------------


func _ready():
	print("==========================================")
	print("  STARTING MODULAR ARCHITECTURE TEST      ")
	print("==========================================")

	# 1. Verifikasi Ketersediaan Autoloads
	print("\n--- Verifying Autoloads ---")
	assert(GlobalSignals != null, "GlobalSignals Autoload failed.")
	assert(SaveManager != null, "SaveManager Autoload failed.")
	assert(DataLoader != null, "DataLoader Autoload failed.")
	assert(AssetManager != null, "AssetManager Autoload failed.")
	assert(PlayerManager != null, "PlayerManager Autoload failed.")
	assert(PartyManager != null, "PartyManager Autoload failed.")
	assert(WorldManager != null, "WorldManager Autoload failed.")
	assert(CityManager != null, "CityManager Autoload failed.")
	print("SUCCESS: All manager Autoloads loaded correctly.")

	# 2. Inisialisasi CombatManager (bukan Autoload)
	var combat_manager = CombatManager.new()
	combat_manager.name = "CombatManager"
	add_child(combat_manager)

	var visual_container = Node2D.new()
	visual_container.name = "Battlefield"
	add_child(visual_container)
	combat_manager.entity_container = visual_container

	# 3. Muat Data Awal ke Manajer Global (Simulasi Load Game)
	print("\n--- Populating Global Managers with Test Data ---")
	PartyManager.character_ids = ["char_001", "char_003"]
	PlayerManager.gold = 1000
	WorldManager.current_map_id = "loc_forest_whispers"
	print("Party set with: " + str(PartyManager.character_ids))

	# 4. Inisialisasi Pertempuran
	var monster_id = "monster_goblin_warrior"
	print("\n--- Initializing Combat Simulation ---")
	combat_manager.initialize_combat(PartyManager.character_ids, monster_id)

	# 5. Verifikasi Hasil Spawn
	print("\n--- Verifying Spawn Results ---")
	assert(combat_manager.player_party.size() == 2, "Player party spawn count mismatch.")
	print("SUCCESS: Player party spawned correctly (Count: 2).")
	assert(combat_manager.enemy_force.size() > 0, "Enemy wave did not spawn.")
	print("SUCCESS: Enemy wave spawned (Count: " + str(combat_manager.enemy_force.size()) + ").")

	var kaelen = combat_manager.player_party[0]
	var barnaby = combat_manager.player_party[1]
	assert(kaelen.entity_name == "Kaelen the Bold", "Kaelen data mismatch.")
	assert(barnaby.entity_name == "Barnaby the Stout", "Barnaby data mismatch.")
	print("SUCCESS: Character data loaded correctly.")

	print("\n==========================================")
	print("  INTEGRATION TEST PASSED SUCCESSFULLY    ")
	print("==========================================")

	get_tree().quit()
