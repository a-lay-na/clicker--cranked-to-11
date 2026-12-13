extends Control

@onready var scoreL: Label = $VBoxContainer/Score
@onready var highScoreL: Label = $VBoxContainer/HighScore
@onready var coinsL: Label = $VBoxContainer/Coins
@onready var topL: Label = $Top
@onready var botL: Label = $Bottom
@onready var clickerL: Button = $VBoxContainer/Clicker
@onready var chanceL: Button = $Chance
@onready var flashL: Label = $Flash

var _flash_tween: Tween
var _chance_velocity: Vector2 = Vector2(165.0, 125.0)
var _chance_wobble_time: float = 0.0
var _speed: float = 300.0

const FONT: Font = preload("res://Milkyway-DEMO.ttf")
const OTHERFONTHAHAHA: Font = preload("res://HooeyDEMO-Regular.otf")

func cust_font() -> void:
	for c: Control in [scoreL, highScoreL, coinsL, clickerL, chanceL]:
		c.add_theme_font_override("font", FONT)
	for c: Control in [flashL, topL, botL]:
		c.add_theme_font_override("font", OTHERFONTHAHAHA)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cust_font()
	Global.stats_changed.connect(_update_ui)
	Global.flash_something.connect(_flash_banner)
	clickerL.pressed.connect(_pressed_clicker)
	chanceL.pressed.connect(_take_a_chance)
	chanceL.position = Vector2(120.0, 120.0)
	_reset_banners()
	_update_ui()

func _flash_banner(flast_text: String, time: float = 0.9, tint: Color = Color.WHITE) -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	
	flashL.text = flast_text
	flashL.visible = true
	flashL.scale = Vector2(1.08, 1.08)
	flashL.modulate = Color(tint.r, tint.b, tint.g, 1.0)

	_flash_tween = create_tween()
	_flash_tween.set_parallel(true)
	_flash_tween.set_ease(Tween.EASE_OUT)
	_flash_tween.set_trans(Tween.TRANS_SINE)

	_flash_tween.tween_property(flashL, "modulate:a", 0.0, time)
	_flash_tween.tween_property(flashL, "scale", Vector2(0.82, 0.82), time)

	_flash_tween.chain().tween_callback(func() -> void:
		flashL.visible = false
	)

# RUNNING BANNNNNERS
func _reset_banners() -> void:
	topL.reset_size()
	botL.reset_size()
	var view_size := get_viewport_rect().size
	topL.position = Vector2(view_size.x, 8.0)
	botL.position = Vector2(-botL.size.x, view_size.y - botL.size.y - 8.0)

func _update_banners(delta: float) -> void:
	var view_size := get_viewport_rect().size
	
	topL.position.x -= _speed * delta
	if topL.position.x < -topL.size.x:
		topL.position.x = view_size.x

	botL.position.x -= -_speed * delta
	botL.position.y = view_size.y - botL.size.y - 8.0
	if botL.position.x > botL.size.x:
		botL.position.x = -view_size.x


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void: # I just needed something to be annoying >:3 lol
	_update_banners(_delta)

	_chance_wobble_time += _delta * 5.0
	var wobble_y := sin(_chance_wobble_time) * 55.0
	chanceL.position += Vector2(_chance_velocity.x, _chance_velocity.y + wobble_y) * _delta
	
	var btn_size := chanceL.size
	var view_size := get_viewport_rect().size
	var max_x := maxf(0.0, view_size.x - btn_size.x)
	var max_y := maxf(0.0, view_size.y - btn_size.y)

	if chanceL.position.x < 0.0:
		chanceL.position.x = 0.0
		_chance_velocity.x = absf(_chance_velocity.x)
	elif chanceL.position.x > max_x:
		chanceL.position.x = max_x
		_chance_velocity.x = -absf(_chance_velocity.x)

	if chanceL.position.y < 0.0:
		chanceL.position.y = 0.0
		_chance_velocity.y = absf(_chance_velocity.y)
	elif chanceL.position.y > max_y:
		chanceL.position.y = max_y
		_chance_velocity.y = -absf(_chance_velocity.y)


func _eleven_effect() -> void:
	var popup := Label.new()
	var choose = randi_range(1, 2)
	popup.text = "eleven"
	if choose == 1:
		popup.text = "l l"
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.add_theme_font_override("font", OTHERFONTHAHAHA)
	popup.add_theme_font_size_override("font_size", randi_range(60, 120))
	popup.add_theme_color_override("font_color", Color.from_hsv(randf(), 0.85, 1.0, 1.0))
	
	add_child(popup)
	popup.reset_size()

	var viewport_size := get_viewport_rect().size
	var margin := 80.0
	var max_x := maxf(margin, viewport_size.x - popup.size.x - margin)
	var max_y := maxf(margin, viewport_size.y - popup.size.y - margin)
	popup.position = Vector2(randf_range(margin, max_x), randf_range(margin, max_y))

	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(popup, "position:y", popup.position.y - 36.0, 0.75)
	tween.tween_property(popup, "modulate:a", 0.0, 0.75)
	tween.chain().tween_callback(popup.queue_free)

func _pressed_clicker() -> void:
	_eleven_effect()
	Global.change_coins()

func _take_a_chance() -> void:
	if Global.coins >= Global.affect_cost:
		Global.coins -= Global.affect_cost
		var choose_chance = randi_range(1, 2)
		if choose_chance == 1:
			Global.coin_rate = 11*randi_range(-11, 11)
		if choose_chance == 2:
			Global.coins += 11*randi_range(-11, 11)

		if Global.coins <= 0:
			Global.reset_game()
			return

	Global.stats_changed.emit()

func _num_format(num: int) -> String:
	return str(num)

func _update_ui() -> void:
	scoreL.text = "SCORE: %s" % _num_format(Global.scoreC)
	highScoreL.text = "HIGH SCORE: %s" % _num_format(Global.high_score)
	clickerL.text = "%s coins!" % _num_format(Global.coin_rate)
	coinsL.text = "coins: %s" % _num_format(Global.coins)
