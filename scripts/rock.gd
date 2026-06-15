extends StaticBody2D
class_name Rock

const ORE_SCENE:= preload("res://scenes/ores.tscn")
const FLASH_ROCK_AFTER_HIT = Color(2.454, 2.454, 2.454, 1.0)

var health:int
@export var data:RockData
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var rock_breaking_sound: AudioStreamPlayer2D = $RockBreakingSound
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	health = data.max_health
	sprite_2d.texture=data.texture
	
	
func take_damage(amount:int):
	health-=amount
	_flash_after_rock_hit()
	if health<=0:
		_drop_ore()
		_destroy()
		

func _flash_after_rock_hit():
	sprite_2d.modulate = FLASH_ROCK_AFTER_HIT
	var flash_tween = create_tween()
	flash_tween.tween_property(sprite_2d,"modulate",Color.WHITE,0.1)

func _destroy():
	visible=false #instead of deleting we hide the rock and let the sound finsih playing
	collision_shape_2d.set_deferred("disabled",true)
	rock_breaking_sound.play()
	await rock_breaking_sound.finished
	queue_free()
	
	
func _drop_ore():
	var ore = ORE_SCENE.instantiate()
	ore.position = position
	ore.ore_data=data.ore_resource
	
	var level_root=get_parent().get_parent()
	var ore_container_root=level_root.get_node("OreContainer")
	ore_container_root.add_child(ore)
	
	#random horizontal effect
	var random_x=randf_range(-13,13)
	var target_x=ore.position.x + random_x
	
	var ore_tween = ore.create_tween()
	ore_tween.set_parallel(true)
	
	#vertical bounce
	
	ore_tween.tween_property(ore,"position:y",position.y-20,0.3)\
	.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	ore_tween.tween_property(ore,"position:y",position.y,0.3)\
	.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(0.3)
	
	#horizontal movement during bounce
	
	ore_tween.tween_property(ore,"position:x",target_x,0.6)\
	.set_ease(Tween.EASE_OUT)
	
	
	
