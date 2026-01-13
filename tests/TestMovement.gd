extends Node

const CombatEntityScript = preload("res://src/entities/CombatEntity.gd")



var log_file


func _ready():
	log_file = FileAccess.open("res://test_movement_result.log", FileAccess.WRITE)
	print("=== STARTING MOVEMENT LOGIC TEST ===")

	# Inisialisasi Autoload Manual (karena headless -s)
	var data_loader = DataLoader.new()
	data_loader.name = "DataLoader"
	get_tree().root.add_child.call_deferred(data_loader)

	var combat_manager = CombatManager.new()
	add_child(combat_manager)

	# Setup mock party
	var char_data = {
		"id": "char_001",
		"name": "Kaelen Test",
		"allocated_stats": {"strength": 10, "agility": 10, "vitality": 10}
	}
	var class_data = {
		"name": "Swordman",
		"base_stats": {"strength": 10, "agility": 5, "vitality": 10},
		"innate_skills": []
	}

	var entity = Node2D.new()
	entity.set_script(CombatEntityScript)
	add_child(entity)
	entity.initialize(char_data, class_data)
	entity._combat_manager = combat_manager

	# Setup Enemy
	var enemy = Node2D.new()
	enemy.set_script(CombatEntityScript)
	add_child(enemy)
	enemy.entity_name = "Goblin"
	enemy.current_hp = 100

	# Tempatkan di grid
	combat_manager.place_entity_on_grid(entity, Vector2i(0, 0))
	combat_manager.place_entity_on_grid(enemy, Vector2i(5, 0))
	combat_manager.player_party.append(entity)
	combat_manager.enemy_force.append(enemy)

	log("Initial Pos: " + str(entity.grid_position))
	log("Target (Enemy) Pos: " + str(enemy.grid_position))

	# Eksekusi pergerakan
	log("Executing approach_nearest_enemy()...")
	entity.approach_nearest_enemy()

	log("New Pos: " + str(entity.grid_position))

	if entity.grid_position == Vector2i(1, 0):
		log("SUCCESS: Entity moved closer to enemy.")
	else:
		log("FAILURE: Entity did not move correctly.")

	log("=== MOVEMENT LOGIC TEST COMPLETED ===")
	log_file.close()
	get_tree().quit()


func log(message):
	print(message)
	if log_file:
		log_file.store_line(message)
