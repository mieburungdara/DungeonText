extends Control

# -----------------------------------------------------------------------------
# TransitMap.gd (Fixed Cyclic Dependency with String Links)
# -----------------------------------------------------------------------------

@onready var location_label: Label = $LocationLabel
@onready var directions_container: VBoxContainer = $DirectionsContainer
@onready var open_world_map_button: Button = $OpenWorldMapButton
@onready var stop_button: Button = $StopButton
@onready var grinding_button: Button = $GrindingButton
@onready var grind_panel: Panel = $GrindPanel
@onready var monster_list_container: VBoxContainer = $GrindPanel/MonsterList
@onready var btn_close_grind: Button = $GrindPanel/BtnCloseGrind
@onready var player_sprite: Sprite2D = $PlayerSprite
@onready var enemy_layer: Node2D = $EnemyLayer
@onready var portals: Node2D = $Portals

const EntityBaseScene = preload("res://src/scenes/EntityBase.tscn")

var current_location: LocationData
var active_tween: Tween
var active_monsters: Array = []


func _ready():
    print("[TransitMap] Scene Ready (Safe Link Mode).")
    open_world_map_button.pressed.connect(_on_open_world_map_button_pressed)
    stop_button.pressed.connect(_on_stop_button_pressed)
    grinding_button.pressed.connect(_on_grinding_button_pressed)
    btn_close_grind.pressed.connect(func(): grind_panel.visible = false)

    _load_current_location()
    _setup_player_visual()


func _process(_delta):
    if active_tween and active_tween.is_running():
        _check_monster_collisions()


func _check_monster_collisions():
    for monster in active_monsters:
        if is_instance_valid(monster):
            var dist = player_sprite.position.distance_to(monster.position)
            if dist < 32.0:
                _on_monster_contact(monster)
                break


func _on_monster_contact(monster):
    if active_tween:
        active_tween.kill()
    _start_combat(monster.entity_id)


func _setup_player_visual():
    var char_id = ""
    if PartyManager.character_ids.size() > 0:
        char_id = PartyManager.character_ids[0]

    var texture: Texture2D
    if char_id != "":
        var char_data = DataLoader.load_character_data(char_id)
        var class_id = char_data.get("class_id", "class_novice")
        var class_res = DataLoader.load_character_class(class_id)

        if class_res and class_res.icon:
            texture = class_res.icon
        else:
            texture = AssetManager.get_sprite_texture("icon_" + class_id.replace("class_", ""))

    player_sprite.texture = texture
    player_sprite.z_index = 100
    _position_player()


func _position_player():
    var dir = WorldManager.last_direction_entered
    match dir:
        "north":
            player_sprite.position = portals.get_node("PortalSouth").position
        "south":
            player_sprite.position = portals.get_node("PortalNorth").position
        "east":
            player_sprite.position = portals.get_node("PortalWest").position
        "west":
            player_sprite.position = portals.get_node("PortalEast").position
        _:
            player_sprite.position = portals.get_node("SpawnCenter").position


func _load_current_location():
    var location_id = WorldManager.current_map_id
    if location_id == "" or location_id == null:
        location_id = "loc_village_start"
        WorldManager.current_map_id = location_id

    print("[TransitMap] Loading location: " + location_id)
    current_location = DataLoader.load_location(location_id)

    if not current_location:
        location_label.text = "ERROR: Resource Lokasi tidak ditemukan!"
        return

    location_label.text = "Anda berada di: %s (%s)" % [current_location.display_name, current_location.type]
    _populate_directions()
    _spawn_initial_monsters()


func _spawn_initial_monsters():
    for m in active_monsters:
        if is_instance_valid(m):
            m.queue_free()
    active_monsters.clear()

    var points = current_location.spawn_points
    var pool = current_location.monster_pool

    if points.is_empty() or pool.is_empty():
        return

    var rng = RandomNumberGenerator.new()
    rng.randomize()
    var count = min(rng.randi_range(5, 10), points.size())
    var available_points = points.duplicate()
    available_points.shuffle()

    for i in range(count):
        var pos = available_points.pop_back()
        var m_res = pool[rng.randi() % pool.size()]
        _spawn_monster_node(m_res, pos)


func _spawn_monster_node(m_res: MonsterData, pos: Vector2):
    var monster_node = EntityBaseScene.instantiate()
    enemy_layer.add_child(monster_node)
    monster_node.position = pos

    monster_node.initialize_monster(m_res, m_res.id)
    monster_node.is_in_map_mode = true
    monster_node.spawn_origin = pos
    monster_node.player_node = player_sprite

    active_monsters.append(monster_node)


func _populate_directions():
    for child in directions_container.get_children():
        child.queue_free()

    # Cek 4 arah mata angin di Resource (Sekarang berupa String ID)
    _create_dir_button("north", current_location.connected_north)
    _create_dir_button("south", current_location.connected_south)
    _create_dir_button("east", current_location.connected_east)
    _create_dir_button("west", current_location.connected_west)


func _create_dir_button(direction: String, target_id: String):
    if target_id == "" or target_id == null:
        return

    # Load data lokasi tujuan untuk mendapatkan nama tampilannya
    var target_res = DataLoader.load_location(target_id)
    if target_res:
        var btn = Button.new()
        btn.text = "Pergi ke %s: %s" % [direction.capitalize(), target_res.display_name]
        btn.pressed.connect(_on_direction_button_pressed.bind(target_id, direction))
        directions_container.add_child(btn)


func _on_direction_button_pressed(next_id: String, dir: String):
    var portal_name = "Portal" + dir.capitalize()
    var target = portals.get_node_or_null(portal_name)
    if target:
        move_to_target(target.position, func(): _initiate_transition(next_id, dir))


func _on_grinding_button_pressed():
    grind_panel.visible = true
    _populate_monster_list()


func _populate_monster_list():
    for child in monster_list_container.get_children():
        child.queue_free()
    for m in active_monsters:
        if is_instance_valid(m):
            var btn = Button.new()
            btn.text = "Buru " + m.entity_name
            btn.pressed.connect(_on_hunt_monster_pressed.bind(m))
            monster_list_container.add_child(btn)


func _on_hunt_monster_pressed(monster):
    grind_panel.visible = false
    move_to_target(monster.position, func(): _start_combat(monster.entity_id))


func move_to_target(pos: Vector2, on_complete: Callable):
    if active_tween:
        active_tween.kill()
    stop_button.visible = true
    directions_container.visible = false
    grinding_button.visible = false

    active_tween = create_tween()
    var dur = player_sprite.position.distance_to(pos) / 200.0
    active_tween.tween_property(player_sprite, "position", pos, dur)
    active_tween.finished.connect(
        func():
            stop_button.visible = false
            directions_container.visible = true
            grinding_button.visible = true
            on_complete.call()
    )


func _on_stop_button_pressed():
    if active_tween:
        active_tween.kill()
    stop_button.visible = false
    directions_container.visible = true
    grinding_button.visible = true


func _initiate_transition(next_id: String, dir: String):
    WorldManager.current_map_id = next_id
    WorldManager.last_direction_entered = dir
    _load_current_location()
    _setup_player_visual()


func _start_combat(monster_id: String):
    WorldManager.active_encounter_id = monster_id
    get_tree().change_scene_to_file("res://src/scenes/LoadingScreen.tscn")


func _on_open_world_map_button_pressed():
    get_tree().change_scene_to_file("res://src/scenes/WorldMap.tscn")
