extends SceneTree

func _init():
	var args := OS.get_cmdline_args()
	var target := ""

	for arg in args:
		if arg is String and arg.begins_with("res://") and arg.ends_with(".gd"):
			target = arg
			break

	if target == "":
		printerr("No valid target .gd file found")
		quit(1)
		return

	var source := FileAccess.get_file_as_string(target)
	if source == "":
		printerr("Failed to read file: ", target)
		quit(2)
		return

	var gd := GDScript.new()
	gd.source_code = source

	var err := gd.reload()
	if err != OK:
		printerr("Parse error in ", target)
		quit(3)
		return

	# optional: runtime check
	var inst = gd.new()
	if inst == null:
		printerr("Failed to instantiate: ", target)
		quit(4)
		return

	quit(0)
