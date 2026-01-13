extends Control

# -----------------------------------------------------------------------------
# WorldMap.gd
# Logika untuk menampilkan dan berinteraksi dengan peta dunia secara global.
# Dipanggil dari TransitMap saat pemain ingin melihat peta yang lebih besar.
# -----------------------------------------------------------------------------

@onready var location_container: VBoxContainer = $LocationContainer
@onready var world_map_label: Label = $WorldMapLabel
@onready var back_button: Button = $BackButton

# Prefab/template untuk tombol lokasi
var location_button_scene: PackedScene = preload("res://src/scenes/ui_elements/LocationButton.tscn")

func _ready():
    print("[WorldMap] Scene Ready. Populating world map regions...")
    back_button.pressed.connect(_on_back_button_pressed)
    
    _populate_world_regions()

func _populate_world_regions():
    # Hapus tombol lama jika ada
    for child in location_container.get_children():
        child.queue_free()

    # Contoh: Muat semua benua, lalu dari benua muat kerajaan, dst.
    # Untuk prototyping, kita tampilkan saja semua kingdom yang ada.
    world_map_label.text = "Peta Dunia: Benua Valoria"
    
    var kingdom_aethelgard_data = DataLoader.load_kingdom_data("kingdom_aethelgard")
    if not kingdom_aethelgard_data.is_empty():
        _create_region_button(kingdom_aethelgard_data)
        
    # TODO: Load data dari semua kingdom atau continental data.

func _create_region_button(region_data: Dictionary):
    if not location_button_scene:
        print("[WorldMap] Error: LocationButton scene not loaded.")
        return

    var button_instance = location_button_scene.instantiate()
    button_instance.get_node("Label").text = region_data.get("name", "Unknown Region")
    
    # Hubungkan sinyal `pressed` dengan fungsi navigasi
    button_instance.pressed.connect(_on_region_button_pressed.bind(region_data.get("id")))
    
    location_container.add_child(button_instance)
    print("  > Added world region button: " + region_data.get("name"))

func _on_region_button_pressed(region_id: String):
    print("[WorldMap] Selected region: " + region_id)
    # Untuk saat ini, kembali ke TransitMap, nanti bisa load detail region
    get_tree().change_scene_to_file("res://src/scenes/TransitMap.tscn")

func _on_back_button_pressed():
    print("[WorldMap] Going back to Transit Map.")
    get_tree().change_scene_to_file("res://src/scenes/TransitMap.tscn")
