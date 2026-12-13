

extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -520.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var can_move_left = false
var can_move_right = false
var gamble_used = false

var gamble_time = 3.0
var gamble_timer = 0.0


@onready var sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@onready var gamble_popup: Control = $CanvasLayer/GamblePopUp
@onready var rolling_label: Label = $CanvasLayer/GamblePopUp/RollingLabel
@onready var number_label: Label = $CanvasLayer/GamblePopUp/NumberLabel
@onready var result_label: Label = $CanvasLayer/GamblePopUp/ResultLabel


var roulette_active = false
var roulette_elapsed = 0.0
var roulette_duration = 1.5

var roll_interval = 0.05
var roll_accumulator = 0.0

var final_number = 0


func _ready() -> void:
	gamble_popup.visible = false
	setup_gamble_labels()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_R:
			get_tree().reload_current_scene()



func gamble() -> void:
	show_gamble_popup()

	final_number = randi_range(1, 11)

	can_move_left = false
	can_move_right = false

	roulette_active = true
	roulette_elapsed = 0.0
	roll_accumulator = 0.0
	roll_interval = 0.05

	rolling_label.visible = true
	number_label.visible = false

	result_label.text = ""
	rolling_label.text = "1"

	gamble_used = false


func _physics_process(delta: float) -> void:


	if Input.is_action_just_pressed("gamble") and not gamble_used and not roulette_active:
		gamble()

	if gamble_used:
		gamble_timer -= delta

		if gamble_timer <= 0.0:
			gamble_used = false
			can_move_left = false
			can_move_right = false
			gamble_timer = 0.0

			gamble_popup.visible = false

			


	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY


	var direction = 0.0

	if gamble_used:
		if can_move_left and Input.is_action_pressed("ui_left"):
			direction = -1.0

		elif can_move_right and Input.is_action_pressed("ui_right"):
			direction = 1.0

	velocity.x = direction * SPEED

	move_and_slide()

	if velocity.x != 0:
		sprite_2d.flip_h = velocity.x < 0

	if velocity.x != 0 and is_on_floor():
		sprite_2d.play("running")
	elif not is_on_floor():
		sprite_2d.play("jumping")
	else:
		sprite_2d.play("default")



func _process(delta: float) -> void:

	if roulette_active:
		update_roulette(delta)

	update_popup_position()


func update_roulette(delta: float) -> void:
	roulette_elapsed += delta
	roll_accumulator += delta

	var progress = clampf(roulette_elapsed / roulette_duration, 0.0, 1.0)

	roll_interval = lerpf(0.05, 0.25, progress)

	if roll_accumulator >= roll_interval:
		roll_accumulator = 0.0
		rolling_label.text = str(randi_range(1, 11))

	if roulette_elapsed >= roulette_duration:
		finish_roulette()



func finish_roulette() -> void:
	roulette_active = false

	rolling_label.visible = false
	number_label.visible = true

	number_label.text = str(final_number)

	if final_number in [2, 4, 6, 10]:
		can_move_left = true
		result_label.text = "Move left!"

	elif final_number in [1, 5, 7, 9, 11]:
		can_move_right = true
		result_label.text = "Move right!"

	else:
		result_label.text = "No movement so \n gamble again!!1"

	gamble_used = true
	gamble_timer = gamble_time

	


func show_gamble_popup() -> void:
	gamble_popup.visible = true
	gamble_popup.modulate.a = 1.0
	gamble_popup.scale = Vector2.ONE


func update_popup_position() -> void:

	if not gamble_popup.visible:
		return

	var screen_position = get_viewport().get_canvas_transform() * global_position

	var popup_x = screen_position.x - gamble_popup.size.x / 2
	var popup_y = screen_position.y - gamble_popup.size.y - 75

	popup_x = clampf(
		popup_x,
		8.0,
		get_viewport_rect().size.x - gamble_popup.size.x - 8.0
	)

	gamble_popup.position = Vector2(popup_x, popup_y)


func setup_gamble_labels() -> void:

	rolling_label.position = Vector2(0, 20)
	rolling_label.size = Vector2(180, 60)

	number_label.position = Vector2(0, 20)
	number_label.size = Vector2(180, 60)

	rolling_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	rolling_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
