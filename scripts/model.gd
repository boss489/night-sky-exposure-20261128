extends RefCounted

const SKIES := [
	{"name":"고요한 남색", "glow":0, "shake":1, "target":6, "caption":"도시 불빛이 닿지 않는 첫 밤"},
	{"name":"도시의 금빛", "glow":2, "shake":0, "target":8, "caption":"지평선의 밝은 불빛을 피해"},
	{"name":"바람 부는 새벽", "glow":1, "shake":2, "target":7, "caption":"흔들리는 바람 속 마지막 프레임"}
]
const PASS_SCORE := 70
var phase := "title"
var sky := 0
var shots := 0
var aperture := 2
var exposure := 2
var album: Array = []
var best_score := 0
var completed := 0

func start() -> void:
	phase = "tutorial"
	sky = 0
	shots = 0
	album.clear()
	aperture = 2
	exposure = 2

func begin_sky() -> void:
	if phase == "tutorial":
		phase = "play"

func adjust_aperture(delta: int) -> void:
	aperture = clampi(aperture + delta, 1, 3)

func adjust_exposure(delta: int) -> void:
	exposure = clampi(exposure + delta, 1, 4)

func evaluate(index: int, a: int, e: int) -> Dictionary:
	var setting: Dictionary = SKIES[index]
	var light := a * e + int(setting.glow)
	var noise := maxi(0, a + int(setting.glow) - 2)
	var trails := maxi(0, e + int(setting.shake) - 3)
	var score := clampi(100 - absi(light - int(setting.target)) * 9 - noise * 8 - trails * 11, 0, 100)
	return {"score":score, "signal":light, "noise":noise, "trails":trails, "aperture":a, "exposure":e, "sky":index}

func can_shoot() -> bool:
	return phase == "play" and shots < 3

func shoot() -> Dictionary:
	if not can_shoot():
		return {}
	shots += 1
	var photo := evaluate(sky, aperture, exposure)
	photo["shot"] = shots
	album.append(photo)
	return photo

func sky_best(index: int) -> int:
	var best := 0
	for photo in album:
		if int(photo.sky) == index:
			best = maxi(best, int(photo.score))
	return best

func total() -> int:
	var result := 0
	for index in range(3):
		result += sky_best(index)
	return result

func can_advance() -> bool:
	return phase == "play" and shots > 0 and (shots == 3 or sky_best(sky) >= PASS_SCORE)

func next_sky() -> void:
	if not can_advance():
		return
	if sky == 2:
		phase = "success" if sky_best(0) >= PASS_SCORE and sky_best(1) >= PASS_SCORE and sky_best(2) >= PASS_SCORE else "failure"
		completed = maxi(completed, 3 if phase == "success" else sky)
		best_score = maxi(best_score, total())
		return
	completed = maxi(completed, sky + 1)
	sky += 1
	shots = 0
	aperture = 2
	exposure = 2

func restart() -> void:
	phase = "title"
	sky = 0
	shots = 0
	album.clear()
	aperture = 2
	exposure = 2

func save_to(path: String = "user://night_sky_save.json") -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"best_score": best_score, "completed": completed, "phase": phase, "sky": sky, "shots": shots, "aperture": aperture, "exposure": exposure, "album": album}))
	return true

func load_from(path: String = "user://night_sky_save.json") -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	best_score = maxi(0, int(parsed.get("best_score", 0)))
	completed = clampi(int(parsed.get("completed", 0)), 0, 3)
	var saved_phase := str(parsed.get("phase", "title"))
	if saved_phase in ["title", "tutorial", "play", "success", "failure"]:
		phase = saved_phase
	sky = clampi(int(parsed.get("sky", 0)), 0, 2)
	shots = clampi(int(parsed.get("shots", 0)), 0, 3)
	aperture = clampi(int(parsed.get("aperture", 2)), 1, 3)
	exposure = clampi(int(parsed.get("exposure", 2)), 1, 4)
	var saved_album = parsed.get("album", [])
	if typeof(saved_album) == TYPE_ARRAY:
		album.clear()
		for entry in saved_album:
			if typeof(entry) == TYPE_DICTIONARY and entry.has("score") and entry.has("sky"):
				album.append(entry)
	return true
