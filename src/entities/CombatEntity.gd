extends Node2D
class_name CombatEntity

# -----------------------------------------------------------------------------
# CombatEntity.gd - Fondasi Dasar untuk Karakter dan Monster
# Mengatur statistik, Trait, Behavior, dan pergerakan di atas Grid.
# -----------------------------------------------------------------------------

# Preload scene UI
const FloatingTextScene = preload("res://src/scenes/ui_elements/FloatingText.tscn")

# Statistik Utama
var strength: int = 0
var intelligence: int = 0
var agility: int = 0
var vitality: int = 0
var resistance: int = 0
var dexterity: int = 0

# Status Kesehatan
var current_hp: float = 0.0
var max_hp: float = 0.0

# Kepribadian
var permanent_traits: Array = []
var dynamic_traits: Array = []
var primary_role: String = "Novice"
var personality_bias: String = "Aggressive"

# Logika
var is_heavy_unit: bool = false
var stealth_remaining_grids: int = 0
var action_bar: float = 0.0
var skill_cooldowns: Dictionary = {}
var active_skills: Array = []

# Referensi Grid & Identitas
var grid_position: Vector2i = Vector2i.ZERO
var entity_id: String = ""
var entity_name: String = ""

# --- MAP EXPLORATION AI STATE ---
var spawn_origin: Vector2 = Vector2.ZERO
var territory_radius: float = 150.0  # Batas maksimal bergerak dari spawn_origin
var is_returning: bool = false  # Flag saat sedang berjalan kembali ke asal
var is_chasing: bool = false  # Flag saat sedang mengejar pemain
var is_in_map_mode: bool = false  # Flag untuk membedakan mode map dan combat
var player_node: Node2D = null  # Referensi ke pemain untuk deteksi jarak
var aggro_radius: float = 200.0  # Jarak deteksi untuk mengejar
# --------------------------------

# Timer Internal untuk Map AI
var _wandering_timer: float = 0.0
var _next_wander_time: float = 0.0

# Node Visual
@onready var visual_sprite: Sprite2D = $VisualSprite
@onready var health_bar_fill: ColorRect = $HealthBar/Fill
@onready var impact_particles: GPUParticles2D = $ImpactParticles

# --- DEBUG TOOLS ---
@export var debug_trigger_damage: bool = false:
	set(value):
		if value == true:
			take_damage(20)
			debug_trigger_damage = false
# --------------------

# Referensi Internal
var _combat_manager = null

signal hp_changed(new_hp, max_hp)
signal action_performed(action_name)
signal died(entity_id)


func _ready():
	# Randomize next wander time awal
	_next_wander_time = randf_range(2.0, 5.0)
	hp_changed.connect(_on_hp_changed)
	_setup_visuals()
	print("[%s] Entity Ready. Role: %s" % [name, primary_role])


func _setup_visuals():
	if has_node("VisualSprite"):
		visual_sprite = get_node("VisualSprite")
	else:
		visual_sprite = Sprite2D.new()
		visual_sprite.name = "VisualSprite"
		add_child(visual_sprite)

	if Engine.has_singleton("AssetManager"):
		var icon_id = "icon_" + primary_role.to_lower()
		visual_sprite.texture = AssetManager.get_sprite_texture(icon_id)


func initialize(char_data: Dictionary, class_data: Dictionary):
	entity_id = char_data.get("id", "unknown")
	entity_name = char_data.get("name", "Unnamed")
	primary_role = class_data.get("name", "Novice")

	var base = class_data.get("base_stats", {})
	var allocated = char_data.get("allocated_stats", {})

	strength = base.get("strength", 0) + allocated.get("strength", 0)
	intelligence = base.get("intelligence", 0) + allocated.get("intelligence", 0)
	agility = base.get("agility", 0) + allocated.get("agility", 0)
	vitality = base.get("vitality", 0) + allocated.get("vitality", 0)
	resistance = base.get("resistance", 0) + allocated.get("resistance", 0)
	dexterity = base.get("dexterity", 0) + allocated.get("dexterity", 0)

	var traits = char_data.get("traits", {})
	permanent_traits = (
		traits.get("permanent", {}).get("positive", [])
		+ traits.get("permanent", {}).get("negative", [])
	)
	dynamic_traits = (
		traits.get("dynamic", {}).get("trauma", []) + traits.get("dynamic", {}).get("glory", [])
	)
	active_skills = class_data.get("innate_skills", []) + char_data.get("learned_skills", [])

	if primary_role in ["Swordman", "Paladin", "Porter"]:
		is_heavy_unit = true

	recalculate_derived_stats()

	if char_data.has("icon_id") and Engine.has_singleton("AssetManager"):
		visual_sprite.texture = AssetManager.get_sprite_texture(char_data["icon_id"])


func initialize_for_test(manager):
	_combat_manager = manager


func recalculate_derived_stats():
	max_hp = 50.0 + (float(vitality) * 10.0)
	current_hp = max_hp
	emit_signal("hp_changed", current_hp, max_hp)


func calculate_damage(target: CombatEntity, multiplier: float, element: String) -> float:
	var base_power = strength if element == "Physical" else intelligence
	var raw_damage = float(base_power) * multiplier
	var damage = raw_damage - float(target.resistance)
	return max(1.0, damage)


func take_damage(amount: float, element: String = "Physical"):
	current_hp -= amount
	if current_hp < 0:
		current_hp = 0

	emit_signal("hp_changed", current_hp, max_hp)

	# Memunculkan teks melayang (Merah untuk damage)
	spawn_floating_text(str(int(amount)), Color.RED)

	# Memicu efek partikel benturan
	if impact_particles:
		impact_particles.restart()
		impact_particles.emitting = true

	# Memicu partikel elemen
	_trigger_elemental_particles(element)

	if current_hp <= 0:
		current_hp = 0
		emit_signal("died", entity_id)
		if Engine.has_singleton("GlobalSignals"):
			GlobalSignals.emit_signal("party_member_died", entity_id)


func _trigger_elemental_particles(element: String):
	print("[%s] Pemicu partikel elemen: %s" % [entity_name, element])
	# TODO: Implementasi GPUParticles2D nyata berdasarkan elemen.
	# Untuk saat ini hanya output debug dan shader warna sederhana.
	match element:
		"Physical":
			_apply_hit_flash()
		"Fire":
			_apply_burn_effect()
		"Ice":
			_apply_freeze_effect()


func _apply_hit_flash():
	# Visual feedback saat terkena serangan fisik
	if visual_sprite:
		var tween = create_tween()
		tween.tween_property(visual_sprite, "modulate", Color.RED, 0.1)
		tween.tween_property(visual_sprite, "modulate", Color.WHITE, 0.1)


func _apply_burn_effect():
	# TODO: Aktifkan Shader Api
	print("   > Visual: Efek Burn (Shader Merah) Aktif.")


func _apply_freeze_effect():
	# TODO: Aktifkan Shader Es
	print("   > Visual: Efek Freeze (Shader Biru) Aktif.")


func spawn_floating_text(text: String, color: Color):
	var ft = FloatingTextScene.instantiate()
	ft.position = Vector2(0, -20)  # Muncul sedikit di atas karakter
	add_child(ft)
	ft.setup(text, color)


func _on_hp_changed(new_hp, m_hp):
	if health_bar_fill:
		var ratio = clamp(new_hp / m_hp, 0.0, 1.0)
		health_bar_fill.size.x = ratio * 32.0
		if ratio < 0.3:
			health_bar_fill.color = Color(0.8, 0.2, 0.2)
		else:
			health_bar_fill.color = Color(0.2, 0.8, 0.2)


func _process(delta):
	if current_hp > 0:
		if is_in_map_mode:
			_process_map_ai(delta)
		else:
			process_action_timing(delta)
			process_cooldowns(delta)


func _process_map_ai(delta: float):
	# Prioritas 1: Logika Kembali ke Titik Asal
	if is_returning:
		_handle_returning(delta)
		return

	# Prioritas 2: Cek Deteksi Pemain (Aggro)
	if player_node and not is_chasing:
		var dist_to_player = position.distance_to(player_node.position)
		if dist_to_player < aggro_radius:
			is_chasing = true
			# Hentikan Tween wandering jika ada
			var tw = get_tree().get_processed_tweens()
			for t in tw:
				if t.is_valid():
					t.kill()
			print("[%s] AGGRO! Mengejar pemain." % entity_name)

	# Prioritas 3: Logika Pengejaran
	if is_chasing:
		_handle_chasing(delta)
		return

	# Prioritas 4: Logika Wandering (Patroli Lokal)
	_wandering_timer += delta
	if _wandering_timer >= _next_wander_time:
		_wandering_timer = 0.0
		_next_wander_time = randf_range(3.0, 7.0)  # Jeda istirahat acak
		ai_wandering()


func _handle_chasing(delta: float):
	if not player_node:
		is_chasing = false
		return

	var dist_to_player = position.distance_to(player_node.position)
	var dist_to_origin = position.distance_to(spawn_origin)

	# Batas pengejaran (Keluar radius aggro atau keluar batas teritorial maksimal)
	if dist_to_player > aggro_radius * 1.5 or dist_to_origin > territory_radius * 2.5:
		is_chasing = false
		is_returning = true
		print("[%s] Pemain terlalu jauh. Kembali ke asal." % entity_name)
		return

	# Gerak ke arah pemain secara responsif (Kecepatan kejar 100 px/s)
	var dir = (player_node.position - position).normalized()
	position += dir * 100.0 * delta


func _handle_returning(delta: float):
	var dist_to_origin = position.distance_to(spawn_origin)
	if dist_to_origin < 5.0:
		is_returning = false
		print("[%s] Kembali berpatroli di asal." % entity_name)
		return

	# Gerak kembali ke spawn_origin (Kecepatan kembali 80 px/s)
	var dir = (spawn_origin - position).normalized()
	position += dir * 80.0 * delta


func ai_wandering():
	# Pastikan monster memiliki titik asal
	if spawn_origin == Vector2.ZERO:
		spawn_origin = position

	# Pilih titik target acak di dalam jangkauan territory_radius
	var angle = randf() * PI * 2.0
	var dist = randf() * territory_radius
	var target_pos = spawn_origin + Vector2(cos(angle), sin(angle)) * dist

	# Gerakkan sprite secara halus menggunakan Tween (kecepatan lambat 50 px/s)
	var tween = create_tween()
	var travel_dist = position.distance_to(target_pos)
	var duration = travel_dist / 50.0

	tween.tween_property(self, "position", target_pos, duration).set_trans(Tween.TRANS_SINE)
	print("[%s] Wandering to %s" % [entity_name, str(target_pos)])


func process_action_timing(delta: float):
	var action_speed = 10.0 + (float(agility) * 0.5)
	action_bar += action_speed * delta

	if action_bar >= 100.0:
		decide_next_action()
		action_bar = 0.0


func process_cooldowns(delta: float):
	for skill_id in skill_cooldowns.keys():
		if skill_cooldowns[skill_id] > 0:
			skill_cooldowns[skill_id] -= delta


func get_cooldown_reduction_multiplier() -> float:
	var reduction = float(intelligence) * 0.01
	return clamp(1.0 - reduction, 0.5, 1.0)


func decide_next_action():
	# 1. Cek Kondisi Khusus (Trait Coward)
	if has_trait("Coward") and (current_hp / max_hp) < 0.3:
		move_away_from_enemies()
		return

	# 2. SISTEM PRIORITAS SKILL OTOMATIS
	# Iterasi daftar skill berdasarkan urutan letaknya (Slot 1 adalah prioritas tertinggi)
	for skill_id in active_skills:
		if skill_cooldowns.get(skill_id, 0.0) <= 0:
			# Skill siap digunakan. Gunakan dan hentikan keputusan ronde ini.
			try_use_skill(skill_id)
			return  # Hentikan proses setelah satu skill dieksekusi

	# 3. Logika Pergerakan Default (Jika tidak ada skill yang siap)
	match primary_role:
		"Porter":
			move_away_from_enemies()
		"Assassin":
			approach_nearest_enemy(is_stealth_active())
		_:
			approach_nearest_enemy()


func check_and_perform_support() -> bool:
	return false


func is_stealth_ready() -> bool:
	return (
		"skill_stealth" in active_skills
		and skill_cooldowns.get("skill_stealth", 0.0) <= 0
		and stealth_remaining_grids <= 0
	)


func is_stealth_active() -> bool:
	return stealth_remaining_grids > 0


func approach_nearest_enemy(prefer_backline: bool = false):
	var target_enemy = find_nearest_enemy(prefer_backline)
	if target_enemy == null:
		return

	var target_pos = target_enemy.grid_position
	var dist = (target_pos - grid_position).abs()
	var total_dist = dist.x + dist.y

	if total_dist <= 1:
		return

	var next_pos = grid_position
	if dist.x > dist.y:
		next_pos.x += sign(target_pos.x - grid_position.x)
	else:
		next_pos.y += sign(target_pos.y - grid_position.y)

	if _combat_manager and _combat_manager.request_movement(self, next_pos):
		move_to_grid(next_pos)


func move_away_from_enemies():
	var target_enemy = find_nearest_enemy()
	if target_enemy == null:
		return

	var enemy_pos = target_enemy.grid_position
	var diff = grid_position - enemy_pos

	var escape_dir = Vector2i.ZERO
	if abs(diff.x) >= abs(diff.y):
		escape_dir.x = sign(diff.x) if diff.x != 0 else (1 if randf() > 0.5 else -1)
	else:
		escape_dir.y = sign(diff.y) if diff.y != 0 else (1 if randf() > 0.5 else -1)

	var next_pos = grid_position + escape_dir

	if _combat_manager and _combat_manager.request_movement(self, next_pos):
		move_to_grid(next_pos)


func find_nearest_enemy(prefer_farthest: bool = false) -> CombatEntity:
	if _combat_manager == null:
		return null

	var enemies = []
	if self in _combat_manager.player_party:
		enemies = _combat_manager.enemy_force
	else:
		enemies = _combat_manager.player_party

	var result = null
	var extreme_dist = -1 if prefer_farthest else 99999

	for e in enemies:
		# KRUSIAL: Abaikan unit yang sedang Stealth atau sudah mati
		if e.current_hp <= 0 or e.is_stealth_active():
			continue

		var d = (e.grid_position - grid_position).abs()
		var dist = d.x + d.y

		if prefer_farthest:
			if dist > extreme_dist:
				extreme_dist = dist
				result = e
		else:
			if dist < extreme_dist:
				extreme_dist = dist
				result = e

	return result


func move_to_grid(target_pos: Vector2i):
	var old_pos = grid_position
	grid_position = target_pos

	if stealth_remaining_grids > 0:
		stealth_remaining_grids -= 1
		if stealth_remaining_grids <= 0:
			remove_stealth_visual()

	if is_heavy_unit:
		visualize_step_movement(old_pos, target_pos)
	else:
		visualize_jump_movement(old_pos, target_pos)


func visualize_step_movement(from: Vector2i, to: Vector2i):
	var target_pixel_pos = Vector2(to.x * 32, to.y * 32)
	var tween = create_tween()
	tween.tween_property(self, "position", target_pixel_pos, 0.3).set_trans(Tween.TRANS_SINE)


func visualize_jump_movement(from: Vector2i, to: Vector2i):
	var target_pixel_pos = Vector2(to.x * 32, to.y * 32)
	var jump_peak = (Vector2(from * 32) + target_pixel_pos) / 2.0
	jump_peak.y -= 16.0

	var tween = create_tween()
	tween.set_parallel(false)
	tween.tween_property(self, "position", jump_peak, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(
		Tween.EASE_OUT
	)
	(
		tween
		. tween_property(self, "position", target_pixel_pos, 0.15)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)


func try_use_skill(skill_id: String):
	var base_cd = 5.0

	if Engine.has_singleton("DataLoader"):
		var skill_data = DataLoader.load_skill_data(skill_id)
		if not skill_data.is_empty():
			base_cd = skill_data.get("cooldown_duration", 5.0)

	if skill_cooldowns.get(skill_id, 0.0) <= 0:
		skill_cooldowns[skill_id] = base_cd * get_cooldown_reduction_multiplier()

		# Visualisasi nama skill yang digunakan
		spawn_floating_text(skill_id.replace("skill_", "").capitalize(), Color.CYAN)

		if skill_id == "skill_stealth":
			stealth_remaining_grids = 5
			apply_stealth_visual()

		emit_signal("action_performed", "Used " + skill_id)


func has_trait(trait_name: String) -> bool:
	return trait_name in permanent_traits or trait_name in dynamic_traits


func apply_stealth_visual():
	if visual_sprite:
		visual_sprite.modulate.a = 0.5


func remove_stealth_visual():
	if visual_sprite:
		visual_sprite.modulate.a = 1.0
