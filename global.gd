extends Control

signal stats_changed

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
	stats_changed.emit()

func reset_game() -> void:
	scoreC = 0
	coins = 0
	coin_rate = 1
	stats_changed.emit()
