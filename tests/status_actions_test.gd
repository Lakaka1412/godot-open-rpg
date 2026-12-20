## Run after importing the project:
## godot --headless --path . --script res://tests/status_actions_test.gd
extends SceneTree

const ROAR_PATH := "res://combat/battlers/bear/roar.tres"
const FROST_ARROW_PATH := "res://combat/battlers/squirrel/frost_arrow.tres"
const ARENA_PATHS := [
	"res://overworld/maps/town/battles/test_combat_arena.tscn",
	"res://overworld/maps/town/battles/test_combat_arena2.tscn",
]


func _initialize() -> void:
	_test_timed_modifiers_and_multipliers()
	_test_action_resources()
	_test_arena_links()
	_test_hit_result()
	print("Status action tests passed.")
	quit()


func _test_timed_modifiers_and_multipliers() -> void:
	var stats := BattlerStats.new()
	stats.base_attack = 100
	stats.base_speed = 80

	# Both kinds use ID 0 in their own dictionaries. Expiring one must not remove the other.
	stats.add_timed_modifier("attack", -10, 1)
	stats.add_timed_multiplier("attack", -0.3, 2)
	stats.add_timed_multiplier("speed", -0.3, 2)
	assert(stats.attack == 60) # 100 * 0.7 - 10
	assert(stats.speed == 56) # 80 * 0.7

	stats.tick_round()
	assert(stats.attack == 70) # The flat modifier expired; the multiplier remains.
	assert(stats.speed == 56)

	stats.tick_round()
	assert(stats.attack == 100)
	assert(stats.speed == 80)


func _test_action_resources() -> void:
	var roar := load(ROAR_PATH) as StatsBattlerAction
	assert(roar != null)
	assert(roar.name == "Gầm Thét")
	assert(roar.energy_cost == 3)
	assert(roar.target_scope == BattlerAction.TargetScope.ALL)
	assert(roar.targets_enemies and not roar.targets_friendlies)
	assert(roar.modified_stats.size() == 2)
	assert(roar.modified_stats[0] == "attack")
	assert(roar.modified_stats[1] == "speed")
	assert(roar.modifier_type == StatsBattlerAction.ModifierType.MULTIPLICATIVE)
	assert(is_equal_approx(roar.multiplier, -0.3))
	assert(roar.duration_rounds == 2)
	assert(roar.icon != null)

	var frost_arrow := load(FROST_ARROW_PATH) as RangedBattlerAction
	assert(frost_arrow != null)
	assert(frost_arrow.name == "Mũi Tên Băng")
	assert(frost_arrow.energy_cost == 3)
	assert(frost_arrow.target_scope == BattlerAction.TargetScope.SINGLE)
	assert(frost_arrow.targets_enemies and not frost_arrow.targets_friendlies)
	assert(frost_arrow.element == Elements.Types.ICE)
	assert(frost_arrow.base_damage == 35)
	assert(frost_arrow.modified_stats.size() == 1)
	assert(frost_arrow.modified_stats[0] == "speed")
	assert(is_equal_approx(frost_arrow.multiplier, -0.5))
	assert(frost_arrow.duration_rounds == 1)
	assert(frost_arrow.icon != null)

	# Ice has an advantage over Lightning; elemental scaling happens before defense.
	var target_stats := BattlerStats.new()
	target_stats.base_defense = 10
	target_stats.affinity = Elements.Types.LIGHTNING
	var hit := BattlerHit.new(
		frost_arrow.base_damage, frost_arrow.hit_chance, frost_arrow.element
	)
	assert(hit.calculate_damage(target_stats) == 43) # round(35 * 1.5) - 10
	target_stats.affinity = Elements.Types.NONE
	assert(hit.calculate_damage(target_stats) == 25) # 35 - 10


func _test_arena_links() -> void:
	var roar := load(ROAR_PATH) as StatsBattlerAction
	var frost_arrow := load(FROST_ARROW_PATH) as RangedBattlerAction
	for arena_path in ARENA_PATHS:
		var arena := load(arena_path) as PackedScene
		assert(arena != null)
		assert(_scene_actions(arena, "Baloo").has(roar))
		assert(_scene_actions(arena, "Nutsy").has(frost_arrow))


func _scene_actions(scene: PackedScene, battler_name: String) -> Array:
	var state := scene.get_state()
	for node_index in range(state.get_node_count()):
		if state.get_node_name(node_index) != battler_name:
			continue
		for property_index in range(state.get_node_property_count(node_index)):
			var property_name := state.get_node_property_name(node_index, property_index)
			if property_name == "actions":
				var actions: Array = state.get_node_property_value(node_index, property_index)
				return actions
	return []


func _test_hit_result() -> void:
	var battler := Battler.new()
	battler.stats = BattlerStats.new()
	battler.stats.initialize()
	var initial_health := battler.stats.health

	var missed_hit := BattlerHit.new(35, 0.0, Elements.Types.ICE)
	assert(not battler.take_hit(missed_hit))
	assert(battler.stats.health == initial_health)

	var connected_hit := BattlerHit.new(35, 100.0, Elements.Types.NONE)
	assert(battler.take_hit(connected_hit))
	assert(battler.stats.health == initial_health - 25)
	battler.free()
