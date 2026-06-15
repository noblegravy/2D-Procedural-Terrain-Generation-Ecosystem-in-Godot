extends CharacterBody2D
class_name Player


@export var speed = 100
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var last_direction:Vector2
var is_mining:bool = false
var hitbox_offset:Vector2
@onready var hitbox: Area2D = $Hitbox
@onready var hitbox_collision_shape_2d: CollisionShape2D = $Hitbox/CollisionShape2D
var detected_rocks:Array=[]
var pickaxe_strength:int=1
@onready var mining_timer: Timer = $MiningTimer
@onready var pickaxe_hit_sound: AudioStreamPlayer2D = $PickaxeHitSound



func _ready() ->void:
	hitbox_offset = hitbox.position
	
func reset(pos:Vector2):
	position=pos
	
func _physics_process(_delta: float) -> void:
	if Input.is_action_pressed("action") and mining_timer.is_stopped():
		use_pickaxe_animation()
	
	if is_mining:
		velocity = Vector2.ZERO
		return
	
	player_movement()
	play_animation()
	move_and_slide()
	
	
#--------------------------------------------------------------------------------------------------------#
#MOVEMENT AND ANIMATIONS
#--------------------------------------------------------------------------------------------------------#

func player_movement():
	var direction = Input.get_vector("left","right","up","down")
	if direction:
		velocity = direction*speed
		last_direction = direction
		update_hitbox()
	else:
		velocity = Vector2.ZERO

func play_animation():
	hitbox.monitoring = false
	if velocity!=Vector2.ZERO:
		animate("run",last_direction)
	else:
		animate("idle",last_direction)

func animate(prefix:String,dir:Vector2):
	if dir.x!=0:
		animated_sprite_2d.flip_h = dir.x<0
		animated_sprite_2d.play(prefix + "_right")
	elif dir.y<0:
		animated_sprite_2d.play(prefix + "_up")
	elif dir.y>0:
		animated_sprite_2d.play(prefix + "_down")
		

#--------------------------------------------------------------------------------------------------------#
#HITBOX UPDATING
#--------------------------------------------------------------------------------------------------------#

func update_hitbox():
	var x: = hitbox_offset.x
	var y: = hitbox_offset.y
	
	match last_direction:
		Vector2.LEFT:
			hitbox.position = Vector2(-x,y)
			hitbox_collision_shape_2d.rotation_degrees=0
		Vector2.RIGHT:
			hitbox.position = Vector2(x,y)
			hitbox_collision_shape_2d.rotation_degrees=0
		Vector2.UP:
			hitbox.position = Vector2(y,-x)
			hitbox_collision_shape_2d.rotation_degrees=90
		Vector2.DOWN:
			hitbox.position = Vector2(y,x)
			hitbox_collision_shape_2d.rotation_degrees=90
			
	
#--------------------------------------------------------------------------------------------------------#
#MINING
#--------------------------------------------------------------------------------------------------------#

func use_pickaxe_animation():
	detected_rocks.clear()
	is_mining = true
	hitbox.monitoring = true
	mining_timer.start()
	animate("mine",last_direction)


func _on_animated_sprite_2d_animation_finished() -> void:
	if is_mining:
		is_mining=false
		if detected_rocks.size() > 0:
			var rock_to_hit = most_overlapping_rock()
			rock_to_hit.take_damage(pickaxe_strength)
			pickaxe_hit_sound.play()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Rock:
		detected_rocks.append(body)


func most_overlapping_rock() -> Rock:
	var closest_rock = detected_rocks[0]
	var closest_distance = hitbox.global_position.distance_to(closest_rock.global_position)
	for rock in detected_rocks:
		var dist = hitbox.global_position.distance_to(rock.global_position)
		if closest_distance > dist:
			closest_rock=rock
			closest_distance=dist
	return closest_rock
	

func add_ore(_data: OreData) -> bool:
	return true
	
