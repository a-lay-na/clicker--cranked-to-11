extends Control

@onready var scoreL: Label = $VBoxContainer/Score
@onready var highScoreL: Label = $VBoxContainer/HighScore
@onready var coinsL: Label = $VBoxContainer/Coins
@onready var clickerL: Button = $VBoxContainer/Clicker
@onready var chanceL: Button = $VBoxContainer/Chance


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.stats_changed.connect(_update_ui)
	clickerL.pressed.connect(_pressed_clicker)
	chanceL.pressed.connect(_take_a_chance)
	_update_ui()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _pressed_clicker() -> void:
	Global.change_coins()

func _take_a_chance() -> void:
	if Global.coins >= Global.affect_cost:
		Global.coins -= Global.affect_cost
		var choose_chance = randi_range(1, 2)
		if choose_chance == 1:
			Global.coin_rate += randi_range(-11, 11)
		if choose_chance == 2:
			Global.coins += 11*randi_range(-11, 11)

		if Global.coins <= 0:
			Global.reset_game()
			return

	Global.stats_changed.emit()

func _num_format(num: int) -> String:
	if num >= 1000000:
		return "%.1fM" % (float(num) / 1000000.0)
	if num >= 1000:
		return "%.1fK" % (float(num) / 1000.0)
	# else
	return str(num)

func _update_ui() -> void:
	scoreL.text = "SCORE: %s" % _num_format(Global.scoreC)
	highScoreL.text = "HIGH SCORE: %s" % _num_format(Global.high_score)
	clickerL.text = "%s coins!" % _num_format(Global.coin_rate)
	coinsL.text = "coins: %s" % _num_format(Global.coins)
