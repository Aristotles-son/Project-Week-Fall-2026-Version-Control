extends Node2D

@onready var hud: CanvasLayer = $HUD

var level: int = 1
var current_level_root = null
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_level_root = get_node("LevelRoot")

	_load_level(level)

#-----------------------#
#      Pause Menu       #
#-----------------------#

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		pass
func pause_menu() -> void:
	pass
	
#-----------------------#
#   Level Managament    #
#-----------------------#


func _load_level(level_number: int) -> void:
	if current_level_root:
		current_level_root.queue_free()
	# Change Level
	var level_path = "res://Scenes/Levels/level_%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	settup_level(current_level_root)

func settup_level(level_root: Node) -> void:
	# connect player
	var player = level_root.get_node("Player")
	$HUD.set_player(player)
	player.died.connect(_on_player_died)
	
	#connect exit
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)





#-----------------------#
#   Signal Handlers     #
#-----------------------#

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level += 1
		call_deferred("_load_level", level)
		
func _on_player_died() -> void:
	await get_tree().create_timer(1.0).timeout
	await hud.fade(1.0)
	level = 1
	PlayerStats.reset()
	_load_level(level)
	await hud.fade(0.0)
