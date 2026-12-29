extends RefCounted
# Run state shared between the menu, cutscenes and arena (level, wave, coins, upgrades),
# the campaign save file, and the permanent profile (unlocked levels, endless mode, best score).

const SAVE_PATH := "user://progress.cfg"
const PROFILE_PATH := "user://profile.cfg"
const WAVES_PER_LEVEL := 3
const LEVEL_COUNT := 5
const LEVEL_NAMES := ["The Lantern Market", "The Drowned Swamp", "The Ember Cliffs", "The Crystal Caverns", "The Thunder Arena"]
const BASE_COST := {"health": 8, "slam": 10, "dash": 10}
const SAVED_KEYS := ["level", "wave", "coins", "health", "slam", "dash"]


static func _fresh() -> Dictionary:
	return {"mode": "story", "replay": 0, "level": 0, "wave": 0, "endless_wave": 0,
		"coins": 0, "health": 0, "slam": 0, "dash": 0}


static func run() -> Dictionary:
	if not Engine.has_meta("run"):
		Engine.set_meta("run", _fresh())
	return Engine.get_meta("run")


static func new_run() -> void:
	Engine.set_meta("run", _fresh())


## "story" or "endless"
static func mode() -> String:
	return str(run().get("mode", "story"))


## True when the run was started from Level Select (it doesn't touch the campaign save).
static func is_replay() -> bool:
	return int(run().get("replay", 0)) == 1


static func level() -> int:
	return int(run()["level"])


## Waves already cleared in the current level (0-2).
static func wave() -> int:
	return int(run()["wave"])


static func endless_wave() -> int:
	return int(run()["endless_wave"])


static func coins() -> int:
	return int(run()["coins"])


static func set_position(level_index: int, waves_cleared: int) -> void:
	var r := run()
	r["level"] = level_index
	r["wave"] = waves_cleared


static func set_endless_wave(n: int) -> void:
	var r := run()
	r["endless_wave"] = n


static func set_coins(amount: int) -> void:
	var r := run()
	r["coins"] = amount


static func upgrade_level(kind: String) -> int:
	return int(run()[kind])


static func add_upgrade(kind: String) -> void:
	var r := run()
	r[kind] = upgrade_level(kind) + 1


static func max_upgrade(kind: String) -> int:
	if kind == "dash":
		return 3   # the dash cooldown bottoms out after 3 upgrades
	return 10 if mode() == "endless" else 5


static func cost(kind: String) -> int:
	return int(BASE_COST[kind]) + 5 * upgrade_level(kind)


# ---------- starting runs ----------

## Level Select: start a run at the given level with a starter kit of upgrades.
static func start_level(level_index: int) -> void:
	new_run()
	var r := run()
	r["replay"] = 1
	r["level"] = level_index
	r["health"] = level_index
	r["slam"] = level_index
	r["dash"] = mini(level_index / 2, 3)


static func start_endless() -> void:
	new_run()
	var r := run()
	r["mode"] = "endless"
	r["replay"] = 1


# ---------- cutscenes ----------

static func set_cutscene(cutscene_name: String) -> void:
	Engine.set_meta("cutscene", cutscene_name)


static func get_cutscene() -> String:
	return str(Engine.get_meta("cutscene", "intro"))


# ---------- campaign save file ----------

static func has_save() -> bool:
	var cfg := ConfigFile.new()
	return cfg.load(SAVE_PATH) == OK and cfg.has_section("run")


static func save() -> void:
	if is_replay() or mode() != "story":
		return
	var cfg := ConfigFile.new()
	var r := run()
	for k in SAVED_KEYS:
		cfg.set_value("run", k, r[k])
	cfg.save(SAVE_PATH)


static func load_saved() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK or not cfg.has_section("run"):
		return false
	var r := _fresh()
	for k in SAVED_KEYS:
		r[k] = int(cfg.get_value("run", k, r[k]))
	Engine.set_meta("run", r)
	return true


static func clear_save() -> void:
	if is_replay():
		return
	var cfg := ConfigFile.new()
	cfg.save(SAVE_PATH)


# ---------- permanent profile ----------

static func _profile() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(PROFILE_PATH)   # fine if it doesn't exist yet
	return cfg


## Highest level index the player may pick in Level Select (0-4).
static func unlocked_levels() -> int:
	var u := int(_profile().get_value("profile", "unlocked", 0))
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK and cfg.has_section("run"):
		u = maxi(u, int(cfg.get_value("run", "level", 0)))   # older saves count too
	return clampi(u, 0, LEVEL_COUNT - 1)


static func unlock_level(level_index: int) -> void:
	var p := _profile()
	if level_index > int(p.get_value("profile", "unlocked", 0)):
		p.set_value("profile", "unlocked", mini(level_index, LEVEL_COUNT - 1))
		p.save(PROFILE_PATH)


static func endless_unlocked() -> bool:
	return int(_profile().get_value("profile", "endless", 0)) == 1


static func unlock_endless() -> void:
	var p := _profile()
	p.set_value("profile", "endless", 1)
	p.set_value("profile", "unlocked", LEVEL_COUNT - 1)
	p.save(PROFILE_PATH)


static func best_endless() -> int:
	return int(_profile().get_value("profile", "best_endless", 0))


## Remember the best number of endless waves cleared.
static func record_endless(waves_cleared: int) -> void:
	var p := _profile()
	if waves_cleared > int(p.get_value("profile", "best_endless", 0)):
		p.set_value("profile", "best_endless", waves_cleared)
		p.save(PROFILE_PATH)
