extends Control

# -----------------------------------------------------------------------------
# LoadingScreen.gd
# Mengelola visualisasi pemuatan data pertempuran.
# -----------------------------------------------------------------------------

@onready var status_label: Label = $StatusLabel

func _ready():
	print("[LoadingScreen] Initializing battle preparation...")
	status_label.text = "Mempersiapkan Pertempuran..."
	
	# TODO: Picu pemuatan data pertempuran di Phase 2
