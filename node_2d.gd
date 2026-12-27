extends Node2D

var speed = 300

var direction = Vector2(1,0)
var screen_size = Vector2()
var window_size = Vector2(200,200)

@onready var animated_sprite = $AnimatedSprite2D

const ANIMATIONS = [
	"walk",
	"run",
	"idle",
	"sitting",
	"licking1",
	"licking2",
	"sleeping",
	"bark",
	"itching",
	"lying_down",
	"stretching"
]
const MOVING_ANIMS = ["walk","run"]
const STANDING_ANIMS = ["idle","licking2","bark","itching","stretching"]
const SITTING_OR_RESTING_ANIMS = ["sitting","licking1","sleeping","lying_down"]

const MOTIVATION_LINES = [
	"Don't stop larping,LARP IT TILL YOU MAKE IT",
	"I feel like I can do more (bro is not sentry)",
	"Grind for HackClub!!!",
	"Start your study for Boards Exam",
	"The more u larp Organic chem, the better u get at it",
	"Don't forget the +c after integration",
	"Remember the AC GENERATOR working principle",
	"Induced EMF is directly propotional to the rate of change of magnetic flux!!"
]

var anim_index := 0
var is_moving := true
var state_timer := 0.0
var state_duration := 4.0
var rng := RandomNumberGenerator.new()
var motivation_label: Label



func _ready():
	screen_size = Vector2(DisplayServer.screen_get_size())
	animated_sprite.play("sitting")
	
func _physics_process(delta: float) -> void:
	var window_position = Vector2(DisplayServer.window_get_position())	
	window_position += direction*speed*delta
	print(window_position)
	
	window_position.x = clamp(window_position.x,0,screen_size.x-window_size.x)
	window_position.y = clamp(window_position.y,0,screen_size.y-window_size.y)
	
	if window_position.x <= 0 or window_position.x >= screen_size.x - window_size.x:
		direction.x *= -1
	if window_position.y <= 0 or window_position.y >= screen_size.y - window_size.y: direction.y *= -1
	
	DisplayServer.window_set_position(Vector2i(window_position))
 
  
