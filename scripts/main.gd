extends Control

const Model = preload("res://scripts/model.gd")
const SkyArt = preload("res://scripts/sky_art.gd")
const KOREAN = preload("res://assets/NanumGothic-Regular.ttf")
const INK := Color("0b1930")
const CYAN := Color("8ee4dd")
const GOLD := Color("ffd18b")
const CORAL := Color("ff9d90")
var model = Model.new()
var body: VBoxContainer
var art: Control
var muted := false
var audio: AudioStreamPlayer
var tutorial_a := false
var tutorial_e := false
var last_photo: Dictionary = {}
var save_path := "user://night_sky_save.json"

func _ready() -> void:
	model.load_from(save_path)
	if model.phase == "play" and not model.album.is_empty() and int(model.album[-1].sky) == model.sky:
		last_photo = model.album[-1]
	get_viewport().size_changed.connect(_layout)
	audio = AudioStreamPlayer.new()
	add_child(audio)
	_layout()

func _layout(width_override: float = -1.0) -> void:
	var available_width := width_override if width_override > 0 else get_viewport_rect().size.x
	for child in get_children():
		if child != audio:
			child.queue_free()
	var backdrop := ColorRect.new()
	backdrop.color = Color("071326")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.custom_minimum_size.x = available_width
	scroll.add_child(center)
	body = VBoxContainer.new()
	body.custom_minimum_size.x = minf(608.0, maxf(292.0, available_width - 28.0))
	body.add_theme_constant_override("separation", 11)
	center.add_child(body)
	var top := HBoxContainer.new()
	body.add_child(top)
	var brand := label("LUMEN / 03", 13, CYAN)
	brand.autowrap_mode = TextServer.AUTOWRAP_OFF
	brand.custom_minimum_size.x = 150
	brand.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	top.add_child(brand)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var mute := button("소리 켜기" if muted else "소리 끄기", false)
	mute.custom_minimum_size = Vector2(94, 37)
	mute.size_flags_horizontal = Control.SIZE_SHRINK_END
	mute.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mute.pressed.connect(func(): muted = not muted; _layout())
	top.add_child(mute)
	if model.phase == "title":
		_render_title()
	elif model.phase == "tutorial":
		_render_tutorial()
	elif model.phase == "play":
		_render_play()
	else:
		_render_end()
	var foot := label("가상의 빛·흔들림 점수 모델입니다 · 실제 천체 촬영 지침이 아닙니다", 12, Color("829aaf"))
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(foot)

func label(text: String, font_size: int = 18, tint: Color = Color.WHITE) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_override("font", KOREAN)
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", tint)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node

func button(text: String, primary := false) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size = Vector2(0, 50)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.add_theme_font_override("font", KOREAN)
	node.add_theme_font_size_override("font_size", 17)
	var normal := StyleBoxFlat.new()
	normal.bg_color = GOLD if primary else Color("213b55")
	normal.border_color = Color("ffe0a6") if primary else Color("456079")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(12)
	var hover := normal.duplicate()
	hover.bg_color = Color("e9b86f") if primary else Color("335771")
	node.add_theme_stylebox_override("normal", normal)
	node.add_theme_stylebox_override("hover", hover)
	node.add_theme_stylebox_override("pressed", hover)
	node.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	node.add_theme_color_override("font_color", INK if primary else Color("eef8fa"))
	node.add_theme_color_override("font_hover_color", INK if primary else Color.WHITE)
	return node

func heading(text: String, detail: String) -> void:
	body.add_child(label(text, 29, GOLD))
	body.add_child(label(detail, 15, Color("afc4d4")))

func draw_art(photo: Dictionary = {}) -> void:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("142842")
	style.set_corner_radius_all(16)
	style.set_content_margin_all(5)
	panel.add_theme_stylebox_override("panel", style)
	body.add_child(panel)
	art = SkyArt.new()
	art.font = KOREAN
	art.sky_index = model.sky
	art.aperture = model.aperture
	art.exposure = model.exposure
	art.photo = photo
	art.custom_minimum_size.y = 215 if get_viewport_rect().size.x < 480 else 295
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(art)

func _render_title() -> void:
	heading("밤하늘 노출실", "세 번의 밤, 아홉 번의 셔터. 별자리를 사진으로 남기세요.")
	draw_art()
	body.add_child(label("01 / 조리개로 빛을 모으고   02 / 노출로 시간을 늘리고   03 / 번짐을 피하세요", 15, CYAN))
	body.add_child(label("각 하늘에서 70점 이상 사진을 한 장씩. 하늘당 촬영 기회는 최대 3회.", 15))
	var start_btn := button("관측 시작  →", true)
	start_btn.pressed.connect(func(): model.start(); model.save_to(save_path); _layout())
	body.add_child(start_btn)
	body.add_child(label("최고 기록  %03d / 300" % model.best_score, 15, GOLD))

func _render_tutorial() -> void:
	heading("관측 노트 · 연습", "아래 버튼으로 조리개와 노출을 각각 한 번 바꿔 보세요.")
	draw_art()
	body.add_child(label("조리개  1–3: 빛을 늘리지만 잡음도 늘어납니다.     노출  1–4: 더 모으지만 별이 길어집니다.", 15, CYAN))
	_settings()
	var ready := button("세 밤 촬영 시작  →" if tutorial_a and tutorial_e else "조리개와 노출을 조절해 주세요", true)
	ready.disabled = not (tutorial_a and tutorial_e)
	ready.pressed.connect(func(): model.begin_sky(); model.save_to(save_path); _layout())
	body.add_child(ready)

func _settings() -> void:
	var row_a := HBoxContainer.new()
	body.add_child(row_a)
	var a_caption := label("조리개  %d / 3" % model.aperture, 16, GOLD)
	a_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	a_caption.custom_minimum_size.x = 118
	row_a.add_child(a_caption)
	var flexible := Control.new()
	flexible.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_a.add_child(flexible)
	var less_a := button("−", false)
	less_a.custom_minimum_size.x = 55
	less_a.size_flags_horizontal = Control.SIZE_SHRINK_END
	less_a.pressed.connect(func(): _change_a(-1))
	row_a.add_child(less_a)
	var more_a := button("+", false)
	more_a.custom_minimum_size.x = 55
	more_a.size_flags_horizontal = Control.SIZE_SHRINK_END
	more_a.pressed.connect(func(): _change_a(1))
	row_a.add_child(more_a)
	var row_e := HBoxContainer.new()
	body.add_child(row_e)
	var e_caption := label("노출  %d / 4" % model.exposure, 16, CYAN)
	e_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	e_caption.custom_minimum_size.x = 118
	row_e.add_child(e_caption)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_e.add_child(gap)
	var less_e := button("−", false)
	less_e.custom_minimum_size.x = 55
	less_e.size_flags_horizontal = Control.SIZE_SHRINK_END
	less_e.pressed.connect(func(): _change_e(-1))
	row_e.add_child(less_e)
	var more_e := button("+", false)
	more_e.custom_minimum_size.x = 55
	more_e.size_flags_horizontal = Control.SIZE_SHRINK_END
	more_e.pressed.connect(func(): _change_e(1))
	row_e.add_child(more_e)

func _change_a(delta: int) -> void:
	model.adjust_aperture(delta)
	model.save_to(save_path)
	tutorial_a = true
	last_photo = {}
	_click_sound(false)
	_layout()

func _change_e(delta: int) -> void:
	model.adjust_exposure(delta)
	model.save_to(save_path)
	tutorial_e = true
	last_photo = {}
	_click_sound(false)
	_layout()

func _render_play() -> void:
	var scene: Dictionary = Model.SKIES[model.sky]
	heading("%02d  %s" % [model.sky + 1, scene.name], "%s  ·  촬영 %d / 3" % [scene.caption, model.shots])
	draw_art(last_photo)
	var reading := model.evaluate(model.sky, model.aperture, model.exposure)
	body.add_child(label("미리보기   빛 %d  /  잡음 %d  /  별 궤적 %d" % [reading.signal, reading.noise, reading.trails], 16, CYAN))
	_settings()
	var shutter := button("◎   사진 찍기  [Enter]" if model.can_shoot() else "필름을 모두 사용했습니다", true)
	shutter.disabled = not model.can_shoot()
	shutter.pressed.connect(_capture)
	body.add_child(shutter)
	if not last_photo.is_empty():
		var pass_text := "별자리 포착!" if int(last_photo.score) >= 70 else "빛을 다시 맞춰 보세요"
		body.add_child(label("FILM %d  ·  %s  ·  %d점" % [last_photo.shot, pass_text, last_photo.score], 18, GOLD if int(last_photo.score) >= 70 else CORAL))
		body.add_child(label("결과  빛 %d / 잡음 %d / 궤적 %d" % [last_photo.signal, last_photo.noise, last_photo.trails], 14))
	if model.can_advance():
		var advance := button("최종 앨범 보기  →" if model.sky == 2 else "다음 하늘로  →")
		advance.pressed.connect(func(): model.next_sky(); last_photo = {}; model.save_to(save_path); _layout())
		body.add_child(advance)
	body.add_child(label("앨범  %s  |  최고 기록 %03d" % [_album_summary(), model.best_score], 13, Color("9cb8c5")))

func _album_summary() -> String:
	return "%02d  ·  %02d  ·  %02d" % [model.sky_best(0), model.sky_best(1), model.sky_best(2)]

func _capture() -> void:
	last_photo = model.shoot()
	if last_photo.is_empty():
		return
	model.save_to(save_path)
	_click_sound(true)
	_layout()
	var tween := create_tween()
	art.modulate = Color("fff8df")
	tween.tween_property(art, "modulate", Color.WHITE, 0.45)

func _render_end() -> void:
	var won: bool = model.phase == "success"
	heading("별자리 앨범 완성" if won else "필름이 다했어요", "세 하늘의 가장 좋은 사진을 모았습니다.")
	draw_art(model.album[-1] if not model.album.is_empty() else {})
	for index in range(3):
		var score := model.sky_best(index)
		body.add_child(label("%02d   %s   %03d점   %s" % [index + 1, Model.SKIES[index].name, score, "★" if score >= 70 else "·"], 17, GOLD if score >= 70 else CORAL))
	body.add_child(label("총점 %03d / 300      최고 기록 %03d / 300" % [model.total(), model.best_score], 19, CYAN))
	body.add_child(label("모든 하늘에서 70점 이상이면 성공합니다." if not won else "오늘 밤의 빛을 모두 담았습니다.", 15))
	var retry := button("다시 관측하기  ↺", true)
	retry.pressed.connect(func(): model.restart(); model.save_to(save_path); tutorial_a = false; tutorial_e = false; last_photo = {}; _layout())
	body.add_child(retry)

func _click_sound(shutter: bool) -> void:
	if muted:
		return
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var frames := 5000 if shutter else 1500
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var env := pow(1.0 - float(i) / frames, 2.0)
		var wave := sin(float(i) * (0.26 if shutter else 0.52)) * 0.65 + sin(float(i) * 0.51) * 0.25
		var sample := clampi(int(wave * env * 7500), -32767, 32767)
		bytes.encode_s16(i * 2, sample)
	stream.data = bytes
	audio.stream = stream
	audio.play()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	if model.phase == "tutorial" or model.phase == "play":
		match event.keycode:
			KEY_LEFT: _change_a(-1)
			KEY_RIGHT: _change_a(1)
			KEY_UP: _change_e(1)
			KEY_DOWN: _change_e(-1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if model.phase == "play": _capture()
			KEY_N:
				if model.can_advance(): model.next_sky(); last_photo = {}; model.save_to(save_path); _layout()
