extends Node

# -----------------------------------------------------------------------------
# CombatManager.gd
# -----------------------------------------------------------------------------

const EntityBaseScene = preload("res://src/scenes/EntityBase.tscn")

var player_party: Array = []
var enemy_force: Array = []
var grid_size: Vector2i = Vector2i(20, 20)
var grid_occupancy: Dictionary = {}
var entity_container: Node2D

func initialize_combat(party_ids: Array, monster_group_id: String):
    print("CombatManager: Initializing combat (Resource-based)...")
    spawn_player_party(party_ids)
    spawn_enemy_wave(monster_group_id)

func spawn_player_party(ids: Array):
    var spawn_x = 0
    var spawn_y = 0
    
    if not DataLoader: return

    for char_id in ids:
        # 1. Load Data Save (JSON)
        var char_data = DataLoader.load_character_data(char_id)
        if char_data.is_empty(): continue
            
        # 2. Load Class Resource (.tres)
        var class_id = char_data.get("class_id", "class_novice")
        var class_res = DataLoader.load_character_class(class_id)
        if not class_res:
            print("CombatManager: Failed to load class resource: " + class_id)
            continue
        
        # 3. Instantiate & Initialize
        var entity = EntityBaseScene.instantiate()
        entity.name = char_data.get("name", "Hero").replace(" ", "_")
        
        if entity_container:
            entity_container.add_child(entity)
        else:
            add_child(entity)
            
        # Panggil fungsi inisialisasi baru
        entity.initialize_player(char_data, class_res)
        entity._combat_manager = self
        
        place_entity_on_grid(entity, Vector2i(spawn_x, spawn_y))
        player_party.append(entity)
        
        spawn_y += 1
        if spawn_y >= grid_size.y:
            spawn_y = 0
            spawn_x += 1

func spawn_enemy_wave(monster_id: String):
    # Load Resource Monster Utama
    var main_monster_res = DataLoader.load_monster(monster_id)
    if not main_monster_res: return
    
    var rng = RandomNumberGenerator.new()
    rng.randomize()
    
    # Logika Jumlah (berdasarkan rarity Resource)
    var count = 1
    if main_monster_res.rarity == "Boss":
        count = rng.randi_range(10, 20)
    else:
        # Simple scaling based on strength
        var level = main_monster_res.strength / 2
        count = rng.randi_range(1, clamp(level + 2, 5, 12))
    
    print("CombatManager: Spawning %d enemies (Base: %s)" % [count, main_monster_res.display_name])
    
    var spawn_x = 10
    var spawn_y = 0
    
    for i in range(count):
        # Logika Varian (Resource yang berbeda)
        var target_res = main_monster_res
        # TODO: Implementasi logika varian jika punya resource lain
        
        var entity = EntityBaseScene.instantiate()
        entity.name = target_res.display_name.replace(" ", "_") + "_" + str(i)
        
        if entity_container:
            entity_container.add_child(entity)
        else:
            add_child(entity)
            
        entity.initialize_monster(target_res, monster_id + "_" + str(i))
        entity._combat_manager = self
        
        place_entity_on_grid(entity, Vector2i(spawn_x, spawn_y))
        enemy_force.append(entity)
        
        spawn_y += 1
        if spawn_y >= grid_size.y:
            spawn_y = 0
            spawn_x -= 1

func place_entity_on_grid(entity, pos: Vector2i):
    if is_grid_occupied(pos):
        # Cari tempat kosong (simple search)
        pos = _find_empty_near(pos)
        if pos == Vector2i(-1, -1): return
        
    grid_occupancy[pos] = entity
    entity.grid_position = pos
    entity.position = Vector2(pos * 32)

func request_movement(entity, target_pos: Vector2i) -> bool:
    if is_grid_occupied(target_pos) or not is_valid_grid(target_pos):
        return false
    
    var old = entity.grid_position
    if grid_occupancy.get(old) == entity:
        grid_occupancy.erase(old)
    grid_occupancy[target_pos] = entity
    return true

func is_grid_occupied(pos: Vector2i) -> bool:
    return grid_occupancy.has(pos)

func remove_entity_from_grid(entity):
    var pos = entity.grid_position
    if grid_occupancy.get(pos) == entity:
        grid_occupancy.erase(pos)
        print("CombatManager: Grid %s cleared from %s" % [str(pos), entity.entity_name])

func is_valid_grid(pos: Vector2i) -> bool:    return pos.x >= 0 and pos.x < grid_size.x and pos.y >= 0 and pos.y < grid_size.y

func _find_empty_near(start_pos: Vector2i) -> Vector2i:
    # Spiral search sederhana
    for r in range(1, 4):
        for x in range(-r, r+1):
            for y in range(-r, r+1):
                var p = start_pos + Vector2i(x, y)
                if is_valid_grid(p) and not is_grid_occupied(p):
                    return p
    return Vector2i(-1, -1)
