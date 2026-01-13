extends Node

# -----------------------------------------------------------------------------
# AssetManager.gd
# Menggunakan GradientTexture2D untuk placeholder yang lebih andal.
# -----------------------------------------------------------------------------

const SPRITE_DIR = "res://assets/sprites/"

var _texture_cache: Dictionary = {}
var _placeholder_texture: Texture2D


func _ready():
    print("[AssetManager] Ready. Pre-generating placeholder...")
    _create_robust_placeholder()


func get_sprite_texture(icon_id: String) -> Texture2D:
    print("[AssetManager] Requesting texture for: '%s'" % icon_id)

    if icon_id == null or icon_id.strip_edges() == "":
        print("[AssetManager] Icon ID empty. Returning placeholder.")
        return get_placeholder()

    if _texture_cache.has(icon_id):
        return _texture_cache[icon_id]

    var file_path = SPRITE_DIR + icon_id + ".png"
    if FileAccess.file_exists(file_path):
        var texture = load(file_path)
        if texture:
            print("[AssetManager] Loaded texture from file: " + file_path)
            _texture_cache[icon_id] = texture
            return texture
    else:
        print("[AssetManager] File not found: " + file_path)

    # Jangan spam log, cukup return placeholder
    print("[AssetManager] Texture not found. Returning placeholder.")
    return get_placeholder()


const PLACEHOLDER_PATH = "res://assets/sprites/placeholder.png"

func get_placeholder() -> Texture2D:
    #if _placeholder_texture:
    #    return _placeholder_texture
    
    # 1. Coba load dari file fisik (Prioritas Utama)
    if FileAccess.file_exists(PLACEHOLDER_PATH):
        var tex = load(PLACEHOLDER_PATH)
        if tex:
            _placeholder_texture = tex
            # print("[AssetManager] Placeholder loaded from: " + PLACEHOLDER_PATH)
            return _placeholder_texture
            
    # 2. Jika file tidak ada, buat secara prosedural (Cadangan Darurat)
    print("[AssetManager] Warning: Placeholder file missing. Generating dynamically...")
    _create_robust_placeholder()
    return _placeholder_texture

func _create_robust_placeholder():
    # Gunakan GradientTexture2D untuk membuat kotak solid warna Magenta
    var gradient = Gradient.new()
    gradient.set_color(0, Color.MAGENTA)
    gradient.set_color(1, Color.MAGENTA)

    var texture = GradientTexture2D.new()
    texture.gradient = gradient
    texture.width = 32
    texture.height = 32
    texture.fill = GradientTexture2D.FILL_SQUARE

    _placeholder_texture = texture
    print("[AssetManager] Placeholder (GradientTexture2D) created successfully.")
