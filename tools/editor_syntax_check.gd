extends SceneTree

func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_args()

	if args.is_empty():
		push_error("No script path provided")
		quit(1)
		return

	var target: String = args[0]

	print("Checking:", target)

	var script: Script = load(target)
	if script == null:
		push_error("Failed to load script: " + target)
		quit(1)
		return

	print("OK:", target)
	quit(0)
