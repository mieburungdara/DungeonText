extends Node2D
class_name CombatEntity

# -----------------------------------------------------------------------------
# CombatEntity.gd
# Mengelola seluruh logika statistik, perilaku AI otomatis baik di mode
# penjelajahan map maupun di dalam pertempuran grid yang masif.
# Menggunakan Resource (.tres) untuk data statis.
# -----------------------------------------------------------------------------

# Sinyal untuk komunikasi antar modul
signal hp_changed(new_hp, max_hp)
signal action_performed(action_name)
signal died(entity_id)

# Preload aset scene pendukung
const FloatingTextScene = preload("res://src/scenes/ui_elements/FloatingText.tscn")

# Node visual internal yang diinisialisasi saat ready
@onready var visual_sprite: Sprite2D = $VisualSprite
@onready var health_bar_fill: ColorRect = $HealthBar/Fill
@onready var impact_particles: GPUParticles2D = $ImpactParticles

# Data Sumber (Resource)
var character_class: CharacterClass
var monster_data: MonsterData

# --- STATISTIK KARAKTER ---
var strength: int = 0
var intelligence: int = 0
var agility: int = 0
var vitality: int = 0
var resistance: int = 0
var dexterity: int = 0

# --- STATUS KESEHATAN DAN IDENTITAS ---
var current_hp: float = 0.0
var max_hp: float = 0.0
var entity_id: String = ""
var entity_name: String = ""

# --- KEPRIBADIAN DAN SIFAT (TRAITS) ---
var permanent_traits: Array = []
var dynamic_traits: Array = []
var primary_role: String = "Novice"
var personality_bias: String = "Aggressive"

# --- LOGIKA PERTEMPURAN ---
var grid_position: Vector2i = Vector2i.ZERO
var is_heavy_unit: bool = false
var stealth_remaining_grids: int = 0
var action_bar: float = 0.0
var skill_cooldowns: Dictionary = {}
var active_skills: Array[SkillData] = [] # Array of Resources!

# --- STATE AI PENJELAJAHAN MAP ---
var is_in_map_mode: bool = false
var spawn_origin: Vector2 = Vector2.ZERO
var territory_radius: float = 150.0
var aggro_radius: float = 200.0
var is_chasing: bool = false
var is_returning: bool = false
var player_node: Node2D = null

# --- TIMER INTERNAL AI ---
var _wandering_timer: float = 0.0
var _next_wander_time: float = 0.0

# --- DEBUG DAN ALAT BANTU ---
var _combat_manager = null
@export var debug_trigger_damage: bool = false:
    set(value):
        if value == true:
            take_damage(20)
            debug_trigger_damage = false


# --- LIFECYCLE FUNCTIONS ---

func _ready():
    _next_wander_time = randf_range(2.0, 5.0)
    hp_changed.connect(_on_hp_changed)
    _setup_visuals()
    print("[%s] Entity Ready. Peran: %s" % [name, primary_role])


func _process(delta):
    if current_hp > 0:
        if is_in_map_mode:
            _process_map_ai(delta)
        else:
            _process_combat_timing(delta)


# --- LOGIKA AI MAP (PENJELAJAHAN) ---

func _process_map_ai(delta: float):
    if is_returning:
        _handle_returning_logic(delta)
        return

    if player_node and not is_chasing:
        var dist = position.distance_to(player_node.position)
        if dist < aggro_radius:
            _start_chasing_player()

    if is_chasing:
        _handle_chasing_logic(delta)
        return

    _wandering_timer += delta
    if _wandering_timer >= _next_wander_time:
        _wandering_timer = 0.0
        _next_wander_time = randf_range(3.0, 7.0)
        ai_wandering()


func ai_wandering():
    if spawn_origin == Vector2.ZERO:
        spawn_origin = position

    var angle = randf() * PI * 2.0
    var dist = randf() * territory_radius
    var target_pos = spawn_origin + Vector2(cos(angle), sin(angle)) * dist

    var tween = create_tween()
    var duration = position.distance_to(target_pos) / 50.0
    tween.tween_property(self, "position", target_pos, duration).set_trans(Tween.TRANS_SINE)
    print("[%s] Patroli ke arah: %s" % [entity_name, str(target_pos)])


func _start_chasing_player():
    is_chasing = true
    var active_tweens = get_tree().get_processed_tweens()
    for t in active_tweens:
        if t.is_valid(): t.kill()
    print("[%s] TERDETEKSI! Mulai mengejar pemain." % entity_name)


func _handle_chasing_logic(delta: float):
    if not player_node:
        is_chasing = false
        return

    var dist_player = position.distance_to(player_node.position)
    var dist_origin = position.distance_to(spawn_origin)

    if dist_player > aggro_radius * 1.5 or dist_origin > territory_radius * 2.5:
        is_chasing = false
        is_returning = true
        print("[%s] Target lepas. Kembali ke sarang." % entity_name)
        return

    var direction = (player_node.position - position).normalized()
    position += direction * 100.0 * delta


func _handle_returning_logic(delta: float):
    var dist_origin = position.distance_to(spawn_origin)
    if dist_origin < 5.0:
        is_returning = false
        print("[%s] Tiba di asal. Melanjutkan patroli." % entity_name)
        return

    var direction = (spawn_origin - position).normalized()
    position += direction * 80.0 * delta


# --- LOGIKA PERTEMPURAN (COMBAT) ---

func _process_combat_timing(delta: float):
    var action_speed = 30.0 + (float(agility) * 1.5)
    action_bar += action_speed * delta
    
    for s_id in skill_cooldowns.keys():
        if skill_cooldowns[s_id] > 0:
            skill_cooldowns[s_id] -= delta

    if action_bar >= 100.0:
        decide_next_combat_action()
        action_bar = 0.0


func decide_next_combat_action():
    if has_trait("Coward") and (current_hp / max_hp) < 0.3:
        _perform_flee_movement()
        return
        
    # Gunakan skill berdasarkan urutan prioritas daftar skill
    for skill in active_skills:
        if skill_cooldowns.get(skill.id, 0.0) <= 0:
            try_use_skill(skill)
            return
            
    # Jika tidak ada skill siap, lakukan pergerakan default berdasarkan role
    match primary_role:
        "Assassin":
            approach_nearest_enemy(is_stealth_active())
        _:
            approach_nearest_enemy()


func try_use_skill(skill_res: SkillData):
    if not skill_res: return
    
    var skill_id = skill_res.id
    
    if skill_cooldowns.get(skill_id, 0.0) <= 0:
        var cd_reduction = 1.0 - (float(intelligence) * 0.01)
        skill_cooldowns[skill_id] = skill_res.cooldown_duration * clamp(cd_reduction, 0.5, 1.0)
        
        spawn_floating_text(skill_res.display_name, Color.CYAN)
        
        var target = find_nearest_enemy()
        if target and (target.grid_position - grid_position).length_squared() <= 2.0: # Aproksimasi jarak 1-1.41
            var dmg = calculate_damage(target, skill_res.damage_multiplier, skill_res.element)
            target.take_damage(dmg, skill_res.element)
            
        emit_signal("action_performed", "Used " + skill_res.display_name)


func calculate_damage(target: Node, multiplier: float, element: String) -> float:
    var base_power = strength if element == "Physical" else intelligence
    var raw_damage = float(base_power) * multiplier
    var damage = raw_damage - float(target.resistance)
    return max(1.0, damage)


func take_damage(amount: float, element: String = "Physical"):
    current_hp = max(0.0, current_hp - amount)
    emit_signal("hp_changed", current_hp, max_hp)
    spawn_floating_text(str(int(amount)), Color.RED)
    
    if impact_particles:
        impact_particles.restart()
        impact_particles.emitting = true
        
    if current_hp <= 0:
        emit_signal("died", entity_id)
        if Engine.has_singleton("GlobalSignals"):
            GlobalSignals.emit_signal("party_member_died", entity_id)
        queue_free()


# --- FUNGSI HELPER DAN VISUAL ---

func initialize_player(save_data: Dictionary, class_res: CharacterClass):
    entity_id = save_data.get("id", "unknown")
    entity_name = save_data.get("name", "Unnamed")
    character_class = class_res
    primary_role = class_res.display_name
    
    # Hitung Stat: Base (Resource) + Allocated (Save Data)
    var allocated = save_data.get("allocated_stats", {})
    strength = class_res.base_strength + allocated.get("strength", 0)
    intelligence = class_res.base_intelligence + allocated.get("intelligence", 0)
    agility = class_res.base_agility + allocated.get("agility", 0)
    vitality = class_res.base_vitality + allocated.get("vitality", 0)
    resistance = class_res.base_resistance + allocated.get("resistance", 0)
    dexterity = class_res.base_dexterity + allocated.get("dexterity", 0)
    
    # Load Skills (Innate) dengan konversi tipe
    active_skills.clear()
    for skill_res in class_res.innate_skills:
        if skill_res is SkillData:
            active_skills.append(skill_res)
    
    # TODO: Load learned skills dari save data (perlu convert ID string ke Resource)
    
    _finalize_initialization()

func initialize_monster(data_res: MonsterData, instance_id: String):
    entity_id = instance_id
    entity_name = data_res.display_name
    monster_data = data_res
    primary_role = "Monster"
    
    strength = data_res.strength
    intelligence = data_res.intelligence
    agility = data_res.agility
    vitality = data_res.vitality
    resistance = data_res.resistance
    dexterity = data_res.dexterity
    
    aggro_radius = float(data_res.detection_range_grids * 32) # Konversi grid ke pixel
        
    # Konversi Array[Resource] ke Array[SkillData] secara manual
    active_skills.clear()
    for skill_res in data_res.skills:
        if skill_res is SkillData:
            active_skills.append(skill_res)
    
    _finalize_initialization()
func _finalize_initialization():
    max_hp = 50.0 + (float(vitality) * 10.0)
    current_hp = max_hp
    _setup_visuals()
    emit_signal("hp_changed", current_hp, max_hp)

func _setup_visuals():
    if not visual_sprite: return
    visual_sprite.visible = true
    
    var tex: Texture2D
    if character_class and character_class.icon:
        tex = character_class.icon
    elif monster_data and monster_data.icon:
        tex = monster_data.icon
    
    # Fallback ke AssetManager jika Resource tidak punya icon atau null
    if not tex and Engine.has_singleton("AssetManager"):
        var icon_id = "icon_" + primary_role.to_lower().strip_edges()
        tex = AssetManager.get_sprite_texture(icon_id)
        
    # Fallback Terakhir: Paksa Placeholder jika masih null
    if not tex and Engine.has_singleton("AssetManager"):
        tex = AssetManager.get_placeholder()
        
    if tex:
        visual_sprite.texture = tex


func _on_hp_changed(hp, m_hp):
    if health_bar_fill:
        var ratio = hp / m_hp
        health_bar_fill.size.x = ratio * 32.0
        health_bar_fill.color = Color.RED if ratio < 0.3 else Color.GREEN


func find_nearest_enemy(prefer_farthest: bool = false):
    if _combat_manager == null: return null
    var enemies = _combat_manager.enemy_force if self in _combat_manager.player_party else _combat_manager.player_party
    var result = null
    var extreme_dist = -1 if prefer_farthest else 99999
    for e in enemies:
        if not is_instance_valid(e) or e.current_hp <= 0: continue
        var d = (e.grid_position - grid_position).abs()
        var dist = d.x + d.y
        if (prefer_farthest and dist > extreme_dist) or (not prefer_farthest and dist < extreme_dist):
            extreme_dist = dist
            result = e
    return result


func approach_nearest_enemy(stealth: bool = false):
    var target = find_nearest_enemy(stealth)
    if target == null: return
        
    var target_pos = target.grid_position
    var diff = target_pos - grid_position
    var dist = abs(diff.x) + abs(diff.y)
    
    if dist <= 1:
        if active_skills.size() > 0:
            try_use_skill(active_skills[0])
        return
        
    var next_step = Vector2i.ZERO
    if abs(diff.x) >= abs(diff.y):
        next_step.x = sign(diff.x)
    else:
        next_step.y = sign(diff.y)
        
    var target_grid = grid_position + next_step
    
    if _combat_manager and _combat_manager.request_movement(self, target_grid):
        var old_pos = grid_position
        grid_position = target_grid
        
        if is_heavy_unit:
            visualize_step_movement(old_pos, target_grid)
        else:
            visualize_jump_movement(old_pos, target_grid)


func _perform_flee_movement():
    var target = find_nearest_enemy()
    if target == null: return
    
    var diff = grid_position - target.grid_position
    var escape_dir = Vector2i(sign(diff.x) if diff.x != 0 else 1, sign(diff.y) if diff.y != 0 else 1)
    var target_grid = grid_position + escape_dir
    
    if _combat_manager and _combat_manager.request_movement(self, target_grid):
        var old_pos = grid_position
        grid_position = target_grid
        visualize_jump_movement(old_pos, target_grid)


func visualize_step_movement(_from: Vector2i, to: Vector2i):
    create_tween().tween_property(self, "position", Vector2(to * 32), 0.2)


func visualize_jump_movement(from: Vector2i, to: Vector2i):
    var target = Vector2(to * 32)
    var peak = (Vector2(from * 32) + target) / 2.0
    peak.y -= 15.0
    var tween = create_tween()
    tween.tween_property(self, "position", peak, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.tween_property(self, "position", target, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func spawn_floating_text(txt: String, color: Color):
    var ft = FloatingTextScene.instantiate()
    ft.position = Vector2(0, -20)
    add_child(ft)
    ft.setup(txt, color)


func has_trait(trait_name: String) -> bool:
    return trait_name in permanent_traits


func is_stealth_active() -> bool:
    return stealth_remaining_grids > 0
