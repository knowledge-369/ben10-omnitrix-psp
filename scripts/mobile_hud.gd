extends CanvasLayer
## HUD tactil para Android, sem imagens externas e sem painel quadrado no Omnitrix.

signal pause_requested

var joy_value: Vector2 = Vector2.ZERO
var joy_pointer: int = -1
var joy_center: Vector2
var joy_radius: float = 88.0
var life: float = 100.0
var energy: float = 100.0
var alien_name: String = "QUATRO BRAÇOS"
var wave: int = 1
var alive_count: int = 10
var points: int = 0
var infinite: bool = false
var root_control: Control
var top_text: Label
var alien_text: Label
var omnitrix: Control
var btn_nodes: Array[Node2D] = []


func _ready() -> void:
	root_control = Control.new()
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_control)
	root_control.set_script(preload("res://scripts/omnitrix_draw.gd"))
	omnitrix = root_control
	joy_center = Vector2(155, 565)
	top_text = Label.new()
	top_text.add_theme_font_size_override("font_size", 23)
	top_text.add_theme_color_override("font_color", Color(0.42, 1.0, 0.49))
	top_text.position = Vector2(190, 25)
	root_control.add_child(top_text)
	alien_text = Label.new()
	alien_text.add_theme_font_size_override("font_size", 24)
	alien_text.add_theme_color_override("font_color", Color(0.50, 1.0, 0.56))
	alien_text.position = Vector2(26, 250)
	root_control.add_child(alien_text)
	_create_button("attack", "SOCAR", Vector2(1103, 556), Color(0.17, 0.75, 0.38))
	_create_button("special", "ESPECIAL", Vector2(1157, 418), Color(0.20, 0.82, 0.78))
	_create_button("jump", "PULAR", Vector2(961, 637), Color(0.40, 0.66, 0.99))
	_create_button("cycle", "ALIEN +", Vector2(997, 451), Color(0.42, 0.95, 0.49))
	_create_button("transform", "MUDAR", Vector2(830, 550), Color(0.42, 0.95, 0.49))
	var start := Button.new()
	start.text = "II"
	start.position = Vector2(1187, 15)
	start.size = Vector2(64, 44)
	start.pressed.connect(func(): pause_requested.emit())
	root_control.add_child(start)
	_update_layout()
	refresh()


func _circle_texture(col: Color) -> Texture2D:
	var sz := 116
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for iy in range(sz):
		for ix in range(sz):
			var d := Vector2(ix - sz / 2.0, iy - sz / 2.0).length()
			if d < 54.0:
				var cc := Color(col.r * 0.14, col.g * 0.20, col.b * 0.18, 0.65)
				if d > 48.0:
					cc = Color(col.r, col.g, col.b, 0.85)
				img.set_pixel(ix, iy, cc)
	return ImageTexture.create_from_image(img)


func _create_button(action: String, title: String, at: Vector2, color: Color) -> void:
	var touch := TouchScreenButton.new()
	touch.name = "Touch_" + action
	touch.texture_normal = _circle_texture(color)
	touch.texture_pressed = _circle_texture(Color.WHITE)
	touch.position = at - Vector2(58, 58)
	touch.action = action
	touch.passby_press = true
	add_child(touch)
	btn_nodes.append(touch)
	var caption := Label.new()
	caption.name = "Caption_" + action
	caption.text = title
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 14)
	caption.add_theme_color_override("font_color", Color(0.95, 1, 0.95))
	caption.size = Vector2(116, 30)
	caption.position = at - Vector2(58, 13)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_control.add_child(caption)


func _update_layout() -> void:
	var vsize := get_viewport().get_visible_rect().size
	var sx := vsize.x / 1280.0
	var sy := vsize.y / 720.0
	joy_center = Vector2(155 * sx, 565 * sy)
	joy_radius = 88.0 * min(sx, sy)
	for item in btn_nodes:
		var reference := {
			"Touch_attack": Vector2(1103, 556),
			"Touch_special": Vector2(1157, 418),
			"Touch_jump": Vector2(961, 637),
			"Touch_cycle": Vector2(997, 451),
			"Touch_transform": Vector2(830, 550)
		}
		var pos: Vector2 = reference.get(item.name, Vector2(1100, 600))
		item.position = Vector2(pos.x * sx, pos.y * sy) - Vector2(58, 58)
		var caption := root_control.get_node_or_null("Caption_" + item.name.trim_prefix("Touch_")) as Label
		if caption:
			caption.position = item.position + Vector2(0, 45)
	var start := root_control.get_node_or_null("@Button@1") as Button
	if start:
		start.position = Vector2(vsize.x - 93, 15)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and joy_pointer < 0:
			if event.position.x < get_viewport().get_visible_rect().size.x * .37 and event.position.y > get_viewport().get_visible_rect().size.y * .42:
				joy_pointer = event.index
				joy_value = (event.position - joy_center).limit_length(joy_radius) / joy_radius
				root_control.queue_redraw()
		elif not event.pressed and event.index == joy_pointer:
			joy_pointer = -1
			joy_value = Vector2.ZERO
			root_control.queue_redraw()
	elif event is InputEventScreenDrag and event.index == joy_pointer:
		joy_value = (event.position - joy_center).limit_length(joy_radius) / joy_radius
		root_control.queue_redraw()


func refresh() -> void:
	if top_text:
		top_text.text = "BEN 10       ONDA %d/3       INIMIGOS %d/10       PONTOS %d" % [wave, alive_count, points]
	if alien_text:
		alien_text.text = alien_name
	if omnitrix:
		omnitrix.set("life", life)
		omnitrix.set("energy", energy)
		omnitrix.set("infinite", infinite)
		omnitrix.set("joy_center", joy_center)
		omnitrix.set("joy_value", joy_value)
		omnitrix.set("joy_radius", joy_radius)
		omnitrix.queue_redraw()

