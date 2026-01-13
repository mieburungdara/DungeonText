extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_args()
	var target := ""

	for a in args:
		if a.begins_with("res://") and a.ends_with(".gd"):
			target = a

	if target == "":
		push_error("No target .gd file found")
		quit(1)
		return

	print("Checking:", target)

	var script := load(target)
	if script == null:
		# parse / type error sudah dicetak Godot
		quit(1)
		return

	# ❌ HAPUS SEMUA INI:
	# can_instantiate()
	# instantiate()
	# _enter_tree / _ready

	print("OK:", target)
	quit(0)
