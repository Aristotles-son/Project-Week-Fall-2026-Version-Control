extends CanvasLayer

var player

var heart_size: int = (PlayerStats.max_health/5)

const HEART_FULL = preload("res://Assets/Images/UI/Heart_Full.png")
const HEART_HALF = preload("res://Assets/Images/UI/Heart_Half.png")
const HEART_EMPTY = preload("res://Assets/Images/UI/Heart_Empty.png")
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var hearts_container: HBoxContainer = $Hearts
	
func set_player(p) -> void:
	player = p
	if player:
		player.health_changed.connect(_update_health)
		_update_health(player.health)
		
func _update_health(New_Health: int) -> void:
	var hearts = hearts_container.get_children()
	var max_hearts = len(hearts)
	var full_hearts = int(New_Health / heart_size)
	var half_hearts = 1 if(New_Health % heart_size) > 0 else 0
	var empty_hearts = max_hearts - (full_hearts + half_hearts)	
	
	# Update Full
	for i in full_hearts:
		hearts[i].texture = HEART_FULL
		
	# Update Half
	if half_hearts:
		hearts[full_hearts].texture = HEART_HALF
		
	# Update Empty
	for i in empty_hearts:
		hearts[len(hearts) - 1 - i].texture = HEART_EMPTY
func fade(to_alpha: float) -> void:
	
	var tween:= create_tween()
	tween.tween_property(fade_overlay, "modulate:a", to_alpha, 1.5)
	await tween.finished
	
