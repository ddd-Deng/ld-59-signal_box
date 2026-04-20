class_name EnemyPusher
extends "res://scripts/entities/enemy_base.gd"

const PUSHER_MAX_HP := 2
const PUSHER_BASE_DAMAGE := 0
const PUSHER_STREAK_STEP := 0


func _ready() -> void:
	# 推箱敌人数值固定：2血，不进行玩家攻击。
	enemy_type = "pusher"
	max_hp = PUSHER_MAX_HP
	base_damage = PUSHER_BASE_DAMAGE
	streak_bonus_step = PUSHER_STREAK_STEP
	super._ready()
