extends Node2D
# One script runs all five story levels AND the endless mode. GameState says what to start.

const InputSetup = preload("res://scripts/input_setup.gd")
const GameState = preload("res://scripts/game_state.gd")
const DialogueBox = preload("res://scripts/dialogue_box.gd")
const Fx = preload("res://scripts/fx.gd")

@export var scene_normal: PackedScene
@export var scene_fast: PackedScene
@export var scene_brute: PackedScene
@export var scene_boss: PackedScene
@export var scene_storm: PackedScene
@export var scene_titan: PackedScene
@export var coin_scene: PackedScene
@export var coins_per_villain := 3
@export var heal_after_wave := 35
@export_file("*.tscn") var menu_scene := "res://scenes/main_menu.tscn"
@export_file("*.tscn") var cutscene_scene := "res://scenes/cutscene.tscn"

# ---------------------------------------------------------------------------
# LEVEL DATA - edit freely! Each level has 3 waves.
#   story : what Gorm says when the level starts
#   waves : which villains appear + what the Healer says before that wave
#   glows : flickering lights  [x, y, scale_x, scale_y, alpha, color]
# ---------------------------------------------------------------------------
const LEVELS := [
	{
		"name": "The Lantern Market",
		"bg": "res://assets/backgrounds/level_1.png",
		"ambient": "dust",
		"glows": [
			[535, 250, 2.6, 2.6, 0.75, Color(1.0, 0.62, 0.30)],
			[899, 238, 2.4, 2.4, 0.70, Color(1.0, 0.62, 0.30)],
			[620, 575, 3.4, 0.55, 0.50, Color(1.0, 0.55, 0.25)],
		],
		"story": [
			"The Lantern Market. The busiest street in Voltara, now silent and violet. The Dread's first victims still wander here.",
			"These purple Dreadlings are its basic servants. Start here, Arguz.",
		],
		"waves": [
			{"kinds": ["normal"], "tips": [
				"Welcome, Arguz! I'm the Healer. I'll patch you up between waves.",
				"J is a quick swing (tap it for a combo), K is your heavy slam, and L is a dash that dodges attacks.",
				"Villains roll at you and throw purple orbs. Jump them, dash through them, or smash them!",
			]},
			{"kinds": ["normal", "normal"], "tips": [
				"Two Dreadlings! After every wave you can spend coins in my shop.",
				"Tip: after a roll the villain is dizzy. Hit him then!",
			]},
			{"kinds": ["normal", "fast"], "tips": [
				"A quick little one joins them. Don't let them corner you.",
				"Tip: your heavy slam sends a shockwave along the ground. It hits from far away and breaks orbs!",
			]},
		],
	},
	{
		"name": "The Drowned Swamp",
		"bg": "res://assets/backgrounds/level_2.png",
		"ambient": "fireflies",
		"glows": [[576, 420, 5.0, 1.2, 0.22, Color(0.3, 0.9, 0.9)]],
		"story": [
			"The Drowned Swamp. Cold, dark water, and fast little Skitters hiding in the fog.",
			"Keep your feet dry, if you can.",
		],
		"waves": [
			{"kinds": ["fast"], "tips": [
				"Skitters are fast and fragile. Hit them before they hit you.",
				"Tip: a quick combo is best against small targets.",
				"Careful! The longer a villain lives, the more it EVOLVES into something stronger. Watch the gold bar under its health bar.",
			]},
			{"kinds": ["fast", "fast"], "tips": [
				"Two Skitters this time. Keep moving!",
				"Tip: dash through their rolls, then counter-attack.",
			]},
			{"kinds": ["fast", "normal", "fast"], "tips": [
				"Three at once! Use the shockwave to hit them from afar.",
				"Tip: with your back to a wall, they can only come from one side.",
			]},
		],
	},
	{
		"name": "The Ember Cliffs",
		"bg": "res://assets/backgrounds/level_3.png",
		"ambient": "embers",
		"glows": [
			[180, 610, 4.5, 0.9, 0.50, Color(1.0, 0.5, 0.1)],
			[990, 300, 2.2, 2.2, 0.28, Color(1.0, 0.55, 0.15)],
		],
		"story": [
			"The Ember Cliffs. The Dread woke the sleeping volcano, and even the stone burns now.",
			"The big orange Brutes love the heat. Don't fight them toe to toe.",
			"And here the Dread teaches its servants a new trick: they can merge into something worse.",
		],
		"waves": [
			{"kinds": ["normal", "normal"], "tips": [
				"The ground is hot, but the Dreadlings don't mind. Two of them!",
				"Tip: save your dash for the orbs.",
				"New danger: villains can FUSE! Two of them glow and rush together to become something bigger. Kill one before they meet!",
			]},
			{"kinds": ["brute"], "tips": [
				"A Brute! Slow, but every hit hurts.",
				"Tip: combo, then dash away. Never trade blows.",
			]},
			{"kinds": ["brute", "fast"], "tips": [
				"A Brute and a Skitter. Take out the fast one first!",
				"Tip: use the shockwave on the Skitter while you dodge the Brute.",
			]},
		],
	},
	{
		"name": "The Crystal Caverns",
		"bg": "res://assets/backgrounds/level_4.png",
		"ambient": "sparkles",
		"glows": [
			[180, 420, 3.0, 3.0, 0.22, Color(0.8, 0.4, 1.0)],
			[930, 420, 3.0, 3.0, 0.22, Color(0.8, 0.4, 1.0)],
			[576, 575, 6.0, 0.7, 0.30, Color(0.7, 0.3, 1.0)],
		],
		"story": [
			"The Crystal Caverns. The fallen star's glow lives in these crystals.",
			"The Dread is stronger the deeper we go. Stay sharp.",
		],
		"waves": [
			{"kinds": ["normal", "fast", "fast"], "tips": [
				"The crystals hum with the star's power. Three Dreadlings ahead.",
				"Tip: orbs glow in the dark. Watch for them.",
			]},
			{"kinds": ["brute", "normal"], "tips": [
				"A Brute and a Dreadling. Split their attention.",
				"Tip: if you're hurting, buy more health in my shop!",
			]},
			{"kinds": ["brute", "brute"], "tips": [
				"Two Brutes. This is a real test.",
				"Tip: walls, dashes and shockwaves. You've got this!",
			]},
		],
	},
	{
		"name": "The Thunder Arena",
		"bg": "res://assets/backgrounds/level_5.png",
		"ambient": "ash",
		"glows": [
			[190, 500, 2.8, 2.8, 0.70, Color(1.0, 0.45, 0.15)],
			[962, 500, 2.8, 2.8, 0.70, Color(1.0, 0.45, 0.15)],
			[576, 600, 6.0, 0.6, 0.25, Color(1.0, 0.25, 0.1)],
		],
		"story": [
			"The Thunder Arena. Where it all began, and where it must end.",
			"I can feel the Crimson Dread waiting in the center. This is it, Arguz.",
		],
		"waves": [
			{"kinds": ["brute", "fast"], "tips": [
				"We're in the Arena. The Crimson Dread is close.",
				"A Brute and a Skitter first. Stay sharp.",
			]},
			{"kinds": ["normal", "normal", "fast"], "tips": [
				"Three more. Then we face the boss.",
				"Spend your coins now. You'll need every upgrade!",
			]},
			{"kinds": ["boss"], "tips": [
				"This is it. The Crimson Dread!",
				"Watch for three orbs at once and three slime puddles. He gets angry at half health. I believe in you, Arguz!",
			]},
		],
	},
]

# Short hints the Healer shouts during a fight.
const ROLL_TIPS := ["He's rolling! Jump over him or dash through!", "Roll incoming! Dash!", "Hop over the roll, then hit him!"]
const ORB_TIPS := ["An orb! Smash it with your hammer or dash through it!", "Jump the orb, or hit it away!", "Orb coming! Dash through it!"]
const SLIME_TIPS := ["Slime! Jump over the puddles!", "Watch your feet! That slime burns.", "Move! Puddles are landing around you."]
const LOW_HEALTH_TIP := "You're hurt! Stay mobile. I'll heal you when the wave is over."

# Which two forms fuse into which (the pair is sorted alphabetically). Edit freely!
const FUSION := {
	"normal+normal": "brute",
	"fast+fast": "storm",
	"fast+normal": "storm",
	"brute+brute": "titan",
	"brute+storm": "titan",
	"storm+storm": "titan",
}
const MERGE_RANGE := 380.0     # villains this close can start to fuse
const MERGE_TIME := 1.6        # seconds of warning before the fusion happens
# Per story level: can villains merge? how many seconds until they evolve (0 = never)?
const FUSION_RULES := [
	{"merge": false, "evolve": 0.0},
	{"merge": false, "evolve": 45.0},
	{"merge": true, "evolve": 42.0},
	{"merge": true, "evolve": 34.0},
	{"merge": true, "evolve": 28.0},
]
const FUSE_TIPS := ["They're merging! Hit one before they meet!", "Fusion! Break them up!", "Stop them from joining!"]
const EVOLVE_TIPS := ["It's evolving! Finish it fast!", "It's changing! Hit it now!", "Don't let it evolve!"]
const BOSS_TITLES := ["THE CRIMSON DREAD", "THE DREAD KING", "THE ENDLESS DREAD"]
const BOSS_SUBTITLES := ["Master of the Fallen Star", "Ruler of the Endless Night", "Devourer of Arenas"]
const ENDLESS_TIPS := [
	"Don't get greedy. Hit, then dash away.",
	"Spend your coins! Every upgrade helps.",
	"Smash orbs with your slam, and let the shockwave do the work.",
	"Fight near a wall so they can only come from one side.",
	"Brutes are slow. Combo, then dash out.",
	"Take a breath between waves. The Dread never tires, but you do.",
]

var endless := false
var level := 0               # story level index
var bg_level := 0            # which level's look is on screen (endless cycles through all five)
var wave := 0                # story: waves started in this level (= waves cleared, between waves)
var endless_n := 0           # endless: waves started so far
var alive := 0
var finished := false
var last_tip_ms := -100000
var low_tip_said := false
var coins := 0
var wave_start_coins := 0
var lightning_left := 6.0
var fusions: Array = []
var fusion_check_left := 1.5
var fusion_cfg := {"merge": false, "evolve": 0.0}
var cur_hp_mult := 1.0
var cur_speed_mult := 1.0
var fuse_tip_ms := -100000
var healer_portrait: Texture2D
var gorm_portrait: Texture2D

@onready var player = $Player
@onready var camera: Camera2D = $Camera2D
@onready var player_bar: ProgressBar = $HUD/PlayerBar
@onready var dash_bar: ProgressBar = $HUD/DashBar
@onready var wave_label: Label = $HUD/WaveLabel
@onready var level_label: Label = $HUD/LevelNameLabel
@onready var enemy_label: Label = $HUD/EnemyLabel
@onready var message_label: Label = $HUD/MessageLabel
@onready var title_label: Label = $HUD/LevelTitle
@onready var subtitle_label: Label = $HUD/LevelSubtitle
@onready var boss_name: Label = $HUD/BossName
@onready var boss_subtitle: Label = $HUD/BossSubtitle
@onready var bar_top: ColorRect = $HUD/BarTop
@onready var bar_bottom: ColorRect = $HUD/BarBottom
@onready var fade: ColorRect = $HUD/Fade
@onready var flash: ColorRect = $HUD/Flash
@onready var dialogue = $HUD/Dialogue
@onready var shop = $Shop
@onready var coin_label: Label = $HUD/CoinLabel
@onready var background_art: Sprite2D = $BackgroundArt
@onready var glow_nodes: Array = [$LanternGlow1, $LanternGlow2, $FloorGlow]
@onready var spawn_left: Marker2D = $SpawnLeft
@onready var spawn_right: Marker2D = $SpawnRight
@onready var npc_cheer = $NpcCheer
@onready var npc_healer = $NpcHealer
@onready var sfx = $Sfx


func _ready() -> void:
	Engine.time_scale = 1.0
	InputSetup.ensure_actions()
	endless = GameState.mode() == "endless"
	if endless:
		endless_n = GameState.endless_wave()
		bg_level = (endless_n / 5) % LEVELS.size()
	else:
		level = clampi(GameState.level(), 0, LEVELS.size() - 1)
		wave = clampi(GameState.wave(), 0, GameState.WAVES_PER_LEVEL - 1)
		bg_level = level
	coins = GameState.coins()
	healer_portrait = DialogueBox.atlas("res://assets/sprites/processed/npc_blue.png", Rect2(110, 60, 260, 260))
	gorm_portrait = DialogueBox.atlas("res://assets/sprites/processed/npc_green.png", Rect2(40, 45, 170, 170))
	_setup_level()
	sfx.play_music("arena")
	_update_coin_label()
	player.apply_upgrades(GameState.upgrade_level("health"), GameState.upgrade_level("slam"), GameState.upgrade_level("dash"))
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	_on_player_health_changed(player.health, player.max_health)
	shop.buy_requested.connect(_on_shop_buy)
	shop.closed.connect(_on_shop_closed)
	message_label.text = ""
	_update_enemy_label()
	_update_wave_label()
	# fade in + title card
	fade.color.a = 1.0
	create_tween().tween_property(fade, "color:a", 0.0, 0.8)
	var show_card := (endless and endless_n % 5 == 0) or (not endless and wave == 0)
	title_label.modulate.a = 0.0
	subtitle_label.modulate.a = 0.0
	if show_card:
		title_label.text = String(LEVELS[bg_level]["name"]).to_upper()
		if endless:
			subtitle_label.text = "Endless Mode - Wave %d" % (endless_n + 1)
		else:
			subtitle_label.text = "Level %d of %d" % [level + 1, LEVELS.size()]
		var tw := create_tween()
		tw.tween_property(title_label, "modulate:a", 1.0, 0.6)
		tw.parallel().tween_property(subtitle_label, "modulate:a", 1.0, 0.6)
		tw.tween_interval(1.6)
		tw.tween_property(title_label, "modulate:a", 0.0, 0.6)
		tw.parallel().tween_property(subtitle_label, "modulate:a", 0.0, 0.6)
	get_tree().create_timer(2.6 if show_card else 1.0).timeout.connect(_begin_wave_talk)


func _process(delta: float) -> void:
	dash_bar.value = player.dash_ratio() * 100.0
	if not finished and not player.frozen:
		_fusion_tick(delta)
	if bg_level == 4 and not finished:
		lightning_left -= delta
		if lightning_left <= 0.0:
			lightning_left = randf_range(7.0, 13.0)
			_lightning()


# ---------- level look ----------

func _setup_level() -> void:
	var data: Dictionary = LEVELS[bg_level]
	background_art.texture = load(data["bg"])
	var glows: Array = data["glows"]
	for i in glow_nodes.size():
		var g: Sprite2D = glow_nodes[i]
		if i < glows.size():
			var cfg: Array = glows[i]
			g.visible = true
			g.position = Vector2(cfg[0], cfg[1])
			g.scale = Vector2(cfg[2], cfg[3])
			g.set("base_scale", g.scale)
			g.set("base_alpha", cfg[4])
			var c: Color = cfg[5]
			g.modulate = Color(c.r, c.g, c.b, cfg[4])
		else:
			g.visible = false
	_make_ambient(data["ambient"])


func _make_ambient(kind: String) -> void:
	var p := CPUParticles2D.new()
	p.z_index = 6
	p.position = Vector2(576, 324)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(600, 340)
	p.texture = Fx.soft_dot()
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	var fade_ramp := Gradient.new()
	fade_ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	fade_ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	p.color_ramp = fade_ramp
	match kind:
		"dust":
			p.amount = 40
			p.lifetime = 8.0
			p.initial_velocity_min = 4.0
			p.initial_velocity_max = 14.0
			p.scale_amount_min = 0.15
			p.scale_amount_max = 0.35
			p.color = Color(0.85, 0.7, 1.0, 0.5)
		"fireflies":
			p.amount = 26
			p.lifetime = 6.0
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 28.0
			p.scale_amount_min = 0.2
			p.scale_amount_max = 0.45
			p.color = Color(0.5, 1.0, 0.85, 0.9)
		"embers":
			p.amount = 55
			p.lifetime = 4.0
			p.direction = Vector2(0.3, -1)
			p.spread = 25.0
			p.gravity = Vector2(0, -20)
			p.initial_velocity_min = 40.0
			p.initial_velocity_max = 90.0
			p.scale_amount_min = 0.12
			p.scale_amount_max = 0.3
			p.color = Color(1.0, 0.55, 0.15, 0.9)
		"sparkles":
			p.amount = 45
			p.lifetime = 3.0
			p.initial_velocity_min = 5.0
			p.initial_velocity_max = 20.0
			p.scale_amount_min = 0.1
			p.scale_amount_max = 0.3
			p.color = Color(0.9, 0.6, 1.0, 0.9)
		_:
			p.amount = 60
			p.lifetime = 6.0
			p.gravity = Vector2(20, 30)
			p.initial_velocity_min = 10.0
			p.initial_velocity_max = 30.0
			p.scale_amount_min = 0.1
			p.scale_amount_max = 0.25
			p.color = Color(1.0, 0.35, 0.2, 0.8)
	p.preprocess = p.lifetime
	add_child(p)
	p.emitting = true


func _lightning() -> void:
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.5, 0.04)
	tw.tween_property(flash, "color:a", 0.0, 0.12)
	tw.tween_property(flash, "color:a", 0.35, 0.04)
	tw.tween_property(flash, "color:a", 0.0, 0.3)
	sfx.play("thunder")
	Fx.shake(get_tree(), 4.0, 0.25)


func _update_wave_label() -> void:
	if endless:
		wave_label.text = "Endless - Wave %d" % maxi(endless_n, 1)
		level_label.text = "%s   |   Best: %d" % [LEVELS[bg_level]["name"], GameState.best_endless()]
	else:
		wave_label.text = "Level %d - Wave %d/%d" % [level + 1, mini(wave + 1, GameState.WAVES_PER_LEVEL), GameState.WAVES_PER_LEVEL]
		level_label.text = LEVELS[level]["name"]


# ---------- dialogue ----------

func _entries(who: String, portrait: Texture2D, lines: Array) -> Array:
	var out: Array = []
	for l in lines:
		out.append({"name": who, "text": l, "portrait": portrait})
	return out


func _begin_wave_talk() -> void:
	if finished:
		return
	var entries: Array = []
	if endless:
		var n := endless_n + 1
		if endless_n == 0:
			entries.append_array(_entries("Gorm", gorm_portrait, [
				"Endless Mode! The Dread never stops coming. How long can you last?",
			]))
			entries.append_array(_entries("Healer", healer_portrait, [
				"I'll open my shop after every wave. Every fifth wave, the world changes. Every tenth, a boss arrives!",
			]))
		elif n % 10 == 0:
			entries.append_array(_entries("Healer", healer_portrait, ["A boss is coming! Brace yourself, Arguz!"]))
		elif n % 3 == 0:
			entries.append_array(_entries("Healer", healer_portrait, [ENDLESS_TIPS.pick_random()]))
		if entries.is_empty():
			_start_wave()
			return
	else:
		var data: Dictionary = LEVELS[level]
		if wave == 0:
			entries.append_array(_entries("Gorm", gorm_portrait, data["story"]))
		var tips: Array = data["waves"][wave]["tips"]
		entries.append_array(_entries("Healer", healer_portrait, tips))
	dialogue.finished.connect(_start_wave, CONNECT_ONE_SHOT)
	dialogue.show_dialogue("", entries, null)


# ---------- waves ----------

func _scene_for(kind: String) -> PackedScene:
	match kind:
		"fast":
			return scene_fast
		"brute":
			return scene_brute
		"boss":
			return scene_boss
		"storm":
			return scene_storm
		"titan":
			return scene_titan
		_:
			return scene_normal


## Endless mode: builds wave n on the fly. More villains, tougher mix, a boss every 10th wave.
func _endless_kinds(n: int) -> Array:
	if n % 10 == 0:
		var boss_wave: Array = ["boss"]
		if n >= 20:
			boss_wave.append_array(["fast", "fast"])
		return boss_wave
	var count := clampi(1 + (n + 1) / 2, 2, 6)
	var kinds: Array = []
	var brutes := 0
	for i in count:
		var r := randf()
		if n >= 4 and brutes < 2 and r < minf(0.15 + 0.02 * n, 0.4):
			kinds.append("brute")
			brutes += 1
		elif r < 0.55:
			kinds.append("fast")
		else:
			kinds.append("normal")
	return kinds


func _start_wave() -> void:
	if finished:
		return
	var kinds: Array
	var hp_mult: float
	var speed_mult: float
	if endless:
		endless_n += 1
		kinds = _endless_kinds(endless_n)
		hp_mult = minf(1.0 + 0.06 * endless_n, 5.0)
		speed_mult = minf(1.0 + 0.015 * endless_n, 1.8)
	else:
		var index := wave
		wave += 1
		kinds = LEVELS[level]["waves"][index]["kinds"]
		var progress := level * GameState.WAVES_PER_LEVEL + wave   # 1..15
		hp_mult = 1.0 + 0.04 * progress
		speed_mult = 1.0 + 0.02 * progress
	cur_hp_mult = hp_mult
	cur_speed_mult = speed_mult
	fusion_cfg = _fusion_settings()
	low_tip_said = false
	wave_start_coins = coins
	_update_wave_label()
	var has_boss := kinds.has("boss")
	if not has_boss:
		message_label.text = "Wave %d" % (endless_n if endless else wave)
	var boss_node = null
	var i := 0
	for kind in kinds:
		var v = _make_villain(kind)
		if v.is_boss:
			if endless:
				v.max_health = int(v.max_health * (1.0 + 0.5 * (endless_n / 10 - 1)))
			boss_node = v
		var base: Vector2 = (spawn_right if (i % 2 == 1 or v.is_boss) else spawn_left).position
		v.position = base + Vector2(randf_range(-30.0, 30.0), 0.0)
		add_child(v)
		_wire_villain(v)
		alive += 1
		i += 1
	_update_enemy_label()
	if boss_node != null:
		_boss_intro(boss_node)
	else:
		get_tree().create_timer(1.4).timeout.connect(_clear_message)


# ---------- making villains (also used by fusion and evolution) ----------

func _make_villain(kind: String):
	var v = _scene_for(kind).instantiate()
	if not v.is_boss:
		v.max_health = int(v.max_health * cur_hp_mult)
		v.run_speed *= cur_speed_mult
	var evolve_secs: float = fusion_cfg["evolve"]
	if evolve_secs > 0.0 and v.evolves_to != "":
		v.evolve_enabled = true
		v.evolve_time = evolve_secs
	return v


func _wire_villain(v) -> void:
	v.died.connect(_on_villain_died)
	v.action_started.connect(_on_villain_action)
	v.evolve_requested.connect(_on_evolve_requested)


## Story levels use FUSION_RULES; endless mode starts evolving at wave 3 and fusing at wave 5.
func _fusion_settings() -> Dictionary:
	if endless:
		return {"merge": endless_n >= 5, "evolve": maxf(22.0, 48.0 - endless_n) if endless_n >= 3 else 0.0}
	return FUSION_RULES[clampi(level, 0, FUSION_RULES.size() - 1)]


# ---------- fusion: two villains merge into a stronger one ----------

func _fusion_tick(delta: float) -> void:
	for f in fusions.duplicate():
		var a = f["a"]
		var b = f["b"]
		if not _villain_alive(a) or not _villain_alive(b):
			_cancel_fusion(f)
			continue
		f["t"] += delta
		var line: Line2D = f["line"]
		line.points = PackedVector2Array([a.global_position + Vector2(0.0, -60.0), b.global_position + Vector2(0.0, -60.0)])
		line.width = 4.0 + 3.0 * sin(f["t"] * 14.0)
		if f["t"] >= MERGE_TIME:
			_complete_fusion(f)
	if not fusion_cfg["merge"] or not fusions.is_empty():
		return
	fusion_check_left -= delta
	if fusion_check_left > 0.0:
		return
	fusion_check_left = 0.6
	var candidates: Array = []
	for v in get_tree().get_nodes_in_group("villain"):
		if v.can_start_merge():
			candidates.append(v)
	for i in candidates.size():
		for j in range(i + 1, candidates.size()):
			var a = candidates[i]
			var b = candidates[j]
			if FUSION.has(_fusion_key(a.kind, b.kind)) and a.global_position.distance_to(b.global_position) <= MERGE_RANGE and randf() < 0.5:
				_start_fusion(a, b)
				return


func _fusion_key(kind_a: String, kind_b: String) -> String:
	var ks: Array = [kind_a, kind_b]
	ks.sort()
	return "%s+%s" % [ks[0], ks[1]]


func _villain_alive(v) -> bool:
	return is_instance_valid(v) and v.is_alive()


func _start_fusion(a, b) -> void:
	a.begin_merge(b)
	b.begin_merge(a)
	var line := Line2D.new()
	line.z_index = 30
	line.width = 5.0
	line.default_color = Color(1.0, 0.5, 1.0, 0.9)
	add_child(line)
	fusions.append({"a": a, "b": b, "t": 0.0, "line": line})
	sfx.play("fuse")
	var now := Time.get_ticks_msec()
	if now - fuse_tip_ms > 6000 and not dialogue.is_open():
		fuse_tip_ms = now
		npc_healer.say(FUSE_TIPS.pick_random(), 3.0)


func _cancel_fusion(f: Dictionary) -> void:
	fusions.erase(f)
	if is_instance_valid(f["line"]):
		f["line"].queue_free()
	for k in ["a", "b"]:
		var v = f[k]
		if _villain_alive(v):
			v.cancel_merge()


func _complete_fusion(f: Dictionary) -> void:
	var a = f["a"]
	var b = f["b"]
	fusions.erase(f)
	if is_instance_valid(f["line"]):
		f["line"].queue_free()
	var result_kind: String = FUSION[_fusion_key(a.kind, b.kind)]
	var v = _make_villain(result_kind)
	var pct := float(a.health + b.health) / float(a.max_health + b.max_health)
	var spot: Vector2 = (a.position + b.position) * 0.5
	v.position = spot
	var colors: Array = [a.puff_color, b.puff_color]
	a.queue_free()
	b.queue_free()
	add_child(v)
	_wire_villain(v)
	v.health = int(ceil(v.max_health * clampf(0.45 + 0.55 * pct, 0.3, 1.0)))
	v._update_bar()
	v.merge_cooldown = 8.0
	alive -= 1
	_update_enemy_label()
	Fx.puff(self, spot + Vector2(0.0, -70.0), colors[0], 1.4)
	Fx.puff(self, spot + Vector2(0.0, -70.0), colors[1], 1.4)
	Fx.shake(get_tree(), 9.0, 0.4)
	sfx.play("roar")
	Fx.number(self, spot + Vector2(-50.0, -190.0), "FUSION!", Color(1.0, 0.5, 1.0), 40)


# ---------- evolution: villains that live too long grow stronger ----------

func _on_evolve_requested(v) -> void:
	if finished or not _villain_alive(v):
		return
	v.begin_evolve()
	sfx.play("evolve")
	Fx.number(self, v.global_position + Vector2(-40.0, -170.0), "EVOLVING!", Color(1.0, 0.9, 0.35), 34)
	var now := Time.get_ticks_msec()
	if now - fuse_tip_ms > 6000 and not dialogue.is_open():
		fuse_tip_ms = now
		npc_healer.say(EVOLVE_TIPS.pick_random(), 3.0)
	get_tree().create_timer(0.9).timeout.connect(_finish_evolve.bind(v))


func _finish_evolve(old) -> void:
	if finished or not _villain_alive(old):
		return
	var pct := float(old.health) / float(old.max_health)
	var spot: Vector2 = old.position
	var color: Color = old.puff_color
	var new_kind: String = old.evolves_to
	old.queue_free()
	var v = _make_villain(new_kind)
	v.position = spot
	add_child(v)
	_wire_villain(v)
	v.health = int(ceil(v.max_health * clampf(pct + 0.25, 0.3, 1.0)))
	v._update_bar()
	Fx.puff(self, spot + Vector2(0.0, -70.0), color, 1.4)
	Fx.shake(get_tree(), 7.0, 0.35)
	sfx.play("roar")
	Fx.number(self, spot + Vector2(-50.0, -190.0), "EVOLVED!", Color(1.0, 0.9, 0.35), 38)


# ---------- boss intro ----------

## The boss crashes down from the sky while the camera zooms in and a name card appears.
func _boss_intro(boss) -> void:
	var title_index := 0
	if endless:
		title_index = (endless_n / 10 - 1) % BOSS_TITLES.size()
	boss_name.text = BOSS_TITLES[title_index]
	boss_subtitle.text = BOSS_SUBTITLES[title_index]
	player.frozen = true
	for v in get_tree().get_nodes_in_group("villain"):
		v.frozen = true
	boss.position = Vector2(spawn_right.position.x, -320.0)
	# cinematic bars + camera zoom toward the landing spot
	var cam_target := Vector2(minf(boss.position.x, 690.0), 360.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(bar_top, "position:y", 0.0, 0.5)
	tw.tween_property(bar_bottom, "position:y", 648.0 - 78.0, 0.5)
	tw.tween_property(camera, "zoom", Vector2(1.25, 1.25), 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(camera, "position", cam_target, 1.2).set_trans(Tween.TRANS_SINE)
	var seq := create_tween()
	seq.tween_interval(1.5)
	seq.tween_callback(_boss_landed.bind(boss))
	seq.tween_interval(2.6)
	seq.tween_callback(_boss_intro_end.bind(boss))


func _boss_landed(boss) -> void:
	if not is_instance_valid(boss):
		return
	sfx.play("roar")
	Fx.shake(get_tree(), 14.0, 0.6)
	Fx.puff(self, boss.global_position + Vector2(0.0, -10.0), Color(0.85, 0.25, 0.2), 1.8)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(boss_name, "modulate:a", 1.0, 0.4)
	tw.tween_property(boss_subtitle, "modulate:a", 1.0, 0.6)


func _boss_intro_end(boss) -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(boss_name, "modulate:a", 0.0, 0.4)
	tw.tween_property(boss_subtitle, "modulate:a", 0.0, 0.4)
	tw.tween_property(bar_top, "position:y", -80.0, 0.5)
	tw.tween_property(bar_bottom, "position:y", 648.0, 0.5)
	tw.tween_property(camera, "zoom", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(camera, "position", Vector2(576.0, 324.0), 0.6).set_trans(Tween.TRANS_SINE)
	player.frozen = false
	for v in get_tree().get_nodes_in_group("villain"):
		v.frozen = false
	message_label.text = ""


func _clear_message() -> void:
	if not finished:
		message_label.text = ""


func _update_enemy_label() -> void:
	enemy_label.text = "Enemies left: %d" % alive


func _on_villain_died(villain) -> void:
	var drops: int = coins_per_villain * (5 if villain.is_boss else int(villain.coin_multiplier))
	if endless:
		drops += endless_n / 10
	for i in drops:
		var c = coin_scene.instantiate()
		c.position = villain.position + Vector2(randf_range(-30.0, 30.0), -70.0)
		c.collected.connect(_on_coin_collected)
		add_child.call_deferred(c)
	alive -= 1
	_update_enemy_label()
	if alive <= 0 and not finished:
		_wave_cleared()


func _on_coin_collected(value: int) -> void:
	coins += value
	GameState.set_coins(coins)
	_update_coin_label()


func _update_coin_label() -> void:
	coin_label.text = "Coins: %d" % coins


func _wave_cleared() -> void:
	if endless:
		GameState.set_endless_wave(endless_n)
		GameState.record_endless(endless_n)
		GameState.set_coins(coins)
		message_label.text = "Wave %d cleared!" % endless_n
		_wave_cleared_effects()
		return
	var level_done := wave >= GameState.WAVES_PER_LEVEL
	if level_done and level >= LEVELS.size() - 1:
		_victory()
		return
	if level_done:
		GameState.set_position(level + 1, 0)
		GameState.unlock_level(level + 1)
	else:
		GameState.set_position(level, wave)
	GameState.set_coins(coins)
	GameState.save()
	message_label.text = "LEVEL COMPLETE!" if level_done else "Wave cleared!"
	_wave_cleared_effects()


func _wave_cleared_effects() -> void:
	sfx.play("wave_clear")
	sfx.play("heal", -3.0)
	npc_cheer.cheer(2.5)
	npc_healer.cheer(2.5)
	player.heal(heal_after_wave)
	_popup("+%d HP" % heal_after_wave, player.global_position + Vector2(-30.0, -190.0))
	get_tree().create_timer(2.2).timeout.connect(_open_shop)


func _open_shop() -> void:
	if finished:
		return
	_clear_message()
	shop.open_shop(coins)


func _on_shop_buy(kind: String) -> void:
	var lvl := GameState.upgrade_level(kind)
	var cost := GameState.cost(kind)
	if lvl >= GameState.max_upgrade(kind) or coins < cost:
		sfx.play("deny")
		return
	coins -= cost
	GameState.set_coins(coins)
	GameState.add_upgrade(kind)
	player.buy_upgrade(kind)
	sfx.play("coin")
	sfx.play("heal", -4.0)
	_update_coin_label()
	shop.refresh(coins)


func _on_shop_closed() -> void:
	GameState.set_coins(coins)
	GameState.save()
	if endless:
		if endless_n % 5 == 0:
			_next_level()          # new biome every 5 waves: reload with the next look
		else:
			_begin_wave_talk()
	elif wave >= GameState.WAVES_PER_LEVEL:
		_next_level()
	else:
		_begin_wave_talk()


func _next_level() -> void:
	finished = true
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.7)
	tw.tween_callback(get_tree().reload_current_scene)


func _victory() -> void:
	finished = true
	GameState.set_coins(coins)
	GameState.unlock_endless()
	GameState.clear_save()
	message_label.text = "VICTORY!"
	sfx.play("victory")
	npc_cheer.cheer(999.0)
	npc_healer.cheer(999.0)
	get_tree().create_timer(3.0).timeout.connect(_go_to_ending)


func _go_to_ending() -> void:
	GameState.set_cutscene("ending")
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.8)
	tw.tween_callback(_change_to_cutscene)


func _change_to_cutscene() -> void:
	get_tree().change_scene_to_file(cutscene_scene)


# ---------- live tips from the Healer ----------

func _on_villain_action(action: String) -> void:
	if finished or dialogue.is_open():
		return
	var now := Time.get_ticks_msec()
	if now - last_tip_ms < 8000:
		return
	last_tip_ms = now
	var pool: Array = ROLL_TIPS
	if action == "orb":
		pool = ORB_TIPS
	elif action == "slime":
		pool = SLIME_TIPS
	npc_healer.say(pool.pick_random(), 3.5)


func _on_player_health_changed(current: int, maximum: int) -> void:
	player_bar.max_value = maximum
	player_bar.value = current
	if current > 0 and current <= maximum * 0.3 and alive > 0 and not low_tip_said and not finished:
		low_tip_said = true
		last_tip_ms = Time.get_ticks_msec()
		npc_healer.say(LOW_HEALTH_TIP, 4.0)


# ---------- game over / input ----------

func _on_player_died() -> void:
	finished = true
	if endless:
		var cleared := maxi(endless_n - 1, 0)
		GameState.record_endless(cleared)
		message_label.text = "GAME OVER\nYou cleared %d waves   (Best: %d)\nEnter: new run     Esc: menu" % [cleared, GameState.best_endless()]
	else:
		message_label.text = "GAME OVER\nEnter: retry this wave     Esc: menu"
	sfx.play("game_over")
	for v in get_tree().get_nodes_in_group("villain"):
		v.celebrate()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_ESCAPE:
		if finished:
			get_tree().change_scene_to_file(menu_scene)
	elif finished and player.dead and (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER):
		if endless:
			GameState.start_endless()                         # endless has no retry: a fresh run
		else:
			GameState.set_position(level, maxi(wave - 1, 0))   # retry the wave you fell on
			GameState.set_coins(wave_start_coins)             # coins collected in the failed wave are lost
		get_tree().reload_current_scene()


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false


func _popup(text: String, pos: Vector2) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color(0.5, 1.0, 0.6))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 6)
	add_child(l)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", pos.y - 60.0, 1.2)
	tw.tween_property(l, "modulate:a", 0.0, 1.2)
	tw.chain().tween_callback(l.queue_free)
