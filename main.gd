extends Control

@onready var scoreL: Label = $VBoxContainer/Score
@onready var highScoreL: Label = $VBoxContainer/HighScore
@onready var coinsL: Label = $VBoxContainer/Coins
@onready var clickerL: Button = $VBoxContainer/Clicker
@onready var chanceL: Button = $VBoxContainer/Chance
@onready var flashL: Label = $Flash

var _flash_tween: Tween

const FONT: Font = preload("res://Milkyway-DEMO.ttf")
const OTHERFONTHAHAHA: Font = preload("res://HooeyDEMO-Regular.otf")

func cust_font() -> void:
	for control: Control in [scoreL, highScoreL, coinsL, clickerL, chanceL]:
		control.add_theme_font_override("font", FONT)
	flashL.add_theme_font_override("font", OTHERFONTHAHAHA)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cust_font()
	Global.stats_changed.connect(_update_ui)
	Global.flash_something.connect(_flash_banner)
	clickerL.pressed.connect(_pressed_clicker)
	chanceL.pressed.connect(_take_a_chance)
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

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _eleven_effect() -> void:
	var popup := Label.new()
	var choose = randi_range(1, 2)
	popup.text = "eleven"
	if choose == 1:
		popup.text = "11"
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.add_theme_font_override("font", OTHERFONTHAHAHA)
	popup.add_theme_font_size_override("font_size", 42)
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
