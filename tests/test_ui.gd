extends SceneTree

const SCENE = preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("run_checks")

func run_checks() -> void:
	var temp_path := "user://ui_smoke_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
	var root = SCENE.instantiate()
	root.save_path = temp_path
	get_root().add_child(root)
	await process_frame
	assert(root.model.phase == "title")
	assert(root.body.get_child_count() > 4)
	root.model.start(); root._layout()
	await process_frame
	assert(root.model.phase == "tutorial")
	root._change_a(1); root._change_e(1)
	root.model.begin_sky(); root._layout()
	await process_frame
	assert(root.model.phase == "play" and root.art != null)
	root._capture()
	await process_frame
	assert(root.model.shots == 1 and root.art.photo.size() > 0)
	root.model.restart(); root._layout()
	for phase in ["title", "tutorial", "play"]:
		if phase == "tutorial":
			root.model.start()
		if phase == "play":
			root.model.begin_sky()
		for width in [320, 1280]:
			root._layout(width)
			await process_frame
			var header: HBoxContainer = root.body.get_child(0)
			var brand: Label = header.get_child(0)
			var mute: Button = header.get_child(2)
			assert(root.body.custom_minimum_size.x <= width)
			assert(brand.get_line_count() == 1, "%s at %d: brand wraps into %d lines" % [phase, width, brand.get_line_count()])
			assert(mute.size.x <= 120 and mute.size.y <= 50, "%s at %d: mute is %s" % [phase, width, mute.size])
			assert(root.body.get_child(root.body.get_child_count() - 1).text.begins_with("가상의"))
	print("PASS UI title/tutorial/capture/restart/header 320+1280")
	root.queue_free()
	await create_timer(0.7).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
	quit(0)
