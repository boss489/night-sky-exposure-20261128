extends Control

var sky_index := 0
var aperture := 2
var exposure := 2
var photo: Dictionary = {}
var motion := 0.0
var font: Font

func _process(delta: float) -> void:
	motion += delta
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 1 or h < 1:
		return
	var c_night := Color("0b1935")
	var c_cyan := Color("77e7df")
	var c_gold := Color("ffd28a")
	var c_coral := Color("ff9d90")
	draw_rect(Rect2(Vector2.ZERO, size), Color("132440"), true)
	for layer in range(24):
		var yy := float(layer) * h / 24.0
		var sky_col := c_night.lerp(Color("243d58") if sky_index != 1 else Color("554054"), float(layer) / 33.0)
		draw_rect(Rect2(0, yy, w, h / 24.0 + 1), sky_col, true)
	# Fine photographic grain and fixed star field, transformed by settings.
	var brightness := float(photo.get("signal", aperture * exposure + [0, 2, 1][sky_index]))
	var tails := int(photo.get("trails", maxi(0, exposure + [1, 0, 2][sky_index] - 3)))
	var noise := int(photo.get("noise", maxi(0, aperture + [0, 2, 1][sky_index] - 2)))
	for i in range(88):
		var xx := fposmod(float(i * 173 + i * i * 31), maxi(1.0, w - 32)) + 16
		var yy := fposmod(float(i * 91 + i * i * 17), maxi(1.0, h * 0.72 - 24)) + 12
		var alpha := clampf(0.16 + brightness * 0.045 + sin(motion * 1.8 + i) * 0.08, 0.12, 0.93)
		var dot_radius := 0.8 + float(i % 5 == 0) * 0.9
		draw_circle(Vector2(xx, yy), dot_radius, Color(0.75, 0.95, 1.0, alpha))
	for i in range(noise * 20):
		var xx := fposmod(float(i * 293 + i * i * 11), w)
		var yy := fposmod(float(i * 127 + i * i * 41), h * 0.78)
		draw_circle(Vector2(xx, yy), 0.5, Color(c_coral, 0.38))
	var points: Array[Vector2] = [Vector2(.16,.37), Vector2(.28,.21), Vector2(.40,.34), Vector2(.52,.16), Vector2(.62,.39), Vector2(.77,.24), Vector2(.85,.42)]
	for i in range(points.size() - 1):
		var p1 := Vector2(points[i].x * w, points[i].y * h)
		var p2 := Vector2(points[i + 1].x * w, points[i + 1].y * h)
		draw_line(p1, p2, Color(c_cyan, 0.15 + brightness * 0.038), 1.5, true)
	for i in range(points.size()):
		var pos := Vector2(points[i].x * w, points[i].y * h)
		var r := 2.5 + minf(brightness * 0.24, 3.5)
		draw_circle(pos, r * 2.5, Color(c_cyan, 0.08))
		if tails > 0:
			draw_line(pos, pos + Vector2(tails * 5.0, tails * 2.2), Color(c_coral, .5), 2.0, true)
		draw_circle(pos, r, c_gold)
		draw_circle(pos, r * 0.35, Color.WHITE)
	# Distant ridge and a hand-shaped telescope silhouette.
	var ridge := PackedVector2Array([Vector2(0,h*.81),Vector2(w*.17,h*.77),Vector2(w*.29,h*.82),Vector2(w*.48,h*.74),Vector2(w*.7,h*.82),Vector2(w*.84,h*.75),Vector2(w,h*.82),Vector2(w,h),Vector2(0,h)])
	draw_colored_polygon(ridge, Color("0b1729"))
	var ox := w * .15
	var oy := h * .90
	draw_line(Vector2(ox,oy), Vector2(ox+25,oy-58), Color("9ed8d7"), 4, true)
	draw_line(Vector2(ox+25,oy-58), Vector2(ox+48,oy-99), Color("a7c9d1"), 14, true)
	draw_line(Vector2(ox+48,oy-99), Vector2(ox+55,oy-103), c_gold, 5, true)
	draw_line(Vector2(ox+25,oy-58), Vector2(ox-3,oy-14), Color("536f80"), 3, true)
	draw_line(Vector2(ox+25,oy-58), Vector2(ox+55,oy-14), Color("536f80"), 3, true)
	draw_circle(Vector2(ox+25,oy-58), 5, c_gold)
	# Film-frame border and illuminated index marks.
	draw_rect(Rect2(8, 8, w-16, h-16), Color(c_gold, .38), false, 1.5)
	for side in [20.0, w - 24.0]:
		for i in range(4):
			draw_rect(Rect2(side, 22+i*17, 4, 8), Color(c_gold, .40), true)
	if not photo.is_empty() and font != null:
		var score := int(photo.get("score", 0))
		draw_rect(Rect2(w-101, h-51, 88, 35), Color("10273e"), true)
		draw_string(font, Vector2(w-91,h-26), "%02d / 100" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, c_gold if score >= 70 else c_coral)
