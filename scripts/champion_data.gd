class_name ChampionData
extends RefCounted

const CHAMPION_IDS: Array[String] = [
	"vanguard",
	"arcanist",
	"ranger",
	"shadow",
	"titan",
	"frost",
]

const ABILITY_ACTIONS: Array[String] = [
	"action_primary",
	"action_secondary",
	"action_special",
	"action_turbo",
]

static func get_all_champions() -> Dictionary:
	return {
		"vanguard": {
			"id": "vanguard",
			"name": "Vanguard",
			"role": "Fighter / Tank",
			"color": Color("#3B82F6"),
			"max_hp": 820,
			"max_mana": 300,
			"move_speed": 330.0,
			"attack_damage": 68,
			"attack_range": 110.0,
			"abilities": [
				_ab("aegis_dash", "Aegis Dash", "action_primary", 4.0, 40, 75, 180.0, "dash_shield"),
				_ab("shield_bash", "Shield Bash", "action_secondary", 6.0, 50, 95, 130.0, "stun"),
				_ab("valor_banner", "Valor Banner", "action_special", 9.0, 60, 60, 260.0, "slam"),
				_ab("citadel_unbroken", "Citadel Unbroken", "action_turbo", 16.0, 100, 180, 240.0, "taunt"),
			],
		},
		"arcanist": {
			"id": "arcanist",
			"name": "Arcanist",
			"role": "Burst Mage",
			"color": Color("#A855F7"),
			"max_hp": 540,
			"max_mana": 520,
			"move_speed": 325.0,
			"attack_damage": 48,
			"attack_range": 290.0,
			"abilities": [
				_ab("arcane_bolt", "Arcane Bolt", "action_primary", 2.5, 35, 110, 360.0, "arcane_bolt"),
				_ab("phase_blink", "Phase Blink", "action_secondary", 7.0, 60, 50, 280.0, "blink"),
				_ab("starfall_meteor", "Starfall Meteor", "action_special", 10.0, 85, 195, 340.0, "meteor"),
				_ab("mana_supernova", "Mana Supernova", "action_turbo", 18.0, 130, 310, 320.0, "mana_nova"),
			],
		},
		"ranger": {
			"id": "ranger",
			"name": "Ranger",
			"role": "Marksman",
			"color": Color("#22C55E"),
			"max_hp": 560,
			"max_mana": 340,
			"move_speed": 350.0,
			"attack_damage": 76,
			"attack_range": 360.0,
			"abilities": [
				_ab("piercing_arrow", "Piercing Arrow", "action_primary", 3.0, 35, 115, 420.0, "pierce_arrow"),
				_ab("hawk_volley", "Hawk Volley", "action_secondary", 6.5, 55, 140, 380.0, "volley"),
				_ab("snare_trap", "Snare Trap", "action_special", 9.0, 50, 85, 300.0, "trap"),
				_ab("skyfall_snipe", "Skyfall Snipe", "action_turbo", 16.0, 100, 290, 720.0, "snipe"),
			],
		},
		"shadow": {
			"id": "shadow",
			"name": "Shadow",
			"role": "Assassin",
			"color": Color("#64748B"),
			"max_hp": 590,
			"max_mana": 320,
			"move_speed": 370.0,
			"attack_damage": 82,
			"attack_range": 120.0,
			"abilities": [
				_ab("twin_kunai", "Twin Kunai", "action_primary", 2.5, 30, 95, 280.0, "kunai"),
				_ab("smoke_veil", "Smoke Veil", "action_secondary", 8.0, 55, 40, 200.0, "smoke_stealth"),
				_ab("shadow_step", "Shadow Step", "action_special", 7.0, 50, 135, 260.0, "backstab"),
				_ab("eclipse_execute", "Eclipse Execute", "action_turbo", 15.0, 95, 320, 220.0, "execute"),
			],
		},
		"titan": {
			"id": "titan",
			"name": "Titan",
			"role": "Juggernaut",
			"color": Color("#F97316"),
			"max_hp": 920,
			"max_mana": 280,
			"move_speed": 305.0,
			"attack_damage": 86,
			"attack_range": 125.0,
			"abilities": [
				_ab("boulder_toss", "Boulder Toss", "action_primary", 4.0, 40, 105, 260.0, "boulder_toss"),
				_ab("iron_carapace", "Iron Carapace", "action_secondary", 7.5, 45, 55, 160.0, "iron_skin"),
				_ab("seismic_quake", "Seismic Quake", "action_special", 9.0, 65, 160, 240.0, "quake"),
				_ab("world_cataclysm", "World Cataclysm", "action_turbo", 18.0, 100, 280, 280.0, "cataclysm"),
			],
		},
		"frost": {
			"id": "frost",
			"name": "Frost",
			"role": "Control Mage",
			"color": Color("#06B6D4"),
			"max_hp": 580,
			"max_mana": 480,
			"move_speed": 325.0,
			"attack_damage": 52,
			"attack_range": 310.0,
			"abilities": [
				_ab("ice_shard", "Ice Shard", "action_primary", 2.5, 35, 95, 350.0, "ice_shard"),
				_ab("frost_nova", "Frost Nova", "action_secondary", 6.5, 60, 130, 240.0, "frost_nova"),
				_ab("glacial_wall", "Glacial Wall", "action_special", 10.0, 70, 70, 320.0, "glacial_wall"),
				_ab("absolute_blizzard", "Absolute Blizzard", "action_turbo", 18.0, 120, 275, 360.0, "blizzard"),
			],
		},
	}

static func _ab(id: String, ability_name: String, input_action: String, cooldown: float, mana_cost: int, damage: int, cast_range: float, effect_type: String) -> Dictionary:
	return {
		"id": id,
		"name": ability_name,
		"input_action": input_action,
		"cooldown": cooldown,
		"mana_cost": mana_cost,
		"damage": damage,
		"range": cast_range,
		"effect_type": effect_type,
	}

static func get_champion(id: String) -> Dictionary:
	var all_champs: Dictionary = get_all_champions()
	return all_champs.get(id, {}) as Dictionary

static func create_runtime_state(id: String) -> Dictionary:
	var champ: Dictionary = get_champion(id)
	if champ.is_empty():
		return {}
	return {
		"id": id,
		"name": String(champ.get("name", "")),
		"hp": int(champ.get("max_hp", 500)),
		"max_hp": int(champ.get("max_hp", 500)),
		"mana": int(champ.get("max_mana", 300)),
		"max_mana": int(champ.get("max_mana", 300)),
		"shield": 0,
		"stealthed": false,
		"cooldowns": [0.0, 0.0, 0.0, 0.0],
	}

static func can_cast(state: Dictionary, slot: int) -> bool:
	if state.is_empty() or slot < 0 or slot >= 4:
		return false
	var champ: Dictionary = get_champion(String(state.get("id", "")))
	if champ.is_empty():
		return false
	var abilities: Array = champ.get("abilities", []) as Array
	if slot >= abilities.size():
		return false
	var ab: Dictionary = abilities[slot] as Dictionary
	var cds: Array = state.get("cooldowns", [0.0, 0.0, 0.0, 0.0]) as Array
	var cd_rem: float = float(cds[slot])
	var mana: int = int(state.get("mana", 0))
	var cost: int = int(ab.get("mana_cost", 0))
	return cd_rem <= 0.001 and mana >= cost

static func cast_ability(state: Dictionary, slot: int) -> Dictionary:
	if state.is_empty() or slot < 0 or slot >= 4:
		return {"ok": false, "reason": "invalid_slot", "damage": 0, "ability": {}}
	var champ: Dictionary = get_champion(String(state.get("id", "")))
	var abilities: Array = champ.get("abilities", []) as Array
	var ab: Dictionary = abilities[slot] as Dictionary
	var cds: Array = state.get("cooldowns", [0.0, 0.0, 0.0, 0.0]) as Array
	if float(cds[slot]) > 0.001:
		return {"ok": false, "reason": "on_cooldown", "damage": 0, "ability": ab}
	var mana: int = int(state.get("mana", 0))
	var cost: int = int(ab.get("mana_cost", 0))
	if mana < cost:
		return {"ok": false, "reason": "insufficient_mana", "damage": 0, "ability": ab}

	state["mana"] = mana - cost
	cds[slot] = float(ab.get("cooldown", 1.0))
	state["cooldowns"] = cds

	var effect: String = String(ab.get("effect_type", ""))
	if effect == "dash_shield" or effect == "iron_skin":
		state["shield"] = int(state.get("shield", 0)) + 120
	elif effect == "smoke_stealth":
		state["stealthed"] = true

	return {
		"ok": true,
		"reason": "",
		"damage": int(ab.get("damage", 0)),
		"ability": ab,
	}

static func tick_cooldowns(state: Dictionary, delta: float) -> void:
	if state.is_empty() or delta <= 0.0:
		return
	var cds: Array = state.get("cooldowns", [0.0, 0.0, 0.0, 0.0]) as Array
	for i: int in range(cds.size()):
		cds[i] = maxf(0.0, float(cds[i]) - delta)
	state["cooldowns"] = cds
	var max_mana: int = int(state.get("max_mana", 300))
	var mana: int = int(state.get("mana", 0))
	state["mana"] = mini(max_mana, mana + int(ceilf(12.0 * delta)))
