extends Node

# -----------------------------------------------------------------------------
# SaveManager.gd - AUTOLOAD
# Menangani sistem penyimpanan Satu Slot (Single Slot Hardcore).
# Terhubung ke GlobalSignals untuk auto-save.
# -----------------------------------------------------------------------------

const SAVE_FILE_PATH = "user://save_slot_01.json"
const SAVE_PASSWORD = "dungeon_text_hardcore"
const INITIAL_PLAYER_CHAR_ID = "char_001"

const DEFAULT_GAME_DATA = {
    "player": { "gold": 0, "gems": 0, "moral_stat": 0, "guild_ranking": "E" },
    "party": { "character_ids": [], "inventory": [] },
    "world": { "current_map_id": "loc_village_start", "play_time_hours": 0, "weather": "Clear" },
    "city": { "townhall_level": 1, "buildings": [] }
}

var current_game_data: Dictionary = {}


func _ready():
    print("[SaveManager] Autoload Ready.")
    if GlobalSignals:
        GlobalSignals.party_member_died.connect(auto_save_on_event)
        GlobalSignals.game_over.connect(delete_save_file)

    _load_or_create()


func _load_or_create():
    if has_save_file():
        load_game()
    else:
        create_new_game()


func has_save_file() -> bool:
    return FileAccess.file_exists(SAVE_FILE_PATH)


func create_new_game():
    print("[SaveManager] Creating New Game Data...")
    current_game_data = DEFAULT_GAME_DATA.duplicate(true)
    current_game_data["party"]["character_ids"].append(INITIAL_PLAYER_CHAR_ID)

    if PartyManager:
        PartyManager.character_ids = current_game_data["party"]["character_ids"]

    if WorldManager:
        WorldManager.current_map_id = current_game_data["world"]["current_map_id"]

    save_game()


func save_game():
    print("[SaveManager] Saving Game...")
    if PartyManager:
        current_game_data["party"]["character_ids"] = PartyManager.character_ids

    if WorldManager:
        current_game_data["world"]["current_map_id"] = WorldManager.current_map_id
        current_game_data["world"]["play_time_hours"] = WorldManager.play_time_hours

    var file = FileAccess.open_encrypted_with_pass(SAVE_FILE_PATH, FileAccess.WRITE, SAVE_PASSWORD)
    if file:
        var json_string = JSON.stringify(current_game_data)
        file.store_string(json_string)
        file.close()
        print("[SaveManager] Save successful.")
    else:
        push_error("[SaveManager] Error: Could not create save file.")


func load_game() -> bool:
    if not has_save_file():
        return false

    var file = FileAccess.open_encrypted_with_pass(SAVE_FILE_PATH, FileAccess.READ, SAVE_PASSWORD)
    if file:
        var content = file.get_as_text()
        var json = JSON.new()
        var error = json.parse(content)

        if error == OK:
            current_game_data = json.data

            if PartyManager:
                PartyManager.character_ids = current_game_data.get("party", {}).get("character_ids", [])

            if WorldManager:
                var world_data = current_game_data.get("world", {})
                WorldManager.current_map_id = world_data.get("current_map_id", "loc_village_start")
                WorldManager.play_time_hours = world_data.get("play_time_hours", 0)

            print("[SaveManager] Load successful and Global Managers synced.")
            return true
    return false


func delete_save_file():
    if has_save_file():
        var dir = DirAccess.open("user://")
        dir.remove(SAVE_FILE_PATH.replace("user://", ""))


func auto_save_on_event(character_id: String):
    print("[SaveManager] Auto-saving due to event: party member died (" + character_id + ")")
    save_game()
