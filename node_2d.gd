extends Node2D

var speed = 180

var direction = Vector2(1, 0)
var screen_size = Vector2()
var window_size = Vector2(200, 200)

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

const MOVING_ANIMS = ["walk", "run"]
const STANDING_ANIMS = ["idle", "licking2", "bark", "itching", "stretching"]
const SITTING_OR_RESTING_ANIMS = ["sitting", "licking1", "sleeping", "lying_down"]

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
var auto_cycle := false           
var is_dragging := false          
var drag_offset := Vector2i.ZERO  
var rng := RandomNumberGenerator.new()

var motivation_label: Label      
var context_menu: PopupMenu      


func _ready():
	rng.randomize()
	screen_size = Vector2(DisplayServer.screen_get_size())
	_setup_motivation_label()
	_setup_context_menu()
	_apply_animation(ANIMATIONS[anim_index])
	_show_motivation()


func _setup_motivation_label() -> void:
	motivation_label = Label.new()
	motivation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	motivation_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	motivation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	motivation_label.position = Vector2(14, 14)
	motivation_label.size = Vector2(window_size.x - 28, 42)

	motivation_label.add_theme_font_size_override("font_size", 10)
	motivation_label.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	motivation_label.add_theme_color_override("font_outline_color", Color(0.12, 0.10, 0.09, 0.85))
	motivation_label.add_theme_constant_override("outline_size", 2)

	var bubble := StyleBoxFlat.new()
	bubble.bg_color = Color(0.12, 0.10, 0.14, 0.78)
	bubble.border_color = Color(0.95, 0.85, 0.72, 0.65)
	bubble.set_border_width_all(1)
	bubble.set_corner_radius_all(8)
	bubble.content_margin_left = 8
	bubble.content_margin_right = 8
	bubble.content_margin_top = 4
	bubble.content_margin_bottom = 4
	motivation_label.add_theme_stylebox_override("normal", bubble)

	add_child(motivation_label)


func _setup_context_menu() -> void:
	context_menu = PopupMenu.new()
	for i in range(ANIMATIONS.size()):
		var label_text = ANIMATIONS[i].replace("_", " ").capitalize()
		context_menu.add_item(label_text, i)
	context_menu.id_pressed.connect(_on_menu_item_selected)
	add_child(context_menu)


func _on_menu_item_selected(id: int) -> void:
	anim_index = id
	state_timer = 0.0
	_apply_animation(ANIMATIONS[anim_index])


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_dragging = true
				drag_offset = DisplayServer.mouse_get_position() - DisplayServer.window_get_position()
			else:
				is_dragging = false
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			is_dragging = false
			context_menu.position = Vector2i(event.position)
			context_menu.popup()
	elif event.is_action_pressed("ui_accept"):
		_show_motivation()


func _show_motivation() -> void:
	if motivation_label and MOTIVATION_LINES.size() > 0:
		var idx := rng.randi_range(0, MOTIVATION_LINES.size() - 1)
		motivation_label.text = MOTIVATION_LINES[idx]


func _apply_animation(anim_name: String) -> void:
	if not animated_sprite or not animated_sprite.sprite_frames:
		return
	if animated_sprite.sprite_frames.has_animation(anim_name):
		animated_sprite.play(anim_name)
	else:
		push_warning("Animation not found in SpriteFrames: " + anim_name)

	is_moving = anim_name in MOVING_ANIMS
	if not is_moving:
		animated_sprite.flip_h = false


func _physics_process(delta: float) -> void:
	var window_position = Vector2(DisplayServer.window_get_position())

	if is_dragging:
		var target_pos = Vector2(DisplayServer.mouse_get_position() - drag_offset)
		window_position.x = clamp(target_pos.x, 0, screen_size.x - window_size.x)
		window_position.y = clamp(target_pos.y, 0, screen_size.y - window_size.y)
		DisplayServer.window_set_position(Vector2i(window_position))
		return

	if auto_cycle:
		state_timer += delta
		if state_timer >= state_duration:
			state_timer = 0.0
			anim_index = (anim_index + 1) % ANIMATIONS.size()
			_apply_animation(ANIMATIONS[anim_index])

	if is_moving:
		window_position += direction * speed * delta
 
	window_position.x = clamp(window_position.x, 0, screen_size.x - window_size.x)
	window_position.y = clamp(window_position.y, 0, screen_size.y - window_size.y)

	if window_position.x <= 0 or window_position.x >= screen_size.x - window_size.x:
		direction.x *= -1
	if window_position.y <= 0 or window_position.y >= screen_size.y - window_size.y:
		direction.y *= -1

	if is_moving and direction.x != 0:
		animated_sprite.flip_h = direction.x < 0
 
	DisplayServer.window_set_position(Vector2i(window_position))
