extends Control

# -----------------------------------------------------------------------------
# CombatGrid.gd
# Menangani visualisasi grid pertempuran dan alat bantu debug.
# -----------------------------------------------------------------------------

@export var grid_size: Vector2i = Vector2i(20, 20)
@export var cell_size: int = 32
@export var grid_color: Color = Color(1, 1, 1, 0.1) # Putih transparan
@export var show_debug_coords: bool = false:
	set(value):
		show_debug_coords = value
		queue_redraw()
		_update_debug_labels()

var _coords_container: Control

func _ready():
	# Hubungkan tombol jika ada di parent
	var btn = get_node_or_null("../UI/DebugPanel/BtnToggleCoords")
	if btn:
		btn.pressed.connect(toggle_debug)
	
	# Container untuk menampung label koordinat agar mudah di-toggle
	_coords_container = Control.new()
	_coords_container.name = "CoordsContainer"
	add_child(_coords_container)
	
	_create_debug_labels()
	_update_debug_labels()

func _draw():
	# Menggambar garis horizontal
	for y in range(grid_size.y + 1):
		var start = Vector2(0, y * cell_size)
		var end = Vector2(grid_size.x * cell_size, y * cell_size)
		draw_line(start, end, grid_color, 1.0)
		
	# Menggambar garis vertikal
	for x in range(grid_size.x + 1):
		var start = Vector2(x * cell_size, 0)
		var end = Vector2(x * cell_size, grid_size.y * cell_size)
		draw_line(start, end, grid_color, 1.0)

func _create_debug_labels():
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var label = Label.new()
			label.text = "%d,%d" % [x, y]
			label.add_theme_font_size_override("font_size", 8)
			label.modulate = Color(1, 1, 1, 0.5)
			label.position = Vector2(x * cell_size + 2, y * cell_size + 2)
			label.name = "Label_%d_%d" % [x, y]
			_coords_container.add_child(label)

func _update_debug_labels():
	if _coords_container:
		_coords_container.visible = show_debug_coords

# Fungsi untuk dipanggil via tombol debug atau kode
func toggle_debug():
	show_debug_coords = !show_debug_coords
	print("[CombatGrid] Debug coordinates: ", show_debug_coords)
