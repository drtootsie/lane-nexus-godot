class_name ChampionSelect
extends Control

const ChampionData = preload("res://scripts/champion_data.gd")

signal champion_confirmed(champion_id: String)
signal ability_cast(champion_id: String, ability_name: String, damage: int)

var selected_index: int = 0
var runtime_state: Dictionary = {}

var _title: Label = Label.new()
var _info: Label = Label.new()
var _abilities_box: VBoxContainer = VBoxContainer.new()
var _cast_log: Label = Label.new()

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(720.0, 420.0)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 28)
	vbox.add_child(_title)

	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_info)

	_abilities_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_abilities_box)

	_cast_log.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cast_log.text = "D-Pad Left/Right: Cycle Champion | A/B/X/RB: Test Abilities"
	vbox.add_child(_cast_log)

	_select_champion(0)

func _process(delta: float) -> void:
	ChampionData.tick_cooldowns(runtime_state, delta)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_left"):
		_select_champion(posmod(selected_index - 1, ChampionData.CHAMPION_IDS.size()))
	elif event.is_action_pressed("move_right"):
		_select_champion(posmod(selected_index + 1, ChampionData.CHAMPION_IDS.size()))
	else:
		for slot: int in range(ChampionData.ABILITY_ACTIONS.size()):
			var action: String = ChampionData.ABILITY_ACTIONS[slot]
			if event.is_action_pressed(action):
				_try_cast(slot)
				break

func _select_champion(idx: int) -> void:
	selected_index = idx
	var cid: String = ChampionData.CHAMPION_IDS[selected_index]
	var champ: Dictionary = ChampionData.get_champion(cid)
	runtime_state = ChampionData.create_runtime_state(cid)
	_title.text = "%s — %s" % [String(champ.get("name", "")), String(champ.get("role", ""))]
	_info.text = "HP: %d | Mana: %d | Speed: %.0f | AD: %d" % [
		int(champ.get("max_hp", 0)),
		int(champ.get("max_mana", 0)),
		float(champ.get("move_speed", 0.0)),
		int(champ.get("attack_damage", 0)),
	]
	for child: Node in _abilities_box.get_children():
		child.queue_free()
	var abilities: Array = champ.get("abilities", []) as Array
	var labels: Array[String] = ["[A]", "[B]", "[X]", "[RB]"]
	for i: int in range(abilities.size()):
		var ab: Dictionary = abilities[i] as Dictionary
		var lbl := Label.new()
		lbl.text = "%s %s — %d dmg | %d mana | %.1fs CD" % [
			labels[i],
			String(ab.get("name", "")),
			int(ab.get("damage", 0)),
			int(ab.get("mana_cost", 0)),
			float(ab.get("cooldown", 0.0)),
		]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_abilities_box.add_child(lbl)
	champion_confirmed.emit(cid)

func _try_cast(slot: int) -> void:
	var res: Dictionary = ChampionData.cast_ability(runtime_state, slot)
	if bool(res.get("ok", false)):
		var ab: Dictionary = res.get("ability", {}) as Dictionary
		var ab_name: String = String(ab.get("name", ""))
		var dmg: int = int(res.get("damage", 0))
		AudioManager.play_confirm()
		GameState.add_score(dmg)
		_cast_log.text = "Cast %s! (%d dmg | Mana %d/%d)" % [
			ab_name,
			dmg,
			int(runtime_state.get("mana", 0)),
			int(runtime_state.get("max_mana", 0)),
		]
		ability_cast.emit(String(runtime_state.get("id", "")), ab_name, dmg)
	else:
		_cast_log.text = "Cannot cast: %s" % String(res.get("reason", ""))
