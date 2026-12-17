extends Node2D
## Wires the level, player, camera, HUD and post-processing together.

@onready var world: LevelBuilder = $World
@onready var player: Player = $Player
@onready var camera: Camera2D = $Camera
@onready var hud: Control = $HUDLayer/HUD
@onready var post_fx: CanvasLayer = $PostFX


func _ready() -> void:
	world.build(player, camera, hud)
	camera.call("setup", player, world.LEVEL_END_X)
	hud.call("setup", player, world, post_fx)
	player.won.connect(_on_player_won)
	player.respawned.connect(_on_player_respawned)
	hud.connect("restart_requested", _restart)
	hud.connect("menu_requested", _go_menu)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		_restart()
	elif Input.is_action_just_pressed("back"):
		_go_menu()
	elif player != null and player.finished and Input.is_action_just_pressed("jump"):
		_restart()


func _on_player_won() -> void:
	if post_fx != null and post_fx.has_method("flash"):
		post_fx.call("flash", 0.9, Color(1.0, 0.95, 0.75, 1.0), 1.8)


func _on_player_respawned() -> void:
	if camera != null and camera.has_method("snap"):
		camera.call("snap")


func _restart() -> void:
	SoundManager.play(&"vault", 0.9, -6.0)
	get_tree().reload_current_scene()


func _go_menu() -> void:
	SoundManager.play(&"vault", 0.7, -6.0)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
