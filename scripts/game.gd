extends Node3D
## Port Android inicial: combate, ondas, personagens originais e controles touch.
## A versao PSP C nao e executada aqui; esta e uma implementacao Godot nova.

const MODELS := [
	"res://models/ben.glb",
	"res://models/quatro_bracos.glb",
	"res://models/diamante.glb",
	"res://models/fantasmatico.glb",
	"res://models/xlr8_animado.glb"
]
const NAMES := ["BEN 10", "QUATRO BRAÇOS", "DIAMANTE", "FANTASMÁTICO", "XLR8"]
const LIFE_MAX := 100.0
const ENEMY_LIFE := 150.0
const ARENA := 27.0
const MOBILE_HUD := preload("res://scripts/mobile_hud.gd")

var hero: CharacterBody3D
var model_anchor: Node3D
var active_model: Node3D
var active_animation: AnimationPlayer
var cam: Camera3D
var hud: CanvasLayer
var current_form: int = 0
var next_form: int = 1
var hp: float = LIFE_MAX
var omnitrix_energy: float = 100.0
var infinite_transform: bool = false
var ground_speed: float = 5.0
var last_attack: float = -100.0
var last_special: float = -100.0
var dash_timer: float = 0.0
var transform_flash: float = 0.0
var game_started: bool = false
var game_ended: bool = false
var pause_open: bool = false
var score: int = 0
var wave: int = 1
var enemies: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var holo_selected: int = 1
var effects: Array[Dictionary] = []
var game_ui: Control
var status_label: Label
var menu: PanelContainer
var title_button: Button
var infinite_button: Button
var spawn_delay: float = -1.0
var attack_pose_timer: float = 0.0


func _ready() -> void:
	_setup_actions()
	_build_level()
	_build_hero()
	_create_ui()
	_show_model(0)
	_open_main_menu()


func _setup_actions() -> void:
	for name in ["move_left", "move_right", "move_up", "move_down", "jump", "attack", "special", "cycle", "transform", "pause_game"]:
		if not InputMap.has_action(name):
			InputMap.add_action(name)
	var keys := {
		"move_left": KEY_A, "move_right": KEY_D,
		"move_up": KEY_W, "move_down": KEY_S,
		"jump": KEY_SPACE, "attack": KEY_J, "special": KEY_K,
		"cycle": KEY_Q, "transform": KEY_E, "pause_game": KEY_ESCAPE
	}
	for action in keys:
		var evt := InputEventKey.new()
		evt.physical_keycode = keys[action]
		InputMap.action_add_event(action, evt)


func _material(col: Color, rough: float = 0.75, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	mat.metallic = metallic
	return mat


func _box(parent: Node3D, at: Vector3, sz: Vector3, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var cube := BoxMesh.new()
	cube.size = sz
	m.mesh = cube
	m.material_override = _material(col)
	m.position = at
	parent.add_child(m)
	return m


func _sphere(parent: Node3D, at: Vector3, r: float, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = r
	sphere.height = r * 2.0
	sphere.radial_segments = 8
	sphere.rings = 4
	m.mesh = sphere
	m.material_override = _material(col)
	m.position = at
	parent.add_child(m)
	return m


func _build_level() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.026, 0.087, 0.12)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.57, 0.72, 0.71)
	environment.ambient_light_energy = .95
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58, -35, -8)
	sun.light_energy = 1.0
	sun.shadow_enabled = false
	add_child(sun)

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(ARENA * 2.0, ARENA * 2.0)
	floor_mesh.mesh = plane
	var grid_shader := Shader.new()
	grid_shader.code = "shader_type spatial; render_mode unshaded; void fragment(){vec2 v=UV*28.0; float k=mod(floor(v.x)+floor(v.y),2.0); float g=min(min(fract(v.x),1.0-fract(v.x)),min(fract(v.y),1.0-fract(v.y))); vec3 c=mix(vec3(0.045,0.17,0.17),vec3(0.08,0.24,0.23),k); c=mix(c,vec3(0.12,0.29,0.26),1.0-smoothstep(0.01,0.035,g)); ALBEDO=c;}"
	var gm := ShaderMaterial.new()
	gm.shader = grid_shader
	floor_mesh.material_override = gm
	add_child(floor_mesh)

	for x in [-ARENA, ARENA]:
		_box(self, Vector3(x, 2.7, 0), Vector3(0.7, 5.4, ARENA * 2.0), Color(0.045, 0.13, 0.17))
	for z in [-ARENA, ARENA]:
		_box(self, Vector3(0, 2.7, z), Vector3(ARENA * 2.0, 5.4, 0.7), Color(0.047, 0.13, 0.16))
	for x in [-22.0, 22.0]:
		for z in [-22.0, 22.0]:
			_box(self, Vector3(x, 2.5, z), Vector3(1.8, 5.0, 1.8), Color(0.07, 0.21, 0.22))
			_box(self, Vector3(x, 5.2, z), Vector3(2.3, .35, 2.3), Color(0.05, 0.89, 0.51))


func _build_hero() -> void:
	hero = CharacterBody3D.new()
	hero.name = "Ben10Personagem"
	hero.position = Vector3.ZERO
	add_child(hero)
	var hitbox := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .44
	capsule.height = 2.05
	hitbox.position.y = 1.05
	hitbox.shape = capsule
	hero.add_child(hitbox)
	model_anchor = Node3D.new()
	model_anchor.name = "ModeloVisivel"
	hero.add_child(model_anchor)
	cam = Camera3D.new()
	cam.current = true
	cam.fov = 66
	cam.position = Vector3(0, 3.5, 7.0)
	add_child(cam)


func _create_ui() -> void:
	hud = MOBILE_HUD.new()
	add_child(hud)
	hud.pause_requested.connect(_on_pause)
	game_ui = Control.new()
	game_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	layer.add_child(game_ui)
	menu = PanelContainer.new()
	menu.custom_minimum_size = Vector2(540, 305)
	menu.position = Vector2(360, 170)
	game_ui.add_child(menu)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	menu.add_child(v)
	var title := Label.new()
	title.text = "BEN 10 - OMNITRIX ARENA 3D"
	title.add_theme_font_size_override("font_size", 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "ANDROID | 10 INIMIGOS | 3 ONDAS"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(subtitle)
	title_button = Button.new()
	title_button.text = "JOGAR"
	title_button.custom_minimum_size = Vector2(350, 55)
	title_button.pressed.connect(_on_play)
	v.add_child(title_button)
	infinite_button = Button.new()
	infinite_button.text = "TRANSFORMAÇÃO INFINITA: DESLIGADA"
	infinite_button.pressed.connect(_toggle_infinite)
	v.add_child(infinite_button)
	var help := Label.new()
	help.text = "TELA: BOTÕES     PC: WASD, J, K, Q, E, ESPAÇO"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(help)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(0.90, .96, .7))
	status_label.position = Vector2(410, 645)
	status_label.text = ""
	game_ui.add_child(status_label)


func _open_main_menu() -> void:
	game_started = false
	game_ended = false
	menu.visible = true
	title_button.text = "JOGAR"
	_refresh_hud()


func _on_play() -> void:
	menu.visible = false
	if not game_started or game_ended:
		_reset_game()
	game_started = true
	pause_open = false


func _on_pause() -> void:
	if not game_started:
		return
	pause_open = not pause_open
	menu.visible = pause_open
	title_button.text = "CONTINUAR" if pause_open else "JOGAR"


func _toggle_infinite() -> void:
	infinite_transform = not infinite_transform
	infinite_button.text = "TRANSFORMAÇÃO INFINITA: LIGADA" if infinite_transform else "TRANSFORMAÇÃO INFINITA: DESLIGADA"
	_refresh_hud()


func _reset_game() -> void:
	for e in enemies:
		var n := e["node"] as Node3D
		if is_instance_valid(n):
			n.queue_free()
	enemies.clear()
	for p in projectiles:
		(p["node"] as Node3D).queue_free()
	projectiles.clear()
	hero.position = Vector3.ZERO
	hero.rotation = Vector3.ZERO
	hero.velocity = Vector3.ZERO
	hp = 100.0
	omnitrix_energy = 100.0
	wave = 1
	score = 0
	current_form = 0
	next_form = 1
	dash_timer = 0.0
	_show_model(0)
	_spawn_wave()
	_refresh_hud()


func _mesh_bounds(node: Node3D) -> AABB:
	var group: Array[MeshInstance3D] = []
	_collect_meshes(node, group)
	var got := false
	var bound := AABB()
	for mesh in group:
		var bb := node.global_transform.affine_inverse() * (mesh.global_transform * mesh.get_aabb())
		if not got:
			bound = bb
			got = true
		else:
			bound = bound.merge(bb)
	return bound


func _collect_meshes(node: Node, result: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		result.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child, result)


func _find_animation(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation(child)
		if found != null:
			return found
	return null


func _show_model(index: int) -> void:
	if is_instance_valid(active_model):
		active_model.queue_free()
	active_model = null
	active_animation = null
	var res := load(MODELS[index]) as PackedScene
	if res == null:
		push_warning("Modelo nao carregou: " + MODELS[index])
		return
	active_model = res.instantiate() as Node3D
	model_anchor.add_child(active_model)
	var box := _mesh_bounds(active_model)
	if box.size.y > .01:
		var target := 2.38 if index == 1 else 1.95
		var fit := target / box.size.y
		active_model.scale = Vector3.ONE * fit
		active_model.position = Vector3(-(box.position.x + box.size.x * .5) * fit, -box.position.y * fit, -(box.position.z + box.size.z * .5) * fit)
	active_animation = _find_animation(active_model)
	if active_animation:
		_play_motion("idle")
	_refresh_hud()


func _play_motion(kind: String) -> void:
	if active_animation == null:
		return
	var queries: Array[String] = []
	match kind:
		"run": queries = ["xl_corrida", "run_", "run", "walk"]
		"attack": queries = ["xl_soco", "combo_01", "light_01", "attack"]
		"special": queries = ["xl_supervelocidade", "special_"]
		"jump": queries = ["xl_salto", "jump_"]
		_: queries = ["xl_idle", "idle_"]
	for query in queries:
		for name in active_animation.get_animation_list():
			if name.to_lower().contains(query):
				if active_animation.current_animation != name:
					active_animation.play(name, .14)
				return


func _spawn_wave() -> void:
	for n in range(10):
		var theta := TAU * float(n) / 10.0 + float(wave) * .28
		var spawn_at := Vector3(cos(theta) * (11.0 + n % 3 * 1.1), 0, sin(theta) * (11.0 + n % 3 * 1.1))
		_spawn_enemy(spawn_at, n)
	status_label.text = "ONDA %d - PREPARE-SE!" % wave
	_refresh_hud()


func _spawn_enemy(at: Vector3, idx: int) -> void:
	var node := Node3D.new()
	node.name = "DNAlien_%02d" % idx
	node.position = at
	add_child(node)
	var body_mat := Color(0.43, 0.32, 0.22)
	_box(node, Vector3(0, 1.2, 0), Vector3(.75, 1.25, .45), body_mat)
	_sphere(node, Vector3(0, 2.07, 0), .43, Color(0.36, .27, .19))
	var brain := Node3D.new()
	brain.name = "Cerebro"
	brain.position = Vector3(0, 2.42, 0)
	node.add_child(brain)
	_sphere(brain, Vector3.ZERO, .34, Color(.65, .33, .48))
	for x in [-.20, 0.0, .20]:
		_sphere(brain, Vector3(x, .16, -.03), .15, Color(.72, .41, .57))
	var left_arm := Node3D.new()
	left_arm.position = Vector3(-.51, 1.68, 0)
	node.add_child(left_arm)
	_box(left_arm, Vector3(-.18, -.42, 0), Vector3(.28, .91, .31), Color(.30, .20, .17))
	var right_arm := Node3D.new()
	right_arm.position = Vector3(.51, 1.68, 0)
	node.add_child(right_arm)
	_box(right_arm, Vector3(.18, -.42, 0), Vector3(.28, .91, .31), Color(.30, .20, .17))
	var left_leg := Node3D.new()
	left_leg.position = Vector3(-.24, .74, 0)
	node.add_child(left_leg)
	_box(left_leg, Vector3(0, -.37, 0), Vector3(.29, .74, .38), Color(.26, .20, .15))
	var right_leg := Node3D.new()
	right_leg.position = Vector3(.24, .74, 0)
	node.add_child(right_leg)
	_box(right_leg, Vector3(0, -.37, 0), Vector3(.29, .74, .38), Color(.26, .20, .15))
	enemies.append({"node": node, "health": ENEMY_LIFE, "phase": float(idx) * .72,
		"cool": 1.2 + float(idx % 4) * .35, "frozen": 0.0, "brain": brain,
		"loose": false, "arms": [left_arm, right_arm], "legs": [left_leg, right_leg]})


func _enemy_hit(idx: int, damage: float, impulse: float = 0.0) -> void:
	if idx < 0 or idx >= enemies.size():
		return
	var e := enemies[idx]
	e["health"] = float(e["health"]) - damage
	var node := e["node"] as Node3D
	if impulse > 0.0:
		var away := (node.global_position - hero.global_position).normalized()
		node.position += away * impulse
	if not bool(e["loose"]) and float(e["health"]) <= ENEMY_LIFE * .5:
		e["loose"] = true
		var brain := e["brain"] as Node3D
		var pop := create_tween()
		pop.tween_property(brain, "position:y", 3.10, .23)
		pop.tween_property(brain, "position:y", 2.20, .38)
	if float(e["health"]) <= 0:
		node.queue_free()
		enemies.remove_at(idx)
		score += 100
		if enemies.is_empty() and wave <= 3:
			spawn_delay = 2.5
	_refresh_hud()


func _do_attack() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_attack < .32:
		return
	last_attack = now
	attack_pose_timer = .42
	_play_motion("attack")
	var attack_damage := 26.0 if current_form == 1 else 19.0
	var forward := -hero.global_transform.basis.z
	for i in range(enemies.size() - 1, -1, -1):
		var pos := (enemies[i]["node"] as Node3D).global_position
		var to_enemy := pos - hero.global_position
		to_enemy.y = 0.0
		if to_enemy.length() < 2.65 and forward.dot(to_enemy.normalized()) > -.1:
			_enemy_hit(i, attack_damage, .35)


func _make_crystal(at: Vector3, height: float = 2.8) -> void:
	var mesh := MeshInstance3D.new()
	var shard := CylinderMesh.new()
	shard.top_radius = 0.0
	shard.bottom_radius = .45
	shard.height = height
	shard.radial_segments = 5
	mesh.mesh = shard
	mesh.material_override = _material(Color(.09, .74, .94, .91), .14, .21)
	mesh.position = at + Vector3(0, -height * .5, 0)
	add_child(mesh)
	var tween := create_tween()
	tween.tween_property(mesh, "position:y", height * .5, .23)
	tween.tween_interval(.43)
	tween.tween_property(mesh, "position:y", -height * .5, .32)
	tween.tween_callback(mesh.queue_free)


func _do_special() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_special < 1.6 or (omnitrix_energy < 20 and not infinite_transform):
		return
	last_special = now
	if not infinite_transform:
		omnitrix_energy -= 20
	_play_motion("special")
	match current_form:
		1:
			status_label.text = "QUATRO BRAÇOS: IMPACTO!"
			for i in range(enemies.size() - 1, -1, -1):
				if (enemies[i]["node"] as Node3D).position.distance_to(hero.position) < 7:
					_enemy_hit(i, 60.0, 3.5)
		2:
			status_label.text = "DIAMANTE: CRISTAIS PERFURANTES!"
			for i in range(enemies.size() - 1, -1, -1):
				var where := (enemies[i]["node"] as Node3D).global_position
				if where.distance_to(hero.global_position) < 12:
					_make_crystal(where)
					_enemy_hit(i, 160.0)
		3:
			status_label.text = "FANTASMÁTICO: INIMIGOS PARALISADOS!"
			for i in range(enemies.size()):
				if (enemies[i]["node"] as Node3D).position.distance_to(hero.position) < 10:
					enemies[i]["frozen"] = 40.0
		4:
			status_label.text = "XLR8: SUPERVELOCIDADE!"
			dash_timer = 3.1
		0:
			status_label.text = "BEN 10: GOLPE ESPECIAL!"
			for i in range(enemies.size() - 1, -1, -1):
				if (enemies[i]["node"] as Node3D).position.distance_to(hero.position) < 3.5:
					_enemy_hit(i, 30.0)
	_refresh_hud()


func _transform() -> void:
	if current_form == next_form:
		return
	if omnitrix_energy < 15.0 and not infinite_transform:
		status_label.text = "OMNITRIX SEM ENERGIA"
		return
	current_form = next_form
	hp = LIFE_MAX
	transform_flash = .55
	if not infinite_transform:
		omnitrix_energy = max(0.0, omnitrix_energy - 15.0)
	_show_model(current_form)
	status_label.text = "TRANSFORMAÇÃO: " + NAMES[current_form]


func _refresh_hud() -> void:
	if hud == null:
		return
	hud.set("life", hp)
	hud.set("energy", omnitrix_energy)
	hud.set("alien_name", NAMES[next_form])
	hud.set("wave", wave)
	hud.set("alive_count", enemies.size())
	hud.set("points", score)
	hud.set("infinite", infinite_transform)
	hud.refresh()


func _physics_process(delta: float) -> void:
	if not game_started or pause_open or game_ended:
		_update_camera(delta)
		return
	if Input.is_action_just_pressed("pause_game"):
		_on_pause()
		return
	if Input.is_action_just_pressed("cycle"):
		next_form += 1
		if next_form >= NAMES.size():
			next_form = 1
		_refresh_hud()
	if Input.is_action_just_pressed("transform"):
		_transform()
	if Input.is_action_just_pressed("attack"):
		_do_attack()
	if Input.is_action_just_pressed("special"):
		_do_special()
	if dash_timer > 0.0:
		dash_timer -= delta
	if attack_pose_timer > 0.0:
		attack_pose_timer -= delta
	if transform_flash > 0.0:
		transform_flash -= delta
	if not infinite_transform:
		omnitrix_energy = min(100.0, omnitrix_energy + delta * 1.25)
	var left := Input.get_axis("move_left", "move_right")
	var forward := Input.get_axis("move_up", "move_down")
	var direction := Vector2(left, forward)
	if hud:
		var analog: Vector2 = hud.get("joy_value")
		if analog.length() > .12:
			direction = analog
	if direction.length() > 1.0:
		direction = direction.normalized()
	var direction_3d := Vector3(direction.x, 0, direction.y)
	var speed: float = float([5.25, 4.35, 5.15, 4.8, 9.6][current_form])
	if dash_timer > 0:
		speed *= 2.2
	if direction_3d.length() > .1:
		hero.rotation.y = lerp_angle(hero.rotation.y, atan2(-direction_3d.x, -direction_3d.z), 1.0 - exp(-13.0 * delta))
	var motion: Vector3 = direction_3d * speed
	hero.velocity.x = move_toward(hero.velocity.x, motion.x, 25.0 * delta)
	hero.velocity.z = move_toward(hero.velocity.z, motion.z, 25.0 * delta)
	if hero.is_on_floor():
		if Input.is_action_just_pressed("jump"):
			hero.velocity.y = 7.5
			_play_motion("jump")
		else:
			hero.velocity.y = -0.2
	else:
		hero.velocity.y -= 21.0 * delta
	hero.move_and_slide()
	hero.position.x = clampf(hero.position.x, -ARENA + 2, ARENA - 2)
	hero.position.z = clampf(hero.position.z, -ARENA + 2, ARENA - 2)
	if current_form == 3:
		model_anchor.position.y = .27 + sin(Time.get_ticks_msec() / 310.0) * .12
	elif active_animation == null:
		model_anchor.position.y = sin(Time.get_ticks_msec() / 110.0) * .045 if direction.length() > .2 else 0.0
	else:
		model_anchor.position.y = 0.0
	if attack_pose_timer <= 0 and hero.is_on_floor():
		_play_motion("run" if direction.length() > .2 else "idle")
	_update_enemies(delta)
	_update_projectiles(delta)
	_update_camera(delta)
	if spawn_delay > 0:
		spawn_delay -= delta
		if spawn_delay <= 0:
			if wave < 3:
				wave += 1
				_spawn_wave()
			else:
				game_ended = true
				menu.visible = true
				title_button.text = "JOGAR NOVAMENTE"
				status_label.text = "VITÓRIA! TODAS AS ONDAS CONCLUÍDAS"
	_refresh_hud()


func _update_camera(delta: float) -> void:
	if cam == null or hero == null:
		return
	var behind := hero.global_transform.basis.z
	var camera_distance := 7.9 if current_form == 1 else 6.2
	var desired := hero.global_position + behind * camera_distance + Vector3.UP * 3.2
	cam.global_position = cam.global_position.lerp(desired, 1.0 - exp(-5.8 * delta))
	cam.look_at(hero.global_position + Vector3.UP * 1.22, Vector3.UP)


func _update_enemies(delta: float) -> void:
	var tick := Time.get_ticks_msec() / 1000.0
	for i in range(enemies.size()):
		var e := enemies[i]
		var node := e["node"] as Node3D
		var diff := hero.position - node.position
		diff.y = 0
		var dist := diff.length()
		if dist > .1:
			node.rotation.y = lerp_angle(node.rotation.y, atan2(-diff.x, -diff.z), delta * 7.0)
		e["frozen"] = maxf(0, float(e["frozen"]) - delta)
		if float(e["frozen"]) > 0:
			continue
		if dist > 1.65:
			node.position += diff.normalized() * delta * (2.0 + .2 * float(wave))
			var swing := sin(tick * 7.0 + float(e["phase"])) * .52
			(e["legs"][0] as Node3D).rotation.x = swing
			(e["legs"][1] as Node3D).rotation.x = -swing
			(e["arms"][0] as Node3D).rotation.x = -swing * .7
			(e["arms"][1] as Node3D).rotation.x = swing * .7
		else:
			e["cool"] = float(e["cool"]) - delta
			var punch := sin(tick * 13 + float(e["phase"])) * .85
			(e["arms"][0] as Node3D).rotation.x = punch
			(e["arms"][1] as Node3D).rotation.x = -punch
			if float(e["cool"]) <= 0:
				hp -= 7.0
				e["cool"] = 1.5
		if dist > 4 and dist < 11 and float(e["cool"]) <= .1 and (i % 3) == 0:
			_spit_brown(node.position + Vector3.UP * 1.7, hero.position + Vector3.UP)
			e["cool"] = 3.0
	if hp <= 0:
		hp = 0
		game_ended = true
		menu.visible = true
		title_button.text = "TENTAR NOVAMENTE"
		status_label.text = "BEN 10 FOI DERROTADO"


func _spit_brown(from: Vector3, to: Vector3) -> void:
	var orb := Node3D.new()
	orb.position = from
	add_child(orb)
	_sphere(orb, Vector3.ZERO, .20, Color(.45, .28, .10))
	projectiles.append({"node": orb, "vel": (to - from).normalized() * 10.0, "timer": 2.5})


func _update_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var p := projectiles[i]
		var orb := p["node"] as Node3D
		orb.position += (p["vel"] as Vector3) * delta
		p["timer"] = float(p["timer"]) - delta
		if orb.position.distance_to(hero.position + Vector3.UP) < .85:
			hp -= 6
			p["timer"] = 0
		if float(p["timer"]) <= 0:
			orb.queue_free()
			projectiles.remove_at(i)
