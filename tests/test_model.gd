extends SceneTree

const Model = preload("res://scripts/model.gd")
var checks := 0
var failures := 0

func assert_true(value: bool, name: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error("FAIL: " + name)

func _initialize() -> void:
	var m = Model.new()
	assert_true(m.phase == "title", "starts at title")
	m.start()
	assert_true(m.phase == "tutorial", "tutorial first")
	m.adjust_aperture(9)
	m.adjust_exposure(-9)
	assert_true(m.aperture == 3 and m.exposure == 1, "setting bounds")
	m.adjust_aperture(-1)
	m.adjust_exposure(1)
	m.begin_sky()
	assert_true(m.phase == "play" and m.sky == 0, "begins first sky")
	var sample = m.evaluate(0, 2, 2)
	assert_true(sample.score >= 0 and sample.score <= 100, "bounded quality")
	for sky in range(3):
		var possible := false
		for aperture in range(1, 4):
			for exposure in range(1, 5):
				var result = m.evaluate(sky, aperture, exposure)
				assert_true(result.score >= 0 and result.score <= 100, "all configurations bounded")
				if result.score >= 70:
					possible = true
		assert_true(possible, "all skies solvable")
	var first = m.shoot()
	assert_true(m.shots == 1 and m.album.size() == 1 and first.has("score"), "capture records photo")
	m.shoot()
	m.shoot()
	assert_true(m.shots == 3 and not m.can_shoot(), "three shot cap")
	m.next_sky()
	assert_true(m.sky == 1 and m.shots == 0, "advance resets shots")
	m.shoot(); m.shoot(); m.shoot(); m.next_sky()
	m.shoot(); m.shoot(); m.shoot(); m.next_sky()
	assert_true(m.phase == "success" or m.phase == "failure", "finite outcome")
	var winner = Model.new()
	winner.start(); winner.begin_sky()
	for index in range(3):
		var best_score := -1
		var best_a := 1
		var best_e := 1
		for a in range(1, 4):
			for e in range(1, 5):
				var score = int(winner.evaluate(index, a, e).score)
				if score > best_score:
					best_score = score; best_a = a; best_e = e
		winner.aperture = best_a; winner.exposure = best_e
		winner.shoot(); winner.next_sky()
	assert_true(winner.phase == "success" and winner.best_score >= 210, "three qualifying skies win")
	var loser = Model.new()
	loser.start(); loser.begin_sky()
	for index in range(3):
		loser.aperture = 1; loser.exposure = 1
		loser.shoot(); loser.shoot(); loser.shoot(); loser.next_sky()
	assert_true(loser.phase == "failure", "exhausted poor shots lose")
	m.restart()
	assert_true(m.phase == "title" and m.album.is_empty(), "restart fresh")
	var path := "user://test_exposure_save.json"
	m.best_score = 211
	assert_true(m.save_to(path), "save succeeds")
	var loaded = Model.new()
	assert_true(loaded.load_from(path) and loaded.best_score == 211, "best score roundtrip")
	var resume = Model.new()
	resume.start(); resume.begin_sky(); resume.shoot(); resume.save_to(path)
	var resumed = Model.new()
	resumed.load_from(path)
	assert_true(resumed.phase == "play" and resumed.sky == 0 and resumed.shots == 1 and resumed.album.size() == 1, "active run restored")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var broken = Model.new()
	assert_true(not broken.load_from("user://does_not_exist_exposure.json"), "missing save tolerated")
	print("PASS %d model assertions" % checks if failures == 0 else "FAIL %d of %d model assertions" % [failures, checks])
	quit(0 if failures == 0 else 1)
