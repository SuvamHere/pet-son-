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
	rng.randomize()
	screen_size = Vector2(DisplayServer.screen_get_size())
	_setup_motivation_label()
	animated_sprite.play("sitting")
	_apply_animation(ANIMATIONS[anim_index], true)
	
func _setup_motivation_label() -> void:
	motivation_label = Label.new()
	motivation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	motivation_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	motivation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	motivation_label.position = Vector2(10,6)
	motivation_label.size = Vector2(window_size.x - 20,48)
	motivation_label.add_theme_color_override("font_color", Color.WHITE)
	motivation_label.add_theme_color_override("font_outline_color",Color.BLACK)
	motivation_label.add_theme_color_override("outline_size",4)
	add_child(motivation_label)
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_next_animation(true)
	elif event.is_action_pressed("ui_accept"):
		_next_animation(true)
		
func _next_animation(show_note: bool = false) -> void:
	anim_index = (anim_index + 1) % ANIMATIONS.size()
	_apply_animation(ANIMATIONS[anim_index], show_note)		
	
func _show_motivation() -> void:
	if motivation_label and MOTIVATION_LINES.size() > 0:
		var idx := rng.randi_range(0, MOTIVATION_LINES.size() - 1)
		motivation_label.text = MOTIVATION_LINES[idx]
		
func _apply_animation(anim_name: String, show_note: bool = false) -> void:
	if not animated_sprite or not animated_sprite.sprite_frames:
		return
	if animated_sprite.sprite_frames.has_animation(anim_name):
		animated_sprite.play(anim_name)
	else:
		push_warning("Animation not found in SpriteFrames: " + anim_name)

	# Move during walk/run; stay still for standing or sitting/resting poses
	is_moving = anim_name in MOVING_ANIMS
	if not is_moving:
		animated_sprite.flip_h = false

	if show_note:
		_show_motivation()
				
func _physics_process(delta: float) -> void:
	state_timer += delta
	if state_timer >= state_duration:
		state_timer = 0.0
		_next_animation(false)

	var window_position = Vector2(DisplayServer.window_get_position())
	if is_moving:  
		window_position += direction * speed * delta
	print(window_position)

	window_position.x = clamp(window_position.x, 0, screen_size.x - window_size.x)
	window_position.y = clamp(window_position.y, 0, screen_size.y - window_size.y)

	if window_position.x <= 0 or window_position.x >= screen_size.x - window_size.x:
		direction.x *= -1
	if window_position.y <= 0 or window_position.y >= screen_size.y - window_size.y:
		direction.y *= -1

	if is_moving and direction.x != 0:
		animated_sprite.flip_h = direction.x < 0
	DisplayServer.window_set_position(Vector2i(window_position))
 
  
