extends Control

var life: float = 100.0
var energy: float = 100.0
var infinite: bool = false
var joy_center := Vector2(155, 565)
var joy_value := Vector2.ZERO
var joy_radius := 88.0


func _draw() -> void:
	var at := Vector2(94, 154)
	draw_circle(at, 79, Color(0.015, 0.07, 0.095, 0.82))
	draw_arc(at, 73, 0, TAU, 96, Color(0.65, 0.82, 0.87), 5, true)
	draw_arc(at, 64, -PI / 2, -PI / 2 + TAU * life / 100.0, 96, Color(0.96, 0.25, 0.29), 9, true)
	draw_arc(at, 51, -PI / 2, -PI / 2 + TAU * energy / 100.0, 96, Color(0.20, 0.99, 0.39), 7, true)
	draw_circle(at, 40, Color(0.025, 0.17, 0.16))
	var emblem := PackedVector2Array([
		at + Vector2(0, -36), at + Vector2(34, 0),
		at + Vector2(0, 36), at + Vector2(-34, 0)
	])
	draw_colored_polygon(emblem, Color(0.09, 0.82, 0.44))
	var center := PackedVector2Array([
		at + Vector2(0, -23), at + Vector2(21, 0),
		at + Vector2(0, 23), at + Vector2(-21, 0)
	])
	draw_colored_polygon(center, Color(0.018, 0.12, 0.13))
	if infinite:
		draw_arc(at, 45, 0, TAU, 96, Color(0.9, 1.0, 0.45), 2.0)
	# Analogico sem quadrado: circulo externo e ponto na posicao do dedo.
	draw_circle(joy_center, joy_radius, Color(0.04, 0.24, 0.26, 0.28))
	draw_arc(joy_center, joy_radius, 0, TAU, 72, Color(0.57, 0.98, 0.84, 0.52), 3, true)
	draw_circle(joy_center + joy_value * joy_radius * .68, 36, Color(0.26, 0.68, 0.56, 0.38))
	draw_arc(joy_center + joy_value * joy_radius * .68, 36, 0, TAU, 40, Color(0.70, 1.0, 0.9, 0.8), 3, true)
