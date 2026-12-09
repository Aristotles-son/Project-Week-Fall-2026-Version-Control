extends Area2D

@onready var heal_sound: AudioStreamPlayer2D = $heal_sound
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

const health_bonus: int = 20

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.heal(health_bonus)
		
		visible = false
		
		collision_shape_2d.set_deferred("disabled", true)
		
		if not heal_sound.playing:
			heal_sound.play()
		await heal_sound.finished
		queue_free()
