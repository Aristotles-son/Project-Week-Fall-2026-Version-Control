extends Button


@export var hover_scale: Vector2 = Vector2(1.1, 1.1)
@export var animation_duration: float = 0.15

var active_tween: Tween

func _ready() -> void:
	# Center the pivot so scaling happens from the middle
	# Using call_deferred ensures the button's final size is calculated first
	_update_pivot.call_deferred()
	resized.connect(_update_pivot)
	
	# Connect hover signals
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _update_pivot() -> void:
	pivot_offset = size / 2.0

func _on_mouse_entered() -> void:
	_animate_scale(hover_scale)

func _on_mouse_exited() -> void:
	_animate_scale(Vector2.ONE)

func _animate_scale(target_scale: Vector2) -> void:
	# Kill any running tween to prevent conflicts if the mouse moves quickly
	if active_tween and active_tween.is_valid():
		active_tween.kill()
		
	active_tween = create_tween()
	active_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	active_tween.tween_property(self, "scale", target_scale, animation_duration)
