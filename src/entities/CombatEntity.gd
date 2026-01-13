extends Node2D
class_name CombatEntity

# -----------------------------------------------------------------------------
# CombatEntity.gd
# Node Pusat (Hub Modular).
# Mengelola Identitas, Resource (.tres), dan koordinasi antar komponen.
# TIDAK ADA RINGKASAN: Seluruh detail fungsi inisialisasi dan log harus 100% utuh.
# -----------------------------------------------------------------------------

# Sinyal
signal hp_changed(new_hp, max_hp)
signal action_performed(action_name)
signal died(entity_id)

# Preload (Perbaikan path: Menghapus double res://)
const FloatingTextScene = preload("res://src/scenes/ui_elements/FloatingText.tscn")

# Node Visual Internal
@onready var visual_sprite: Sprite2D = $VisualSprite
@onready var health_bar_fill: ColorRect = $HealthBar/Fill
@onready var impact_particles: GPUParticles2D = $ImpactParticles

# Komponen Logika
var stats: StatComponent
var visuals: VisualComponent
var combat_ai: CombatAIComponent
var map_ai: MapAIComponent

# Data Sumber (Resource)
var character_class: CharacterClass
var monster_data: MonsterData

# --- VARIABEL STATUS DAN IDENTITAS ---
var entity_id: String = ""
var entity_name: String = ""
var primary_role: String = "Novice"
var permanent_traits: Array = []
var dynamic_traits: Array = []

# --- AKES VARIABEL STATISTIK (Proxy ke StatComponent) ---
# Perbaikan: Menggunakan indented block untuk custom getter agar sesuai standar Godot 4.
var level: int:
    get: return stats.level
var current_hp: float:
    get: return stats.current_hp
var max_hp: float:
    get: return stats.max_hp
var strength: int:
    get: return stats.strength
var intelligence: int:
    get: return stats.intelligence
var agility: int:
    get: return stats.agility
var vitality: int:
    get: return stats.vitality
var resistance: int:
    get: return stats.resistance
var dexterity: int:
    get: return stats.dexterity

# --- LOGIKA PERTEMPURAN ---
var grid_position: Vector2i = Vector2i.ZERO
var is_heavy_unit: bool = false
var stealth_remaining_grids: int = 0
var action_bar: float = 0.0
var skill_cooldowns: Dictionary = {}
var active_skills: Array[SkillData] = []

# --- STATE AI PENJELAJAHAN MAP ---
var is_in_map_mode: bool = false
var spawn_origin: Vector2 = Vector2.ZERO
var territory_radius: float = 150.0
var aggro_radius: float = 200.0
var is_chasing: bool = false
var is_returning: bool = false
var player_node: Node2D = null
var active_tween: Tween

# --- DEBUG ---
var _combat_manager = null
@export var debug_trigger_damage: bool = false:
    set(value):
        if value == true:
            take_damage(20)
            debug_trigger_damage = false


# --- LIFECYCLE ---

func _ready():
    _init_modular_components()
    hp_changed.connect(visuals.update_hp_bar)
    print("[%s] CombatEntity Hub: Ready." % entity_name)


func _init_modular_components():
    # Inisialisasi komponen modular
    stats = StatComponent.new()
    stats.entity = self
    add_child(stats)
    
    visuals = VisualComponent.new()
    visuals.entity = self
    add_child(visuals)
    visuals.setup_visual_nodes(visual_sprite, health_bar_fill, impact_particles)
    
    combat_ai = CombatAIComponent.new()
    combat_ai.entity = self
    add_child(combat_ai)
    
    map_ai = MapAIComponent.new()
    map_ai.entity = self
    add_child(map_ai)


func _process(delta: float):
    if stats.current_hp > 0:
        if is_in_map_mode:
            map_ai.process_map_ai(delta)
        else:
            combat_ai.process_combat_timing(delta)


# --- LOGIKA CORE COMBAT (Dipanggil oleh Komponen) ---

func try_use_skill_on_target(skill_res: SkillData, target: Node):
    if not skill_res: return
    
    if skill_cooldowns.get(skill_res.id, 0.0) <= 0:
        var cd_reduction = 1.0 - (float(stats.intelligence) * 0.01)
        skill_cooldowns[skill_res.id] = skill_res.cooldown_duration * clamp(cd_reduction, 0.5, 1.0)
        
        visuals.spawn_floating_text(skill_res.display_name, Color.CYAN)
        
        var dmg = stats.calculate_damage(target, skill_res.damage_multiplier, skill_res.element)
        if target.has_node("StatComponent"):
            target.get_node("StatComponent").take_damage(dmg, skill_res.element)
            
        print("[%s] menyerang [%s] dengan %s sebesar %.1f" % [entity_name, target.entity_name, skill_res.display_name, dmg])
        
        if skill_res.id == "skill_stealth":
            stealth_remaining_grids = 5
            visual_sprite.modulate.a = 0.5
            
        emit_signal("action_performed", "Used " + skill_res.display_name)


func calculate_damage(target: Node, multiplier: float, element: String) -> float:
    var base_power = strength if element == "Physical" else intelligence
    var raw_damage = float(base_power) * multiplier
    # Perbaikan: Fungsi get() pada Node hanya menerima 1 argumen.
    var target_resists = float(target.get("resistance")) if target.get("resistance") != null else 0.0
    var damage = raw_damage - target_resists
    return max(1.0, damage)


func take_damage(amount: float, element: String = "Physical"):
    stats.take_damage(amount, element)


# --- INITIALIZATION (Detail Utuh) ---

func initialize_player(save_data: Dictionary, class_res: CharacterClass):
    print("[CombatEntity] Inisialisasi pemain: %s (%s)" % [save_data.get("name", "Unknown"), class_res.display_name])
    entity_id = save_data.get("id", "unknown")
    entity_name = save_data.get("name", "Unnamed")
    primary_role = class_res.display_name
    
    stats.initialize_player_stats(save_data, class_res)
    
    # TODO: Load learned skills dari save data (perlu convert ID string ke Resource)
    active_skills.clear()
    for skill_res in class_res.innate_skills:
        if skill_res is SkillData: active_skills.append(skill_res)
    
    if primary_role in ["Swordman", "Paladin", "Porter"]: is_heavy_unit = true
    _finalize_initialization()


func initialize_monster(data_res: MonsterData, instance_id: String):
    print("[CombatEntity] Inisialisasi monster: %s" % data_res.display_name)
    entity_id = instance_id
    entity_name = data_res.display_name
    monster_data = data_res
    primary_role = "Monster"
    
    stats.initialize_monster_stats(data_res)
    
    aggro_radius = float(data_res.detection_range_grids * 32)
    active_skills.clear()
    for skill_res in data_res.skills:
        if skill_res is SkillData: active_skills.append(skill_res)
    
    _finalize_initialization()


func _finalize_initialization():
    _setup_visuals()
    emit_signal("hp_changed", stats.current_hp, stats.max_hp)
    print("[%s] Inisialisasi Selesai. HP: %d/%d, AGI: %d" % [entity_name, stats.current_hp, stats.max_hp, stats.agility])


func _setup_visuals(custom_icon: String = ""):
    visuals._setup_visuals(custom_icon)


# --- NAVIGASI DAN PENCARIAN (Detail Utuh) ---

func approach_nearest_enemy(stealth: bool = false):
    var target = find_nearest_enemy(stealth)
    if target == null: return
        
    var target_pos = target.grid_position
    var diff = target_pos - grid_position
    var dist = abs(diff.x) + abs(diff.y)
    
    if dist <= 1: return
        
    var move_dirs = []
    if abs(diff.x) >= abs(diff.y):
        move_dirs.append(Vector2i(sign(diff.x), 0))
        move_dirs.append(Vector2i(0, sign(diff.y) if diff.y != 0 else 1))
        move_dirs.append(Vector2i(0, -sign(diff.y) if diff.y != 0 else -1))
    else:
        move_dirs.append(Vector2i(0, sign(diff.y)))
        move_dirs.append(Vector2i(sign(diff.x) if diff.x != 0 else 1, 0))
        move_dirs.append(Vector2i(-sign(diff.x) if diff.x != 0 else -1, 0))
    
    var target_grid = Vector2i(-1, -1)
    for dir in move_dirs:
        var check_grid = grid_position + dir
        if _combat_manager and not _combat_manager.is_grid_occupied(check_grid):
            if check_grid.x >= 0 and check_grid.x < 20 and check_grid.y >= 0 and check_grid.y < 20:
                target_grid = check_grid
                break
    
    if target_grid != Vector2i(-1, -1):
        if _combat_manager and _combat_manager.request_movement(self, target_grid):
            var old_pos = grid_position
            grid_position = target_grid
            print("[%s] bergerak ke %s" % [entity_name, str(target_grid)])
            visuals.visualize_step_movement(target_grid)


func find_nearest_enemy(prefer_farthest: bool = false):
    if _combat_manager == null: return null
    var enemies = _combat_manager.enemy_force if self in _combat_manager.player_party else _combat_manager.player_party
    var result = null
    var extreme_dist = -1 if prefer_farthest else 99999
    for e in enemies:
        if not is_instance_valid(e) or e.stats.current_hp <= 0: continue
        if e.is_stealth_active() and self not in _combat_manager.player_party: continue
        var d = (e.grid_position - grid_position).abs()
        var dist = d.x + d.y
        if (prefer_farthest and dist > extreme_dist) or (not prefer_farthest and dist < extreme_dist):
            extreme_dist = dist
            result = e
    return result


func _perform_flee_movement():
    var target = find_nearest_enemy()
    if target == null: return
    var diff = grid_position - target.grid_position
    var escape_dir = Vector2i(sign(diff.x) if diff.x != 0 else 1, sign(diff.y) if diff.y != 0 else 1)
    var target_grid = grid_position + escape_dir
    if _combat_manager and _combat_manager.request_movement(self, target_grid):
        var old_pos = grid_position
        grid_position = target_grid
        print("[%s] melarikan diri ke %s" % [entity_name, str(target_grid)])
        visuals.visualize_step_movement(target_grid)


func _find_any_enemy_in_range(radius: int) -> CombatEntity:
    if _combat_manager == null: return null
    var enemies = _combat_manager.enemy_force if self in _combat_manager.player_party else _combat_manager.player_party
    for e in enemies:
        if not is_instance_valid(e) or e.stats.current_hp <= 0: continue
        var diff = (e.grid_position - grid_position).abs()
        if (diff.x + diff.y) <= radius:
            return e
    return null


func has_trait(trait_name: String) -> bool:
    return trait_name in permanent_traits


func is_stealth_active() -> bool:
    return stealth_remaining_grids > 0
