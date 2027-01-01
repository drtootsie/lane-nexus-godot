class_name ArenaMap
extends Node2D

const MapData = preload("res://scripts/map_data.gd")

signal structure_destroyed(structure_id: String, team: int)
signal match_won(winning_team: int)
signal stealth_changed(in_stealth: bool, brush_id: String)

var structures: Array[Dictionary] = []
var brushes: Array[Dictionary] = []
var player_pos: Vector2 = Vector2(280.0, 1320.0)
var player_speed: float = 340.0
var in_stealth: bool = false
var current_brush: String = ""

var _camera: Camera2D

func _ready() -> void:
	structures = MapData.create_initial_structures()
	brushes = MapData.get_stealth_brushes()

	_camera = Camera2D.new()
	_camera.zoom = Vector2(0.75, 0.75)
	_camera.position = player_pos
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(MapData.MAP_WIDTH)
	_camera.limit_bottom = int(MapData.MAP_HEIGHT)
	add_child(_camera)
	queue_redraw()

func _process(delta: float) -> void:
	var move_vec := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if move_vec.length() > 1.0:
		move_vec = move_vec.normalized()
	if move_vec.length() > 0.05:
		player_pos.x = clampf(player_pos.x + move_vec.x * player_speed * delta, 40.0, MapData.MAP_WIDTH - 40.0)
		player_pos.y = clampf(player_pos.y + move_vec.y * player_speed * delta, 40.0, MapData.MAP_HEIGHT - 40.0)
		_camera.position = player_pos
		_update_stealth_state()
		queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("action_primary"):
		attack_nearest_enemy_structure(350)

func _update_stealth_state() -> void:
	var brush_id: String = MapData.get_brush_at(player_pos)
	var next_stealth: bool = brush_id != ""
	if next_stealth != in_stealth or brush_id != current_brush:
		in_stealth = next_stealth
		current_brush = brush_id
		stealth_changed.emit(in_stealth, current_brush)

func attack_nearest_enemy_structure(damage: int) -> Dictionary:
	var best_idx: int = -1
	var best_dist: float = 280.0
	for i: int in range(structures.size()):
		var s: Dictionary = structures[i]
		if int(s.get("team", -1)) != MapData.TEAM_RED or bool(s.get("destroyed", false)):
			continue
		var pos: Vector2 = s.get("position", Vector2.ZERO) as Vector2
		var d: float = player_pos.distance_to(pos)
		if d <= best_dist and MapData.is_structure_vulnerable(s, structures):
			best_dist = d
			best_idx = i

	if best_idx == -1:
		return {"applied": 0, "destroyed": false, "blocked": false}

	var target: Dictionary = structures[best_idx]
	var res: Dictionary = MapData.damage_structure(target, damage, structures)
	if bool(res.get("destroyed", false)):
		GameState.add_score(250)
		AudioManager.play_confirm()
		structure_destroyed.emit(String(target.get("id", "")), int(target.get("team", -1)))
		var winner: int = MapData.get_winning_team(structures)
		if winner != -1:
			match_won.emit(winner)
	queue_redraw()
	return res

func _draw() -> void:
	# Arena floor
	draw_rect(Rect2(0.0, 0.0, MapData.MAP_WIDTH, MapData.MAP_HEIGHT), Color("#111827"), true)

	# Lanes
	for lane: String in MapData.LANES:
		var pts: Array[Vector2] = MapData.get_lane_waypoints(lane, MapData.TEAM_BLUE)
		draw_polyline(PackedVector2Array(pts), Color("#334155"), 88.0, true)

	# Diagonal River
	draw_line(Vector2(300.0, 150.0), Vector2(2100.0, 1450.0), Color("#0EA5E9", 0.55), 180.0, true)

	# Stealth Brushes
	for brush: Dictionary in brushes:
		var rect: Rect2 = brush.get("rect", Rect2()) as Rect2
		draw_rect(rect, Color("#10B981", 0.45), true)
		draw_rect(rect, Color("#34D399", 0.8), false, 3.0)

	# Structures
	for s: Dictionary in structures:
		if bool(s.get("destroyed", false)):
			continue
		var pos: Vector2 = s.get("position", Vector2.ZERO) as Vector2
		var team: int = int(s.get("team", MapData.TEAM_BLUE))
		var stype: String = String(s.get("type", ""))
		var col: Color = Color("#3B82F6") if team == MapData.TEAM_BLUE else Color("#EF4444")
		var radius: float = 28.0
		if stype == MapData.STRUCTURE_INHIBITOR:
			radius = 34.0
		elif stype == MapData.STRUCTURE_NEXUS:
			radius = 48.0
		draw_circle(pos, radius, col)
		var atk_range: float = float(s.get("range", 0.0))
		if atk_range > 0.0:
			draw_arc(pos, atk_range, 0.0, TAU, 36, Color(col, 0.18), 2.0)

	# Player marker
	var player_col: Color = Color("#A7F3D0", 0.55) if in_stealth else Color("#FACC15")
	draw_circle(player_pos, 22.0, player_col)
