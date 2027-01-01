extends SceneTree

const ChampionData = preload("res://scripts/champion_data.gd")
const JungleShopData = preload("res://scripts/jungle_shop_data.gd")
const MapData = preload("res://scripts/map_data.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	await process_frame
	for t: String in [
		"test_autoloads",
		"test_input_actions",
		"test_main_scene_instantiates",
		"test_jungle_buff_camps_and_respawn",
		"test_river_runes_pickup_and_respawn",
		"test_gold_economy_and_controller_shop",
		"test_shop_overlay_instantiates",
		"test_six_champions_and_abilities",
		"test_ability_casting_mana_and_cooldowns",
		"test_champion_select_scene_instantiates",
		"test_three_lanes_and_river",
		"test_stealth_brushes",
		"test_structures_hierarchy_and_vulnerability",
		"test_arena_map_scene_instantiates",
	]:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s" % t)
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s" % label)

func test_autoloads() -> bool:
	var gs := root.get_node_or_null("GameState")
	var am := root.get_node_or_null("AudioManager")
	assert_true(gs != null, "GameState autoload present")
	assert_true(am != null, "AudioManager autoload present")
	gs.start_new_run(42)
	assert_true(gs.run_active and gs.run_seed == 42, "GameState start_new_run works")
	return true

func test_input_actions() -> bool:
	for action: String in ["move_left", "move_right", "move_up", "move_down", "action_primary", "action_secondary", "action_special", "action_turbo", "pause"]:
		assert_true(InputMap.has_action(action), "InputMap has %s" % action)
	return true

func test_main_scene_instantiates() -> bool:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert_true(packed != null, "main.tscn loads")
	var inst := packed.instantiate()
	root.add_child(inst)
	assert_true(inst != null, "main.tscn instantiates")
	inst.queue_free()
	return true

func test_jungle_buff_camps_and_respawn() -> bool:
	var camps: Array[Dictionary] = JungleShopData.create_jungle_camps()
	var econ: Dictionary = JungleShopData.create_economy_state(500)
	assert_true(camps.size() == 4, "4 jungle buff camps defined")

	var blue: Dictionary = camps[0]
	var res: Dictionary = JungleShopData.damage_camp(blue, 600, econ)
	assert_true(bool(res.get("killed", false)), "Blue Sentinel killed")
	assert_true(int(econ.get("gold", 0)) == 620, "Gold increased by 120")
	var buffs: Dictionary = econ.get("active_buffs", {}) as Dictionary
	assert_true(buffs.has("mana_cdr"), "Blue buff granted")
	assert_true(not bool(blue.get("alive", true)), "Camp marked dead until respawn")

	JungleShopData.tick_camps(camps, 60.0)
	assert_true(bool(blue.get("alive", false)), "Camp respawns after 60s")
	return true

func test_river_runes_pickup_and_respawn() -> bool:
	var runes: Array[Dictionary] = JungleShopData.create_river_runes()
	var econ: Dictionary = JungleShopData.create_economy_state(500)
	assert_true(runes.size() == 2, "2 river rune spawns defined")

	var res: Dictionary = JungleShopData.pickup_rune(runes[0], econ)
	assert_true(bool(res.get("ok", false)), "River rune pickup succeeds")
	var buffs: Dictionary = econ.get("active_buffs", {}) as Dictionary
	assert_true(buffs.has(String(res.get("rune_type", ""))), "Rune buff applied to economy")

	var second: Dictionary = JungleShopData.pickup_rune(runes[0], econ)
	assert_true(not bool(second.get("ok", false)), "Inactive rune cannot be picked up twice")

	JungleShopData.tick_runes(runes, 45.0, 1)
	assert_true(bool(runes[0].get("active", false)), "River rune respawns after 45s")
	return true

func test_gold_economy_and_controller_shop() -> bool:
	var econ: Dictionary = JungleShopData.create_economy_state(500)
	JungleShopData.add_passive_gold(econ, 5.0, 4.0)
	assert_true(int(econ.get("gold", 0)) == 520, "Passive gold ticks accurately")

	var buy1: Dictionary = JungleShopData.buy_item(econ, "doran_blade")
	assert_true(bool(buy1.get("ok", false)), "Bought Nexus Blade (450g)")
	assert_true(int(econ.get("gold", 0)) == 70, "Remaining gold is 70g")
	var stats: Dictionary = econ.get("bonus_stats", {}) as Dictionary
	assert_true(int(stats.get("ad", 0)) == 12 and int(stats.get("hp", 0)) == 80, "Bonus stats updated")

	var fail_gold: Dictionary = JungleShopData.buy_item(econ, "swift_boots")
	assert_true(not bool(fail_gold.get("ok", false)) and String(fail_gold.get("reason", "")) == "insufficient_gold", "Blocks purchase when gold is insufficient")

	var sell1: Dictionary = JungleShopData.sell_item(econ, 0)
	assert_true(bool(sell1.get("ok", false)) and int(sell1.get("refund", 0)) == 315, "Sell refunds 70% (315g)")
	stats = econ.get("bonus_stats", {}) as Dictionary
	assert_true(int(stats.get("ad", 0)) == 0, "Bonus stats cleared after selling")

	econ["gold"] = 10000
	for i: int in range(6):
		JungleShopData.buy_item(econ, "swift_boots")
	var fail_cap: Dictionary = JungleShopData.buy_item(econ, "swift_boots")
	assert_true(not bool(fail_cap.get("ok", false)) and String(fail_cap.get("reason", "")) == "inventory_full", "Enforces 6-slot inventory cap")
	return true

func test_shop_overlay_instantiates() -> bool:
	var packed := load("res://scenes/shop_overlay.tscn") as PackedScene
	assert_true(packed != null, "shop_overlay.tscn loads")
	var inst: Control = packed.instantiate() as Control
	root.add_child(inst)
	assert_true(inst != null and not (inst.get("economy") as Dictionary).is_empty(), "ShopOverlay instantiates with economy")
	inst.queue_free()
	return true

func test_six_champions_and_abilities() -> bool:
	var expected: Array[String] = ["vanguard", "arcanist", "ranger", "shadow", "titan", "frost"]
	assert_true(ChampionData.CHAMPION_IDS.size() == 6, "Exactly 6 champions defined")
	for cid: String in expected:
		var champ: Dictionary = ChampionData.get_champion(cid)
		assert_true(not champ.is_empty(), "Champion %s exists" % cid)
		var abilities: Array = champ.get("abilities", []) as Array
		assert_true(abilities.size() == 4, "Champion %s has 4 abilities" % cid)
		for i: int in range(4):
			var ab: Dictionary = abilities[i] as Dictionary
			assert_true(String(ab.get("input_action", "")) == ChampionData.ABILITY_ACTIONS[i], "%s slot %d mapped to gamepad action" % [cid, i])
	return true

func test_ability_casting_mana_and_cooldowns() -> bool:
	var state: Dictionary = ChampionData.create_runtime_state("arcanist")
	var start_mana: int = int(state.get("mana", 0))
	assert_true(ChampionData.can_cast(state, 0), "Arcanist slot 0 ready")

	var res: Dictionary = ChampionData.cast_ability(state, 0)
	assert_true(bool(res.get("ok", false)), "Arcanist slot 0 cast succeeds")
	assert_true(int(state.get("mana", 0)) < start_mana, "Casting deducts mana")
	assert_true(not ChampionData.can_cast(state, 0), "Slot 0 is on cooldown immediately after cast")

	var blocked: Dictionary = ChampionData.cast_ability(state, 0)
	assert_true(not bool(blocked.get("ok", false)) and String(blocked.get("reason", "")) == "on_cooldown", "Recast blocked by cooldown")

	ChampionData.tick_cooldowns(state, 3.0)
	assert_true(ChampionData.can_cast(state, 0), "Slot 0 ready again after 3.0s tick")

	var shadow_state: Dictionary = ChampionData.create_runtime_state("shadow")
	ChampionData.cast_ability(shadow_state, 1)
	assert_true(bool(shadow_state.get("stealthed", false)), "Shadow Smoke Veil grants stealth")
	return true

func test_champion_select_scene_instantiates() -> bool:
	var packed := load("res://scenes/champion_select.tscn") as PackedScene
	assert_true(packed != null, "champion_select.tscn loads")
	var inst: Control = packed.instantiate() as Control
	root.add_child(inst)
	assert_true(inst != null and not (inst.get("runtime_state") as Dictionary).is_empty(), "ChampionSelect instantiates with runtime_state")
	inst.queue_free()
	return true

func test_three_lanes_and_river() -> bool:
	assert_true(MapData.LANES.size() == 3, "Has 3 lanes")
	for lane: String in ["top", "mid", "bot"]:
		var blue_pts: Array[Vector2] = MapData.get_lane_waypoints(lane, MapData.TEAM_BLUE)
		var red_pts: Array[Vector2] = MapData.get_lane_waypoints(lane, MapData.TEAM_RED)
		assert_true(blue_pts.size() >= 4, "Lane %s has waypoints" % lane)
		assert_true(blue_pts[0].is_equal_approx(red_pts[red_pts.size() - 1]), "Red waypoints reverse Blue for %s" % lane)
	assert_true(MapData.is_in_river(Vector2(1200.0, 800.0)), "Mid river center is in river")
	assert_true(not MapData.is_in_river(Vector2(220.0, 1380.0)), "Blue base is not in river")
	return true

func test_stealth_brushes() -> bool:
	var brushes: Array[Dictionary] = MapData.get_stealth_brushes()
	assert_true(brushes.size() == 6, "6 stealth brushes defined")
	var first_rect: Rect2 = brushes[0].get("rect", Rect2()) as Rect2
	var center: Vector2 = first_rect.get_center()
	assert_true(MapData.is_in_brush(center), "Center of brush is stealth")
	assert_true(MapData.get_brush_at(Vector2(220.0, 1380.0)) == "", "Base is not in brush")
	return true

func test_structures_hierarchy_and_vulnerability() -> bool:
	var structs: Array[Dictionary] = MapData.create_initial_structures()
	# 2 teams * (3 lanes * 3 structures + 1 nexus) = 20 structures
	assert_true(structs.size() == 20, "20 total structures (outer/inner/inhib per lane + nexus)")

	var red_outer: Dictionary = _find_struct(structs, "red_mid_outer")
	var red_inner: Dictionary = _find_struct(structs, "red_mid_inner")
	var red_inhib: Dictionary = _find_struct(structs, "red_mid_inhib")
	var red_nexus: Dictionary = _find_struct(structs, "red_nexus")

	assert_true(MapData.is_structure_vulnerable(red_outer, structs), "Red mid outer tower is initially vulnerable")
	assert_true(not MapData.is_structure_vulnerable(red_inner, structs), "Red mid inner tower is initially invulnerable")

	var blocked_res: Dictionary = MapData.damage_structure(red_inner, 500, structs)
	assert_true(bool(blocked_res.get("blocked", false)), "Invulnerable inner tower blocks damage")

	MapData.damage_structure(red_outer, 1200, structs)
	assert_true(bool(red_outer.get("destroyed", false)), "Outer tower destroyed")
	assert_true(MapData.is_structure_vulnerable(red_inner, structs), "Inner tower becomes vulnerable after outer falls")

	MapData.damage_structure(red_inner, 1600, structs)
	assert_true(MapData.is_structure_vulnerable(red_inhib, structs), "Inhibitor becomes vulnerable after inner falls")

	MapData.damage_structure(red_inhib, 2000, structs)
	assert_true(MapData.has_super_minions(MapData.TEAM_BLUE, "mid", structs), "Super minions enabled for Blue mid")
	assert_true(MapData.is_structure_vulnerable(red_nexus, structs), "Red Nexus becomes vulnerable after an inhibitor falls")

	MapData.damage_structure(red_nexus, 3500, structs)
	assert_true(MapData.get_winning_team(structs) == MapData.TEAM_BLUE, "Blue wins when Red Nexus is destroyed")
	return true

func test_arena_map_scene_instantiates() -> bool:
	var packed := load("res://scenes/arena_map.tscn") as PackedScene
	assert_true(packed != null, "arena_map.tscn loads")
	var inst: Node2D = packed.instantiate() as Node2D
	root.add_child(inst)
	assert_true(inst != null and inst.get("structures").size() == 20, "ArenaMap instantiates with 20 structures")
	inst.queue_free()
	return true

func _find_struct(structs: Array[Dictionary], id: String) -> Dictionary:
	for s: Dictionary in structs:
		if String(s.get("id", "")) == id:
			return s
	return {}
