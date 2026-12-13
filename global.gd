extends Control

signal stats_changed
signal game_reset
signal flash_something


var coins: int = 0
var scoreC: int = 0
var high_score: int = 0
var coin_rate: int = 1
var affect_cost: int = 11

func change_coins() -> void:
	coins += coin_rate
	if coins > 0 and coins % 11 == 0:
		change_score(coin_rate)
	if coins <= 0:
		reset_game()
		return
	stats_changed.emit()

func change_score(num: int) -> void:
	scoreC += num
	if scoreC > high_score:
		high_score = scoreC
	
	if scoreC > 0 and scoreC % 1111 == 0:
		_flash_custom("1111 BONUS", 1.1, Color.GOLD)
		coins += 1111

	if scoreC > 11111111111:
		_flash_custom("YOU WIN")
		hard_reset_game()
	
	stats_changed.emit()

func _flash_custom(flash_text: String, time: float = 0.9, tint: Color = Color.WHITE) -> void:
	flash_something.emit(flash_text, time, tint)
	
func reset_game() -> void:
	scoreC = 0
	coins = 0
	coin_rate = 1
	stats_changed.emit()
	_flash_custom("RESET")

func hard_reset_game() -> void:
	high_score = 0
	reset_game()
