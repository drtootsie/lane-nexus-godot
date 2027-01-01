class_name ShopOverlay
extends Control

const JungleShopData = preload("res://scripts/jungle_shop_data.gd")

signal item_purchased(item_id: String, remaining_gold: int)

var economy: Dictionary = {}
var camps: Array[Dictionary] = []
var runes: Array[Dictionary] = []
var selected_idx: int = 0

var _header_label: Label = Label.new()
var _items_box: VBoxContainer = VBoxContainer.new()
var _footer_label: Label = Label.new()

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	economy = JungleShopData.create_economy_state(500)
	camps = JungleShopData.create_jungle_camps()
	runes = JungleShopData.create_river_runes()

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(760.0, 440.0)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	_header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_header_label.add_theme_font_size_override("font_size", 24)
	vbox.add_child(_header_label)

	_items_box.add_theme_constant_override("separation", 4)
	vbox.add_child(_items_box)

	_footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_footer_label.text = "D-Pad Up/Down: Select | A: Buy | B: Sell Last | X: Clear Camp / Rune"
	vbox.add_child(_footer_label)

	_refresh_ui()

func _process(delta: float) -> void:
	JungleShopData.add_passive_gold(economy, delta)
	JungleShopData.tick_camps(camps, delta)
	JungleShopData.tick_runes(runes, delta)

func _unhandled_input(event: InputEvent) -> void:
	var items: Array[Dictionary] = JungleShopData.get_shop_items()
	if event.is_action_pressed("move_up"):
		selected_idx = posmod(selected_idx - 1, items.size())
		_refresh_ui()
	elif event.is_action_pressed("move_down"):
		selected_idx = posmod(selected_idx + 1, items.size())
		_refresh_ui()
	elif event.is_action_pressed("action_primary"):
		var item: Dictionary = items[selected_idx]
		var res: Dictionary = JungleShopData.buy_item(economy, String(item.get("id", "")))
		if bool(res.get("ok", false)):
			AudioManager.play_confirm()
			GameState.add_score(50)
			item_purchased.emit(String(item.get("id", "")), int(economy.get("gold", 0)))
			_footer_label.text = "Bought %s!" % String(item.get("name", ""))
		else:
			_footer_label.text = "Shop: %s" % String(res.get("reason", ""))
		_refresh_ui()
	elif event.is_action_pressed("action_secondary"):
		var inv: Array = economy.get("inventory", []) as Array
		if not inv.is_empty():
			var sell_res: Dictionary = JungleShopData.sell_item(economy, inv.size() - 1)
			_footer_label.text = "Sold item (+%d gold)" % int(sell_res.get("refund", 0))
			_refresh_ui()
	elif event.is_action_pressed("action_special"):
		if not camps.is_empty() and bool(camps[0].get("alive", false)):
			var kill_res: Dictionary = JungleShopData.damage_camp(camps[0], 9999, economy)
			_footer_label.text = "Cleared %s (+%d gold, buff: %s)" % [
				String(camps[0].get("name", "")),
				int(kill_res.get("gold_awarded", 0)),
				String(kill_res.get("buff", "")),
			]
			_refresh_ui()

func _refresh_ui() -> void:
	var inv: Array = economy.get("inventory", []) as Array
	var stats: Dictionary = economy.get("bonus_stats", {}) as Dictionary
	_header_label.text = "Item Shop | Gold: %d | Slots: %d/%d | AD+%d AP+%d HP+%d" % [
		int(economy.get("gold", 0)),
		inv.size(),
		JungleShopData.MAX_INVENTORY_SLOTS,
		int(stats.get("ad", 0)),
		int(stats.get("ap", 0)),
		int(stats.get("hp", 0)),
	]
	for child: Node in _items_box.get_children():
		child.queue_free()
	var items: Array[Dictionary] = JungleShopData.get_shop_items()
	for i: int in range(items.size()):
		var it: Dictionary = items[i]
		var prefix: String = "> " if i == selected_idx else "  "
		var lbl := Label.new()
		lbl.text = "%s%s (%dg) [%s]" % [
			prefix,
			String(it.get("name", "")),
			int(it.get("cost", 0)),
			String(it.get("category", "")),
		]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_items_box.add_child(lbl)
