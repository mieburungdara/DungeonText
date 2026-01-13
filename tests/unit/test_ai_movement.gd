extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_ai_movement.gd
# Menguji logika AI dalam menentukan target dan arah pergerakan di grid.
# -----------------------------------------------------------------------------

var CombatManager = load("res://src/core/CombatManager.gd")
var CombatEntity = load("res://src/entities/CombatEntity.gd")

var _manager
var _player
var _enemy


func before_each():
	_manager = CombatManager.new()
	add_child(_manager)

	# Mocking container
	_manager.entity_container = Node2D.new()
	_manager.add_child(_manager.entity_container)

	# Setup Player
	_player = CombatEntity.new()
	_player.entity_name = "Player"
	_player.primary_role = "Tank"
	_manager.entity_container.add_child(_player)
	_manager.player_party.append(_player)
	_manager.place_entity_on_grid(_player, Vector2i(0, 0))

	# Setup Enemy
	_enemy = CombatEntity.new()
	_enemy.entity_name = "Enemy"
	_manager.entity_container.add_child(_enemy)
	_manager.enemy_force.append(_enemy)
	_manager.place_entity_on_grid(_enemy, Vector2i(5, 0))


func after_each():
	_manager.free()


func test_approach_nearest_enemy_calculates_correct_direction():
	# Memberikan akses manajer ke player (dibutuhkan untuk mencari target)
	# Dalam implementasi nyata, ini mungkin via singleton atau referensi
	_player.initialize_for_test(_manager)

	var initial_pos = _player.grid_position
	_player.approach_nearest_enemy()

	# Player di (0,0), Enemy di (5,0). Player harus bergerak ke (1,0)
	assert_eq(
		_player.grid_position,
		Vector2i(1, 0),
		"Player should move 1 grid closer to the enemy on X axis."
	)
	assert_ne(_player.grid_position, initial_pos, "Player grid position should have changed.")


func test_approach_does_not_move_if_already_adjacent():
	# Pindahkan player ke (4,0), tepat di sebelah enemy (5,0)
	_manager.place_entity_on_grid(_player, Vector2i(4, 0))
	_player.initialize_for_test(_manager)

	_player.approach_nearest_enemy()

	# Jika sudah bersebelahan, tidak perlu bergerak (siap serang)
	assert_eq(
		_player.grid_position,
		Vector2i(4, 0),
		"Player should stay put if already adjacent to enemy."
	)
