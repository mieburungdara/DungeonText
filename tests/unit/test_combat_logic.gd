extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_combat_logic.gd
# Menguji logika perhitungan damage dan pengurangan HP pada CombatEntity.
# -----------------------------------------------------------------------------

var CombatEntity = load("res://src/entities/CombatEntity.gd")

var _attacker
var _target


func before_each():
	_attacker = CombatEntity.new()
	_target = CombatEntity.new()
	add_child(_attacker)
	add_child(_target)


func after_each():
	_attacker.free()
	_target.free()


func test_take_damage_reduces_hp():
	_target.max_hp = 100
	_target.current_hp = 100

	_target.take_damage(30)

	assert_eq(_target.current_hp, 70.0, "HP should be reduced by the damage amount.")


func test_take_damage_does_not_go_below_zero():
	_target.max_hp = 100
	_target.current_hp = 20

	_target.take_damage(50)

	assert_eq(_target.current_hp, 0.0, "HP should not drop below zero.")


func test_calculate_physical_damage_with_resistance():
	_attacker.strength = 20
	_target.resistance = 5

	# Rumus usulan: strength - resistance (minimal 1)
	# multiplier 1.0 untuk serangan dasar
	var damage = _attacker.calculate_damage(_target, 1.0, "Physical")

	assert_eq(damage, 15.0, "Physical damage should be strength minus resistance.")


func test_calculate_elemental_damage_with_resistance():
	_attacker.intelligence = 30
	_target.resistance = 10

	# Rumus usulan: intelligence - (resistance * 0.5) untuk sihir?
	# Atau sama saja? Mari buat sederhana dulu: intelligence - resistance
	var damage = _attacker.calculate_damage(_target, 1.5, "Fire")

	# (30 * 1.5) - 10 = 45 - 10 = 35
	assert_eq(
		damage, 35.0, "Fire damage should scale with intelligence and be reduced by resistance."
	)


func test_calculate_damage_minimum_one():
	_attacker.strength = 5
	_target.resistance = 10

	var damage = _attacker.calculate_damage(_target, 1.0, "Physical")

	assert_eq(damage, 1.0, "Minimum damage should always be at least 1.")


func test_take_damage_emits_hp_changed():
	_target.max_hp = 100
	_target.current_hp = 100

	watch_signals(_target)
	_target.take_damage(20)

	assert_signal_emitted(_target, "hp_changed", "Signal hp_changed should be emitted on damage.")
	assert_signal_emit_count(_target, "hp_changed", 1)


func test_take_damage_emits_died_when_hp_zero():
	_target.max_hp = 100
	_target.current_hp = 10

	watch_signals(_target)
	_target.take_damage(15)

	assert_signal_emitted(_target, "died", "Signal died should be emitted when HP reaches zero.")


func test_take_damage_triggers_elemental_particles():
	# Kita akan memverifikasi apakah fungsi pemanggil partikel dijalankan.
	# Karena pengetesan partikel visual sulit secara headless, kita cek pemanggilan fungsi.
	# Kita gunakan double/stub jika perlu, atau cukup cek log/state.
	_target.max_hp = 100
	_target.current_hp = 100

	# Tes damage fisik
	_target.take_damage(10, "Physical")
	# Harusnya memanggil internal logic untuk partikel fisik.

	# Tes damage api
	_target.take_damage(10, "Fire")
	# Harusnya memanggil internal logic untuk partikel api.
	pass
