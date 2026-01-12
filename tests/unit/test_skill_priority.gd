extends "res://addons/gut/test.gd"

# -----------------------------------------------------------------------------
# test_skill_priority.gd
# Menguji urutan prioritas eksekusi skill otomatis oleh AI.
# -----------------------------------------------------------------------------

var CombatEntity = load("res://src/entities/CombatEntity.gd")

var _entity

func before_each():
	_entity = CombatEntity.new()
	add_child(_entity)
	_entity.entity_name = "Test Unit"

func after_each():
	_entity.free()

func test_priority_slot_1_over_slot_2():
	# Slot 1: Slash (CD 0), Slot 2: Fireball (CD 0)
	_entity.active_skills = ["skill_slash", "skill_fireball"]
	_entity.skill_cooldowns = {"skill_slash": 0.0, "skill_fireball": 0.0}
	
	watch_signals(_entity)
	_entity.decide_next_action()
	
	# Harus menggunakan slash (Slot 1) karena prioritas lebih tinggi
	assert_signal_emitted_with_parameters(_entity, "action_performed", ["Used skill_slash"])

func test_uses_slot_2_if_slot_1_on_cooldown():
	# Slot 1: Slash (CD 5s), Slot 2: Fireball (CD 0)
	_entity.active_skills = ["skill_slash", "skill_fireball"]
	_entity.skill_cooldowns = {"skill_slash": 5.0, "skill_fireball": 0.0}
	
	watch_signals(_entity)
	_entity.decide_next_action()
	
	# Harus menggunakan fireball (Slot 2) karena slash sedang CD
	assert_signal_emitted_with_parameters(_entity, "action_performed", ["Used skill_fireball"])

func test_does_nothing_if_all_skills_on_cooldown():
	# Semua skill CD
	_entity.active_skills = ["skill_slash", "skill_fireball"]
	_entity.skill_cooldowns = {"skill_slash": 5.0, "skill_fireball": 10.0}
	
	watch_signals(_entity)
	_entity.decide_next_action()
	
	# Tidak boleh ada aksi skill yang dilakukan
	assert_signal_emit_count(_entity, "action_performed", 0)
