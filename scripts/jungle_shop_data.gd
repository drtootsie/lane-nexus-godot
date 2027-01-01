class_name JungleShopData
extends RefCounted

const MAX_INVENTORY_SLOTS: int = 6

const RUNE_TYPES: Array[String] = [
	"haste",
	"double_damage",
	"arcane",
	"regeneration",
]

static func create_jungle_camps() -> Array[Dictionary]:
	return [
		{
			"id": "blue_sentinel",
			"name": "Blue Sentinel",
			"buff_type": "mana_cdr",
			"hp": 600,
			"max_hp": 600,
			"gold_reward": 120,
			"xp_reward": 150,
			"respawn_time": 60.0,
			"cooldown_remaining": 0.0,
			"position": Vector2(680.0, 640.0),
			"alive": true,
		},
		{
			"id": "red_brambleback",
			"name": "Red Brambleback",
			"buff_type": "burn_slow",
			"hp": 600,
			"max_hp": 600,
			"gold_reward": 120,
			"xp_reward": 150,
			"respawn_time": 60.0,
			"cooldown_remaining": 0.0,
			"position": Vector2(1240.0, 1180.0),
			"alive": true,
		},
		{
			"id": "razor_raptors",
			"name": "Razor Raptors",
			"buff_type": "gold_burst",
			"hp": 420,
			"max_hp": 420,
			"gold_reward": 95,
			"xp_reward": 110,
			"respawn_time": 45.0,
			"cooldown_remaining": 0.0,
			"position": Vector2(1020.0, 940.0),
			"alive": true,
		},
		{
			"id": "nexus_herald",
			"name": "Nexus Herald",
			"buff_type": "siege_aura",
			"hp": 1400,
			"max_hp": 1400,
			"gold_reward": 300,
			"xp_reward": 320,
			"respawn_time": 120.0,
			"cooldown_remaining": 0.0,
			"position": Vector2(820.0, 440.0),
			"alive": true,
		},
	]

static func damage_camp(camp: Dictionary, amount: int, economy: Dictionary) -> Dictionary:
	if amount <= 0 or not bool(camp.get("alive", false)):
		return {"killed": false, "gold_awarded": 0, "buff": ""}
	var hp: int = maxi(0, int(camp.get("hp", 0)) - amount)
	camp["hp"] = hp
	if hp == 0:
		camp["alive"] = false
		camp["cooldown_remaining"] = float(camp.get("respawn_time", 60.0))
		var gold_reward: int = int(camp.get("gold_reward", 0))
		var buff: String = String(camp.get("buff_type", ""))
		economy["gold"] = int(economy.get("gold", 0)) + gold_reward
		var buffs: Dictionary = economy.get("active_buffs", {}) as Dictionary
		if buff != "":
			buffs[buff] = 45.0
		economy["active_buffs"] = buffs
		return {"killed": true, "gold_awarded": gold_reward, "buff": buff}
	return {"killed": false, "gold_awarded": 0, "buff": ""}

static func tick_camps(camps: Array[Dictionary], delta: float) -> void:
	if delta <= 0.0:
		return
	for camp: Dictionary in camps:
		if not bool(camp.get("alive", false)):
			var rem: float = maxf(0.0, float(camp.get("cooldown_remaining", 0.0)) - delta)
			camp["cooldown_remaining"] = rem
			if rem <= 0.0:
				camp["alive"] = true
				camp["hp"] = int(camp.get("max_hp", 500))

static func create_river_runes() -> Array[Dictionary]:
	return [
		{
			"id": "river_rune_north",
			"rune_type": "double_damage",
			"position": Vector2(820.0, 520.0),
			"active": true,
			"respawn_time": 45.0,
			"cooldown_remaining": 0.0,
		},
		{
			"id": "river_rune_south",
			"rune_type": "haste",
			"position": Vector2(1580.0, 1080.0),
			"active": true,
			"respawn_time": 45.0,
			"cooldown_remaining": 0.0,
		},
	]

static func pickup_rune(rune: Dictionary, economy: Dictionary) -> Dictionary:
	if not bool(rune.get("active", false)):
		return {"ok": false, "rune_type": ""}
	var rtype: String = String(rune.get("rune_type", ""))
	rune["active"] = false
	rune["cooldown_remaining"] = float(rune.get("respawn_time", 45.0))
	var buffs: Dictionary = economy.get("active_buffs", {}) as Dictionary
	buffs[rtype] = 30.0
	economy["active_buffs"] = buffs
	return {"ok": true, "rune_type": rtype}

static func tick_runes(runes: Array[Dictionary], delta: float, cycle_index: int = 0) -> void:
	if delta <= 0.0:
		return
	for i: int in range(runes.size()):
		var rune: Dictionary = runes[i]
		if not bool(rune.get("active", false)):
			var rem: float = maxf(0.0, float(rune.get("cooldown_remaining", 0.0)) - delta)
			rune["cooldown_remaining"] = rem
			if rem <= 0.0:
				rune["active"] = true
				rune["rune_type"] = RUNE_TYPES[(cycle_index + i) % RUNE_TYPES.size()]

static func get_shop_items() -> Array[Dictionary]:
	return [
		_item("doran_blade", "Nexus Blade", 450, "offense", {"ad": 12, "hp": 80}),
		_item("arcane_ring", "Arcane Ring", 400, "offense", {"ap": 18, "cdr": 5}),
		_item("swift_boots", "Swift Boots", 350, "utility", {"speed": 45}),
		_item("iron_buckler", "Iron Buckler", 450, "defense", {"hp": 150, "armor": 15}),
		_item("infinity_pike", "Infinity Pike", 1400, "offense", {"ad": 55}),
		_item("void_codex", "Void Codex", 1350, "offense", {"ap": 75, "cdr": 15}),
		_item("titan_plate", "Titan Plate", 1250, "defense", {"hp": 420, "armor": 45}),
		_item("aegis_core", "Aegis Core", 1600, "utility", {"hp": 250, "ad": 25, "ap": 25, "speed": 25}),
	]

static func _item(id: String, item_name: String, cost: int, category: String, stats: Dictionary) -> Dictionary:
	return {
		"id": id,
		"name": item_name,
		"cost": cost,
		"category": category,
		"stats": stats,
	}

static func get_item_by_id(item_id: String) -> Dictionary:
	for it: Dictionary in get_shop_items():
		if String(it.get("id", "")) == item_id:
			return it
	return {}

static func create_economy_state(starting_gold: int = 500) -> Dictionary:
	return {
		"gold": starting_gold,
		"gold_remainder": 0.0,
		"inventory": [],
		"active_buffs": {},
		"bonus_stats": {"ad": 0, "ap": 0, "hp": 0, "armor": 0, "speed": 0, "cdr": 0},
	}

static func add_passive_gold(economy: Dictionary, delta: float, rate_per_sec: float = 4.0) -> void:
	if delta <= 0.0:
		return
	var acc: float = float(economy.get("gold_remainder", 0.0)) + delta * rate_per_sec
	var whole: int = int(floorf(acc))
	economy["gold_remainder"] = acc - float(whole)
	economy["gold"] = int(economy.get("gold", 0)) + whole

static func buy_item(economy: Dictionary, item_id: String) -> Dictionary:
	var item: Dictionary = get_item_by_id(item_id)
	if item.is_empty():
		return {"ok": false, "reason": "unknown_item"}
	var inv: Array = economy.get("inventory", []) as Array
	if inv.size() >= MAX_INVENTORY_SLOTS:
		return {"ok": false, "reason": "inventory_full"}
	var cost: int = int(item.get("cost", 0))
	var gold: int = int(economy.get("gold", 0))
	if gold < cost:
		return {"ok": false, "reason": "insufficient_gold"}
	economy["gold"] = gold - cost
	inv.append(item)
	economy["inventory"] = inv
	_recompute_bonus_stats(economy)
	return {"ok": true, "reason": "", "item": item}

static func sell_item(economy: Dictionary, slot_idx: int) -> Dictionary:
	var inv: Array = economy.get("inventory", []) as Array
	if slot_idx < 0 or slot_idx >= inv.size():
		return {"ok": false, "reason": "invalid_slot", "refund": 0}
	var item: Dictionary = inv[slot_idx] as Dictionary
	var refund: int = int(roundf(float(item.get("cost", 0)) * 0.7))
	inv.remove_at(slot_idx)
	economy["inventory"] = inv
	economy["gold"] = int(economy.get("gold", 0)) + refund
	_recompute_bonus_stats(economy)
	return {"ok": true, "reason": "", "refund": refund}

static func _recompute_bonus_stats(economy: Dictionary) -> void:
	var totals: Dictionary = {"ad": 0, "ap": 0, "hp": 0, "armor": 0, "speed": 0, "cdr": 0}
	var inv: Array = economy.get("inventory", []) as Array
	for entry: Variant in inv:
		var item: Dictionary = entry as Dictionary
		var stats: Dictionary = item.get("stats", {}) as Dictionary
		for key: String in totals.keys():
			totals[key] = int(totals[key]) + int(stats.get(key, 0))
	economy["bonus_stats"] = totals
