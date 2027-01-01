class_name MapData
extends RefCounted

const TEAM_BLUE: int = 0
const TEAM_RED: int = 1

const MAP_WIDTH: float = 2400.0
const MAP_HEIGHT: float = 1600.0

const LANES: Array[String] = ["top", "mid", "bot"]

const STRUCTURE_OUTER_TOWER: String = "outer_tower"
const STRUCTURE_INNER_TOWER: String = "inner_tower"
const STRUCTURE_INHIBITOR: String = "inhibitor"
const STRUCTURE_NEXUS: String = "nexus"

static func get_lane_waypoints(lane: String, team: int) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	match lane:
		"top":
			pts = [
				Vector2(220.0, 1380.0),
				Vector2(220.0, 220.0),
				Vector2(1200.0, 200.0),
				Vector2(2180.0, 220.0),
			]
		"mid":
			pts = [
				Vector2(220.0, 1380.0),
				Vector2(760.0, 1020.0),
				Vector2(1200.0, 800.0),
				Vector2(1640.0, 580.0),
				Vector2(2180.0, 220.0),
			]
		"bot":
			pts = [
				Vector2(220.0, 1380.0),
				Vector2(1200.0, 1400.0),
				Vector2(2180.0, 1380.0),
				Vector2(2180.0, 220.0),
			]
		_:
			pts = [Vector2(220.0, 1380.0), Vector2(2180.0, 220.0)]

	if team == TEAM_RED:
		var reversed: Array[Vector2] = []
		for i: int in range(pts.size() - 1, -1, -1):
			reversed.append(pts[i])
		return reversed
	return pts

static func is_in_river(pos: Vector2) -> bool:
	# Diagonal river running from top-left (300, 150) to bottom-right (2100, 1450)
	var a := Vector2(300.0, 150.0)
	var b := Vector2(2100.0, 1450.0)
	var ab: Vector2 = b - a
	var t: float = clampf((pos - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	var closest: Vector2 = a + ab * t
	return pos.distance_to(closest) <= 95.0

static func get_stealth_brushes() -> Array[Dictionary]:
	return [
		{"id": "top_river_west", "lane": "top", "rect": Rect2(460.0, 150.0, 160.0, 90.0)},
		{"id": "top_river_east", "lane": "top", "rect": Rect2(1780.0, 150.0, 160.0, 90.0)},
		{"id": "mid_river_north", "lane": "mid", "rect": Rect2(960.0, 620.0, 140.0, 90.0)},
		{"id": "mid_river_south", "lane": "mid", "rect": Rect2(1300.0, 890.0, 140.0, 90.0)},
		{"id": "bot_river_west", "lane": "bot", "rect": Rect2(460.0, 1360.0, 160.0, 90.0)},
		{"id": "bot_river_east", "lane": "bot", "rect": Rect2(1780.0, 1360.0, 160.0, 90.0)},
	]

static func get_brush_at(pos: Vector2) -> String:
	for brush: Dictionary in get_stealth_brushes():
		var rect: Rect2 = brush.get("rect", Rect2()) as Rect2
		if rect.has_point(pos):
			return String(brush.get("id", ""))
	return ""

static func is_in_brush(pos: Vector2) -> bool:
	return get_brush_at(pos) != ""

static func create_initial_structures() -> Array[Dictionary]:
	var structures: Array[Dictionary] = []

	var blue_positions: Dictionary = {
		"top": {
			STRUCTURE_OUTER_TOWER: Vector2(220.0, 460.0),
			STRUCTURE_INNER_TOWER: Vector2(220.0, 860.0),
			STRUCTURE_INHIBITOR: Vector2(220.0, 1140.0),
		},
		"mid": {
			STRUCTURE_OUTER_TOWER: Vector2(880.0, 960.0),
			STRUCTURE_INNER_TOWER: Vector2(620.0, 1120.0),
			STRUCTURE_INHIBITOR: Vector2(420.0, 1250.0),
		},
		"bot": {
			STRUCTURE_OUTER_TOWER: Vector2(1020.0, 1390.0),
			STRUCTURE_INNER_TOWER: Vector2(680.0, 1390.0),
			STRUCTURE_INHIBITOR: Vector2(420.0, 1390.0),
		},
	}

	var red_positions: Dictionary = {
		"top": {
			STRUCTURE_OUTER_TOWER: Vector2(1380.0, 210.0),
			STRUCTURE_INNER_TOWER: Vector2(1720.0, 210.0),
			STRUCTURE_INHIBITOR: Vector2(1980.0, 210.0),
		},
		"mid": {
			STRUCTURE_OUTER_TOWER: Vector2(1520.0, 640.0),
			STRUCTURE_INNER_TOWER: Vector2(1780.0, 480.0),
			STRUCTURE_INHIBITOR: Vector2(1980.0, 350.0),
		},
		"bot": {
			STRUCTURE_OUTER_TOWER: Vector2(2180.0, 1140.0),
			STRUCTURE_INNER_TOWER: Vector2(2180.0, 740.0),
			STRUCTURE_INHIBITOR: Vector2(2180.0, 460.0),
		},
	}

	for team: int in [TEAM_BLUE, TEAM_RED]:
		var team_map: Dictionary = blue_positions if team == TEAM_BLUE else red_positions
		var team_prefix: String = "blue" if team == TEAM_BLUE else "red"
		for lane: String in LANES:
			var lane_map: Dictionary = team_map.get(lane, {}) as Dictionary
			structures.append(_make_structure("%s_%s_outer" % [team_prefix, lane], team, lane, STRUCTURE_OUTER_TOWER, 1200, 220.0, 90, 1, lane_map.get(STRUCTURE_OUTER_TOWER, Vector2.ZERO) as Vector2))
			structures.append(_make_structure("%s_%s_inner" % [team_prefix, lane], team, lane, STRUCTURE_INNER_TOWER, 1600, 240.0, 115, 2, lane_map.get(STRUCTURE_INNER_TOWER, Vector2.ZERO) as Vector2))
			structures.append(_make_structure("%s_%s_inhib" % [team_prefix, lane], team, lane, STRUCTURE_INHIBITOR, 2000, 0.0, 0, 3, lane_map.get(STRUCTURE_INHIBITOR, Vector2.ZERO) as Vector2))

		var nexus_pos: Vector2 = Vector2(220.0, 1380.0) if team == TEAM_BLUE else Vector2(2180.0, 220.0)
		structures.append(_make_structure("%s_nexus" % team_prefix, team, "base", STRUCTURE_NEXUS, 3500, 260.0, 140, 4, nexus_pos))

	return structures

static func _make_structure(id: String, team: int, lane: String, stype: String, max_hp: int, attack_range: float, damage: int, tier: int, pos: Vector2) -> Dictionary:
	return {
		"id": id,
		"team": team,
		"lane": lane,
		"type": stype,
		"hp": max_hp,
		"max_hp": max_hp,
		"range": attack_range,
		"damage": damage,
		"tier": tier,
		"position": pos,
		"destroyed": false,
	}

static func is_structure_vulnerable(structure: Dictionary, all_structures: Array[Dictionary]) -> bool:
	if bool(structure.get("destroyed", false)):
		return false
	var team: int = int(structure.get("team", TEAM_BLUE))
	var lane: String = String(structure.get("lane", ""))
	var stype: String = String(structure.get("type", ""))

	match stype:
		STRUCTURE_OUTER_TOWER:
			return true
		STRUCTURE_INNER_TOWER:
			return _is_lane_type_destroyed(team, lane, STRUCTURE_OUTER_TOWER, all_structures)
		STRUCTURE_INHIBITOR:
			return _is_lane_type_destroyed(team, lane, STRUCTURE_INNER_TOWER, all_structures)
		STRUCTURE_NEXUS:
			for lane_name: String in LANES:
				if _is_lane_type_destroyed(team, lane_name, STRUCTURE_INHIBITOR, all_structures):
					return true
			return false
		_:
			return false

static func _is_lane_type_destroyed(team: int, lane: String, stype: String, all_structures: Array[Dictionary]) -> bool:
	for s: Dictionary in all_structures:
		if int(s.get("team", -1)) == team and String(s.get("lane", "")) == lane and String(s.get("type", "")) == stype:
			return bool(s.get("destroyed", false))
	return false

static func damage_structure(structure: Dictionary, amount: int, all_structures: Array[Dictionary]) -> Dictionary:
	if amount <= 0 or bool(structure.get("destroyed", false)):
		return {"applied": 0, "destroyed": false, "blocked": false}
	if not is_structure_vulnerable(structure, all_structures):
		return {"applied": 0, "destroyed": false, "blocked": true}

	var current_hp: int = int(structure.get("hp", 0))
	var next_hp: int = maxi(0, current_hp - amount)
	var applied: int = current_hp - next_hp
	structure["hp"] = next_hp
	var just_destroyed: bool = next_hp == 0
	if just_destroyed:
		structure["destroyed"] = true
	return {"applied": applied, "destroyed": just_destroyed, "blocked": false}

static func has_super_minions(attacking_team: int, lane: String, all_structures: Array[Dictionary]) -> bool:
	var defending_team: int = TEAM_RED if attacking_team == TEAM_BLUE else TEAM_BLUE
	return _is_lane_type_destroyed(defending_team, lane, STRUCTURE_INHIBITOR, all_structures)

static func get_winning_team(all_structures: Array[Dictionary]) -> int:
	for s: Dictionary in all_structures:
		if String(s.get("type", "")) == STRUCTURE_NEXUS and bool(s.get("destroyed", false)):
			var losing_team: int = int(s.get("team", TEAM_BLUE))
			return TEAM_RED if losing_team == TEAM_BLUE else TEAM_BLUE
	return -1
