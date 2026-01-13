extends Node
class_name StatComponent

# -----------------------------------------------------------------------------
# StatComponent.gd
# Mengelola Statistik, HP, Leveling, dan Kalkulasi Damage secara utuh.
# TIDAK ADA RINGKASAN: Seluruh detail kalkulasi dan log HP utuh.
# -----------------------------------------------------------------------------

var entity: CombatEntity

# --- STATISTIK KARAKTER ---
var level: int = 1
var strength: int = 0
var intelligence: int = 0
var agility: int = 0
var vitality: int = 0
var resistance: int = 0
var dexterity: int = 0

# --- STATUS KESEHATAN ---
var current_hp: float = 0.0
var max_hp: float = 0.0

func get_stat_at_level(base: int, growth: float, cur_level: int) -> int:
	# Rumus pertumbuhan dengan pembulatan ke bawah (floori) sesuai saran pengguna
	return base + floori(growth * (cur_level - 1))

func initialize_player_stats(save_data: Dictionary, class_res: CharacterClass):
	level = save_data.get("level", 1)
	var allocated = save_data.get("allocated_stats", {})
	
	# KALKULASI MAX HP
	max_hp = float(get_stat_at_level(class_res.base_hp, class_res.growth_hp, level))
	current_hp = max_hp
	
	# KALKULASI STAT LAINNYA
	strength = get_stat_at_level(class_res.base_strength, class_res.growth_strength, level) + allocated.get("strength", 0)
	intelligence = get_stat_at_level(class_res.base_intelligence, class_res.growth_intelligence, level) + allocated.get("intelligence", 0)
	agility = get_stat_at_level(class_res.base_agility, class_res.growth_agility, level) + allocated.get("agility", 0)
	vitality = get_stat_at_level(class_res.base_vitality, class_res.growth_vitality, level) + allocated.get("vitality", 0)
	resistance = get_stat_at_level(class_res.base_resistance, class_res.growth_resistance, level) + allocated.get("resistance", 0)
	dexterity = get_stat_at_level(class_res.base_dexterity, class_res.growth_dexterity, level) + allocated.get("dexterity", 0)

func initialize_monster_stats(data_res: MonsterData):
	level = 1
	max_hp = float(data_res.base_hp)
	current_hp = max_hp
	
	strength = data_res.strength
	intelligence = data_res.intelligence
	agility = data_res.agility
	vitality = data_res.vitality
	resistance = data_res.resistance
	dexterity = data_res.dexterity

func calculate_damage(target: Node, multiplier: float, element: String) -> float:
	var base_power = strength if element == "Physical" else intelligence
	var raw_damage = float(base_power) * multiplier
	# Keamanan akses properti resistance pada StatComponent target
	var target_resists = 0.0
	if target.has_node("StatComponent"):
		target_resists = float(target.get_node("StatComponent").resistance)
	
	var damage = raw_damage - target_resists
	return max(1.0, damage)

func take_damage(amount: float, element: String = "Physical"):
	current_hp = max(0.0, current_hp - amount)
	entity.emit_signal("hp_changed", current_hp, max_hp)
	
	# Trigger Visual Feedback via entity hub
	if entity.visuals:
		entity.visuals.spawn_floating_text(str(int(amount)), Color.RED)
		entity.visuals.play_impact_effect()
		
	if current_hp <= 0:
		print("[%s] TEWAS!" % entity.entity_name)
		entity.emit_signal("died", entity.entity_id)
		if Engine.has_singleton("GlobalSignals"):
			GlobalSignals.emit_signal("party_member_died", entity.entity_id)
		entity.queue_free()