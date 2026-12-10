extends CharacterBody2D

signal health_changed(new_health: int)
signal died

const SPEED = 300.0

var Last_Direction: Vector2 = Vector2.RIGHT
var Is_Attacking: bool = false
var Hitbox_Offset: Vector2
var Strength: int = 20
var health: int
var max_health: int
var alive: bool = true

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var swing_sword_sound: AudioStreamPlayer2D = $SwingSword
@onready var hitbox: Area2D = $Hitbox
@onready var take_damage_sound: AudioStreamPlayer2D = $TakeDamage
@onready var damage_cooldown: Timer = $DamageCooldown


func _ready() -> void:
	# load health from global
	health = PlayerStats.health
	max_health = PlayerStats.max_health
	#Start Hitbox Offset
	Hitbox_Offset = hitbox.position
	
	
func _physics_process(_delta: float) -> void:
	if alive:
		hitbox.monitoring = false
		
		
		if Input.is_action_just_pressed("attack") and not Is_Attacking:
			attack()
		
		if Is_Attacking: 
			velocity = Vector2.ZERO
			return
			
		process_movement()
		process_animation()
		move_and_slide()
#---------------------------#
#   Animation and movement  #
#---------------------------#

func process_movement() -> void:
	var direction := Input.get_vector("left", "right", "up", "down")
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		Last_Direction = direction
		Update_Hitbox_Offset()
	else:
		velocity = Vector2.ZERO
	
func process_animation() -> void:
	if Is_Attacking:
		return
	if velocity !=Vector2.ZERO:
		play_animation("Running", Last_Direction)
	else:
		play_animation("Idle", Last_Direction)


func play_animation(prefix: String, dir: Vector2) -> void:
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix + "_Right")
	elif dir.y > 0:
		animated_sprite_2d.play(prefix + "_Down")
	elif dir.y < 0:
		animated_sprite_2d.play(prefix + "_Up")


func attack() -> void:
	Is_Attacking = true
	hitbox.monitoring = true
	swing_sword_sound.play()
	play_animation("Attack", Last_Direction)
	print("attack")
	


func _on_animated_sprite_2d_animation_finished() -> void:
	if Is_Attacking:
		Is_Attacking = false # Replace with function body


#---------------------------#
#          Hitbox           #
#---------------------------#

func Update_Hitbox_Offset() -> void:
	var x := Hitbox_Offset.x
	var y := Hitbox_Offset.y
	match Last_Direction:
		Vector2.LEFT:
			hitbox.position = Vector2(-x+10, y)
		Vector2.RIGHT:
			hitbox.position = Vector2(x, y)
		Vector2.UP:
			hitbox.position = Vector2(y+5, -x+5)
		Vector2.DOWN:
			hitbox.position = Vector2(-y+5, x-5)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if Is_Attacking and body.name.begins_with("Slime"):
		print(body.name)
		print("hit") # Replace with function body.
		body.take_damage(Strength, position)

func heal(ammount: int) -> void:
	if alive:
		
		health += ammount
		if health >= max_health:
			health = max_health
			
		PlayerStats.health = health
		emit_signal("health_changed", health)	
			
func take_damage(damage_ammount: int) -> void:
	if alive:
		if damage_cooldown.time_left > 0:
			return
		if not take_damage_sound.playing:
			take_damage_sound.play()
		health -= damage_ammount
		PlayerStats.health = health
		emit_signal("health_changed", health)		
		if health <= 0:
			die()
			
		#damage cooldown
		damage_cooldown.start()
		
func die() -> void:
	animated_sprite_2d.play("Dying")
	alive = false
	take_damage_sound.stop()
	await animated_sprite_2d.animation_finished
	died.emit()
