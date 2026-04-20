class_name EnemyMelee
extends "res://scripts/entities/enemy_base.gd"

const MELEE_MAX_HP := 5
const MELEE_BASE_DAMAGE := 1
const MELEE_STREAK_STEP := 1

@export var approach_weight: float = 0.60
@export var retreat_weight: float = 0.20
@export var wander_weight: float = 0.20

const RETREAT_BOOST_WHEN_ADJACENT := 0.35


func _ready() -> void:
	# 近战敌人基础数值：5血，基础伤害1，连续命中每次+1。
	enemy_type = "melee"
	max_hp = MELEE_MAX_HP
	base_damage = MELEE_BASE_DAMAGE
	streak_bonus_step = MELEE_STREAK_STEP
	super._ready()


# 近战敌人移动决策：逼近权重最高，同时保留远离与随机游走，避免单调追击。
func plan_move_cell(
	source_cell: Vector2i,
	player_pos: Vector2i,
	move_candidates: Array[Vector2i],
	rng: RandomNumberGenerator,
	runtime_state: Dictionary = {}
) -> Dictionary:
	if move_candidates.is_empty():
		return {
			"mode": "hold",
			"target": source_cell,
		}

	var mode: String = _pick_move_mode(source_cell, player_pos, rng, runtime_state)
	var target: Vector2i = _pick_target_by_mode(mode, move_candidates, player_pos, rng)
	return {
		"mode": mode,
		"target": target,
	}


func _pick_move_mode(
	source_cell: Vector2i,
	player_pos: Vector2i,
	rng: RandomNumberGenerator,
	runtime_state: Dictionary
) -> String:
	var a_weight: float = maxf(0.0, approach_weight)
	var r_weight: float = maxf(0.0, retreat_weight)
	var w_weight: float = maxf(0.0, wander_weight)

	# 若敌人与玩家贴近，则提高“下次远离”倾向，避免行为单调地永远追击。
	if _distance(source_cell, player_pos) <= 1:
		r_weight += RETREAT_BOOST_WHEN_ADJACENT
	r_weight += maxf(0.0, float(runtime_state.get("retreat_weight_boost_next", 0.0)))

	var total: float = a_weight + r_weight + w_weight
	if total <= 0.0:
		return "approach"

	var roll: float = rng.randf_range(0.0, total)
	if roll < a_weight:
		return "approach"
	if roll < a_weight + r_weight:
		return "retreat"
	return "wander"


func _pick_target_by_mode(
	mode: String,
	move_candidates: Array[Vector2i],
	player_pos: Vector2i,
	rng: RandomNumberGenerator
) -> Vector2i:
	if mode == "wander":
		return move_candidates[rng.randi_range(0, move_candidates.size() - 1)]

	var target_distance: int = _distance(move_candidates[0], player_pos)
	for candidate in move_candidates:
		var dist: int = _distance(candidate, player_pos)
		if mode == "approach":
			target_distance = mini(target_distance, dist)
		else:
			target_distance = maxi(target_distance, dist)

	var filtered: Array[Vector2i] = []
	for candidate in move_candidates:
		if _distance(candidate, player_pos) == target_distance:
			filtered.append(candidate)

	if filtered.is_empty():
		return move_candidates[rng.randi_range(0, move_candidates.size() - 1)]
	return filtered[rng.randi_range(0, filtered.size() - 1)]


func _distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)
