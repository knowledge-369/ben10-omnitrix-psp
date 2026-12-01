extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://main.tscn") as PackedScene
	assert(scene != null)
	var game := scene.instantiate()
	get_root().add_child(game)
	await process_frame
	assert(game.hero != null)
	assert(game.current_form == 0)
	game._on_play()
	assert(game.enemies.size() == 10)
	assert(game.wave == 1)
	for idx in [1, 2, 3, 4, 0]:
		game.next_form = idx
		game._transform()
		assert(game.current_form == idx)
		assert(game.active_model != null)
	game.next_form = 1
	game._transform()
	game._do_attack()
	game._do_special()
	print("TESTE GODOT OK: 5 modelos, 10 inimigos, transformacao e combate")
	quit(0)
