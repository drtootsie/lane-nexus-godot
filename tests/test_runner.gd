extends SceneTree

const JungleShopData = preload("res://scripts/jungle_shop_data.gd")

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
