extends CharacterBody2D

const SPEED: int = 100
const KNOCKBACK_FORCE: int = 100
const DROP_CHANCE: float = 0.5

var is_alive: bool = true
var target = null
var health: int = 100
var strength: int = 10
var target_in_range: bool = false

var health_pickup_scene = preload("res://Scenes/health_pickup.tscn")

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var take_damage_sound: AudioStreamPlayer2D = $TakeDamage
@onready var health_bar: Node2D = $"Health Bar"
@onready var attack_timer: Timer = $AttackTimer

func _physics_process(delta: float) -> void:
	if is_alive and target:
		_Attack(delta)


func _Attack(delta: float) -> void:
	var direction = (target.position - position).normalized()
	position += direction * SPEED * delta
	animated_sprite_2d.play("Attack")
	
	
func take_damage(damage: int, attacker_position: Vector2) -> void:
	health -= damage
	print(health)
	health_bar.update_health(health)
	
	if health <= 0:
		_die()
	else:
		take_damage_sound.play()
	
		# Knockback
		var Knockback_Direction = (position - attacker_position).normalized()
		var target_position = position + Knockback_Direction * KNOCKBACK_FORCE
		
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "position", target_position, 0.5)
		
func _die() -> void:
	is_alive = false
	animated_sprite_2d.play("Die")
	
	take_damage_sound.pitch_scale = .5
	take_damage_sound.play()
	
	# Disable collision
	$CollisionShape2D.set_deferred("disabled", true)
	$Sight/CollisionShape2D.set_deferred("disabled", true)
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	
	if randf() <= DROP_CHANCE:
		drop_item()
func _on_sight_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target = body
		print(body.name + " detected")


func _on_sight_body_exited(body: Node2D) -> void:
	if body.name == "Player" and is_alive:
		target = null # Replace with function body.
		animated_sprite_2d.play("Idle")


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target_in_range = true
		body.take_damage(strength)
		attack_timer.start()

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.name == "Player":
			target_in_range = false
			attack_timer.stop()
			body.take_damage_sound.stop()
			
func _on_attack_timer_timeout() -> void:
	if target and target_in_range:
		target.take_damage(strength)
		 # Replace with function body.

func drop_item() -> void:
	var drop = health_pickup_scene.instantiate()
	drop.position = position
	var level_root = get_parent().get_parent()
	var Items_node = level_root.get_node("Items")
	Items_node.call_deferred("add_child", drop)
	
