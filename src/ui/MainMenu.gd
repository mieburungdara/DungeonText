extends Control

# -----------------------------------------------------------------------------
# MainMenu.gd - DENGAN AUTOLOAD
# Mengelola transisi ke World Map atau Transit Map setelah load/new game.
# -----------------------------------------------------------------------------

@onready var btn_continue: Button = $VBoxContainer/BtnContinue
@onready var btn_new_game: Button = $VBoxContainer/BtnNewGame
@onready var btn_exit: Button = $VBoxContainer/BtnExit
@onready var label_status: Label = $LabelStatus
@onready var background_texture: TextureRect = $BackgroundTexture

const BG_IMAGE_PATH = "res://assets/main_menu_bg.png"
const STARTING_LOCATION_ID = "loc_village_start" # Lokasi awal game


func _ready():
    # Hubungkan Signal
    btn_continue.pressed.connect(_on_btn_continue_pressed)
    btn_new_game.pressed.connect(_on_btn_new_game_pressed)
    btn_exit.pressed.connect(_on_btn_exit_pressed)

    _load_background()
    _update_ui_state()


func _load_background():
    if FileAccess.file_exists(BG_IMAGE_PATH):
        background_texture.texture = load(BG_IMAGE_PATH)
        print("[MainMenu] Loaded custom background.")
    else:
        # Jika tidak ada gambar, biarkan ColorRect default terlihat
        print("[MainMenu] Custom background not found. Using default color.")


func _update_ui_state():
    if SaveManager.has_save_file():
        btn_continue.disabled = false
        label_status.text = "Save Data Found. Ready to continue."
    else:
        btn_continue.disabled = true
        label_status.text = "No Save Data. Start a New Game."


func _on_btn_continue_pressed():
    if SaveManager.load_game():
        WorldManager.current_map_id = SaveManager.current_game_data.get("world", {}).get(
            "current_map_id", STARTING_LOCATION_ID
        )
        WorldManager.play_time_hours = SaveManager.current_game_data.get("world", {}).get(
            "play_time_hours", 0
        )
        WorldManager.weather = SaveManager.current_game_data.get("world", {}).get(
            "weather", "Clear"
        )

        print("[MainMenu] Continuing Game from: " + WorldManager.current_map_id)
        get_tree().change_scene_to_file("res://src/scenes/TransitMap.tscn")
    else:
        label_status.text = "Load Failed! Save file might be corrupted."


func _on_btn_new_game_pressed():
    if SaveManager.has_save_file():
        print("[MainMenu] Overwriting existing save...")

    SaveManager.create_new_game()
    WorldManager.current_map_id = STARTING_LOCATION_ID  # Pastikan WorldManager tahu lokasi awal
    WorldManager.play_time_hours = 0
    WorldManager.weather = "Clear"

    print("[MainMenu] Starting New Game at: " + WorldManager.current_map_id)
    get_tree().change_scene_to_file("res://src/scenes/TransitMap.tscn")


func _on_btn_exit_pressed():
    get_tree().quit()
