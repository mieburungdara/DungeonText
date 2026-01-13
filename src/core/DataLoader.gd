extends Node

# -----------------------------------------------------------------------------
# DataLoader.gd
# Bertugas memuat Resource (.tres) dan JSON (Legacy) untuk konten game.
# -----------------------------------------------------------------------------

const RESOURCE_DIR = "res://src/resources/"
const DATA_DIR = "res://data/"

# Cache
var _resource_cache: Dictionary = {}
var _json_cache: Dictionary = {}


func _ready():
    print("[DataLoader] System Ready.")


# --- RESOURCE LOADING (.tres) ---


func _load_resource(path: String) -> Resource:
    if _resource_cache.has(path):
        return _resource_cache[path]
    if ResourceLoader.exists(path):
        var res = load(path)
        if res:
            _resource_cache[path] = res
            return res
    push_error("[DataLoader] Resource not found: " + path)
    return null


func load_character_class(class_id: String) -> CharacterClass:
    var path = RESOURCE_DIR + "classes/" + class_id + ".tres"
    return _load_resource(path) as CharacterClass


func load_skill(skill_id: String) -> SkillData:
    var path = RESOURCE_DIR + "skills/" + skill_id + ".tres"
    return _load_resource(path) as SkillData


func load_monster(monster_id: String) -> MonsterData:
    var path = RESOURCE_DIR + "monsters/" + monster_id + ".tres"
    return _load_resource(path) as MonsterData


func load_location(location_id: String) -> LocationData:
    var filename = location_id
    if not filename.begins_with("loc_"):
        filename = "loc_" + filename

    var path = RESOURCE_DIR + "locations/" + filename + ".tres"
    return _load_resource(path) as LocationData


func load_item(item_id: String) -> ItemData:
    var path = RESOURCE_DIR + "items/" + item_id + ".tres"
    return _load_resource(path) as ItemData


# --- JSON LOADING (LEGACY / DATA) ---
func load_json_file(file_path: String) -> Variant:
    if _json_cache.has(file_path):
        return _json_cache[file_path]

    if not FileAccess.file_exists(file_path):
        push_error("DataLoader: File not found at " + file_path)
        return null

    var file = FileAccess.open(file_path, FileAccess.READ)
    var json = JSON.new()
    var error = json.parse(file.get_as_text())

    if error == OK:
        _json_cache[file_path] = json.data
        return json.data
    return null


func load_character_data(char_id: String) -> Dictionary:
    var all_chars = load_json_file(DATA_DIR + "characters.json")
    if all_chars and "characters" in all_chars:
        for c in all_chars["characters"]:
            if c["id"] == char_id:
                return c
    return {}


func load_class_data(class_id: String) -> Dictionary:
    var filename = class_id.replace("class_", "") + ".json"
    return load_json_file(DATA_DIR + "classes/" + filename)


func load_skill_data(skill_id: String) -> Dictionary:
    var filename = skill_id.replace("skill_", "") + ".json"
    return load_json_file(DATA_DIR + "skills/" + filename)


func load_monster_data(type_folder: String, monster_id: String) -> Dictionary:
    # Coba cari di folder spesifik dulu, lalu fallback ke pencarian umum
    var filename = monster_id.replace("monster_", "").replace("boss_", "") + ".json"
    var path = DATA_DIR + "monsters/" + type_folder + "/" + filename

    if FileAccess.file_exists(path):
        return load_json_file(path)

    # Fallback search
    for folder in ["goblin", "beast", "undead"]:
        var p = DATA_DIR + "monsters/" + folder + "/" + filename
        if FileAccess.file_exists(p):
            return load_json_file(p)

    return {}


func load_location_data(location_id: String) -> Dictionary:
    var filename = location_id.replace("loc_", "") + ".json"
    if "city_" in location_id and "_prime" in location_id:
        filename = location_id.split("city_")[1].split("_prime")[0]
        filename = "city_" + filename + ".json"

    return load_json_file(DATA_DIR + "world/locations/" + filename)


func load_kingdom_data(kingdom_id: String) -> Dictionary:
    var filename = kingdom_id.replace("kingdom_", "") + ".json"
    return load_json_file(DATA_DIR + "world/kingdoms/" + filename)
