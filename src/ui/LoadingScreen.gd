extends Control

# -----------------------------------------------------------------------------
# LoadingScreen.gd
# Mengelola visualisasi pemuatan data pertempuran dan transisi otomatis.
# -----------------------------------------------------------------------------

@onready var status_label: Label = $StatusLabel

func _ready():
	print("[LoadingScreen] Initializing battle preparation...")
	status_label.text = "Mempersiapkan Pertempuran..."
	
	# Mulai proses pemuatan di balik layar
	_process_battle_load()

func _process_battle_load():
	# Mensimulasikan pemuatan data (Pre-fetch data JSON jika perlu)
	# Mengingat performa Godot 4 sangat cepat, kita beri jeda minimal 1.5 detik 
	# agar pemain bisa merasakan transisi yang atmosferik.
	
	var timer = get_tree().create_timer(1.5)
	await timer.timeout
	
	status_label.text = "Mengatur Formasi Pasukan..."
	
	timer = get_tree().create_timer(0.5)
	await timer.timeout
	
	status_label.text = "Memulai Pertempuran!"
	
	timer = get_tree().create_timer(0.3)
	await timer.timeout
	
	# Pindah ke scene CombatGrid yang sesungguhnya
	# Logika inisialisasi dilakukan oleh CombatScene.gd di scene tujuan
	get_tree().change_scene_to_file("res://src/scenes/CombatGrid.tscn")
	
	print("[LoadingScreen] Transition to CombatGrid complete.")