extends Control

# -----------------------------------------------------------------------------
# TransitMap.gd
# Mengelola tampilan dan interaksi di dalam satu map transit (desa, hutan, dll.).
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

var current_location_data: Dictionary
var active_tween: Tween
var active_monsters: Array = []  # Menyimpan referensi monster yang ada di map


func _ready():
	print("[TransitMap] Scene Ready.")

	open_world_map_button.pressed.connect(_on_open_world_map_button_pressed)
	stop_button.pressed.connect(_on_stop_button_pressed)
	grinding_button.pressed.connect(_on_grinding_button_pressed)
	btn_close_grind.pressed.connect(func(): grind_panel.visible = false)

	_load_current_location()
	_setup_player_visual()


func _process(_delta):
	# MONITORING REAL-TIME POSISI KARAKTER
	# Mengecek kontak dengan monster saat sedang berjalan (Tween aktif)
	if active_tween and active_tween.is_running():
		_check_monster_collisions()


func _check_monster_collisions():
	for monster in active_monsters:
		# Asumsi ukuran grid adalah 32 piksel
		# Jarak kontak diatur pada 32 piksel (grid ke-1)
		var dist = player_sprite.position.distance_to(monster.position)
		if dist < 32.0:
			print("[TransitMap] AMBUSH! Monster caught up with player.")
			_on_monster_contact(monster)
			break


func _on_monster_contact(monster):
	# Hentikan pergerakan
	if active_tween:
		active_tween.kill()

	# Picu combat dengan monster tersebut menggunakan entity_id
	_start_combat(monster.entity_id)


func _setup_player_visual():
	var char_id = ""
	if PartyManager.character_ids.size() > 0:
		char_id = PartyManager.character_ids[0]

	var icon_id = ""
	if char_id != "":
		var char_data = DataLoader.load_character_data(char_id)
		var class_id = char_data.get("class_id", "class_novice")
		icon_id = "icon_" + class_id.replace("class_", "")

	player_sprite.texture = AssetManager.get_sprite_texture(icon_id)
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
	if location_id.is_empty():
		location_id = "loc_village_start"
		WorldManager.current_map_id = location_id

	current_location_data = DataLoader.load_location_data(location_id)

	if current_location_data.is_empty():
		location_label.text = "ERROR: Lokasi tidak ditemukan!"
		return

	location_label.text = (
		"Anda berada di: %s (%s)"
		% [current_location_data.get("name"), current_location_data.get("type")]
	)
	_populate_directions()

	# Simulasi spawn monster liar awal agar bisa diuji collisionnya
	_spawn_initial_monsters()


func _spawn_initial_monsters():
	# Bersihkan monster lama
	for m in active_monsters:
		if is_instance_valid(m):
			m.queue_free()
	active_monsters.clear()

	var spawn_data = current_location_data.get("spawn_data", {})
	var points = spawn_data.get("spawn_points", [])
	var pool = spawn_data.get("monster_pool", [])

	if points.is_empty() or pool.is_empty():
		print("[TransitMap] No spawn points or monster pool defined for this location.")
		return

	var rng = RandomNumberGenerator.new()
	rng.randomize()

	var count = rng.randi_range(5, 10)
	count = min(count, points.size())  # Jangan melebihi titik yang ada

	# Pilih titik spawn unik
	var available_points = points.duplicate()
	available_points.shuffle()

	for i in range(count):
		var p_data = available_points.pop_back()
		var m_id = pool[rng.randi() % pool.size()]

		_spawn_monster(m_id, Vector2(p_data.x, p_data.y))


func _spawn_monster(monster_id: String, pos: Vector2):
	# Asumsi folder 'goblin' untuk saat ini (Prototype)
	var m_data = DataLoader.load_monster_data("goblin", monster_id)
	if m_data.is_empty():
		return

	var monster_node = EntityBaseScene.instantiate()
	enemy_layer.add_child(monster_node)
	monster_node.position = pos

	# Mapping data monster ke struktur initialize CombatEntity
	var dummy_class_data = {
		"name": m_data.get("type", "Monster"), "base_stats": {}, "innate_skills": []
	}
	var dummy_char_data = {
		"id": monster_id,
		"name": m_data.get("name"),
		"allocated_stats": m_data.get("stats"),
		"traits": {"permanent": {}, "dynamic": {}},
		"learned_skills": m_data.get("skills", []),
		"icon_id": m_data.get("icon_id", "")
	}

	monster_node.initialize(dummy_char_data, dummy_class_data)
	active_monsters.append(monster_node)
	print("[TransitMap] Spawned %s at %s" % [m_data.get("name"), str(pos)])


func _populate_directions():
	for child in directions_container.get_children():
		child.queue_free()

	var connections = current_location_data.get("connected_locations", {})
	if connections.is_empty():
		var no_dirs_label = Label.new()
		no_dirs_label.text = "Tidak ada jalur lain dari sini."
		directions_container.add_child(no_dirs_label)
		return

	for direction in connections:
		var connected_loc_id = connections[direction]
		var connected_loc_data = DataLoader.load_location_data(connected_loc_id)

		if not connected_loc_data.is_empty():
			var button = Button.new()
			button.text = (
				"Pergi ke %s: %s" % [direction.capitalize(), connected_loc_data.get("name")]
			)
			button.pressed.connect(_on_direction_button_pressed.bind(connected_loc_id, direction))
			directions_container.add_child(button)


func _on_direction_button_pressed(next_location_id: String, direction: String):
	var portal_name = "Portal" + direction.capitalize()
	var target_node = portals.get_node_or_null(portal_name)

	if target_node:
		move_to_target(
			target_node.position, func(): _initiate_transition(next_location_id, direction)
		)


func _on_grinding_button_pressed():
	grind_panel.visible = true
	_populate_monster_list()


func _populate_monster_list():
	for child in monster_list_container.get_children():
		child.queue_free()

	if active_monsters.is_empty():
		var label = Label.new()
		label.text = "Tidak ada monster yang terlihat saat ini."
		monster_list_container.add_child(label)
		return

	for monster in active_monsters:
		if not is_instance_valid(monster):
			continue

		var btn = Button.new()
		btn.text = "Buru %s" % monster.entity_name
		btn.pressed.connect(_on_hunt_monster_pressed.bind(monster))
		monster_list_container.add_child(btn)


func _on_hunt_monster_pressed(monster: CombatEntity):
	grind_panel.visible = false
	if not is_instance_valid(monster):
		return

	print("[TransitMap] Hunting specific monster: " + monster.entity_name)

	# Berjalan menuju posisi monster tersebut
	move_to_target(monster.position, func(): _start_combat(monster.entity_id))


func move_to_target(target_pos: Vector2, on_complete: Callable):
	if active_tween:
		active_tween.kill()

	print("[TransitMap] Player walking to target...")
	stop_button.visible = true
	directions_container.visible = false
	grinding_button.visible = false

	active_tween = create_tween()
	var dist = player_sprite.position.distance_to(target_pos)
	var duration = dist / 200.0

	active_tween.tween_property(player_sprite, "position", target_pos, duration).set_trans(
		Tween.TRANS_LINEAR
	)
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
		print("[TransitMap] Movement STOPPED by player.")
		stop_button.visible = false
		directions_container.visible = true
		grinding_button.visible = true


func _initiate_transition(next_location_id: String, direction: String):
	print("[TransitMap] Transitioning to: " + next_location_id)

	# MEMBERSIHKAN MONSTER LAMA (Cleanup)
	for monster in active_monsters:
		if is_instance_valid(monster):
			monster.queue_free()
	active_monsters.clear()

	WorldManager.current_map_id = next_location_id
	WorldManager.last_direction_entered = direction
	WorldManager.advance_time(1)

	_load_current_location()
	_setup_player_visual()
	# Monster baru akan di-spawn otomatis di dalam _load_current_location -> _spawn_initial_monsters


func _start_combat(monster_id: String):
	print("[TransitMap] CONTACT! Starting Combat Scene...")
	# Simpan ID monster pemicu ke WorldManager
	WorldManager.active_encounter_id = monster_id

	# Transisi ke Loading Screen terlebih dahulu
	get_tree().change_scene_to_file("res://src/scenes/LoadingScreen.tscn")


func _on_open_world_map_button_pressed():
	get_tree().change_scene_to_file("res://src/scenes/WorldMap.tscn")
