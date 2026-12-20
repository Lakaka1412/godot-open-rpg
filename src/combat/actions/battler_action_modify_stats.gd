# A sample [BattlerAction] implementation that modifies stats on its target(s), such as buffing
# attack or temporarily raising defense.
class_name StatsBattlerAction extends BattlerAction

enum ModifierType { ADDITIVE, MULTIPLICATIVE }

const JUMP_DISTANCE := 250.0

## The stats modified on each target.
@export var modified_stats: Array[String] = ["attack", "hit_chance"]
## Whether to add a flat value or a fractional multiplier to each modified stat.
@export var modifier_type := ModifierType.ADDITIVE
## The amount added to each of [member modified_stats] in [enum ModifierType.ADDITIVE] mode.
## Negative values reduce the stat.
@export var added_value := 10
## The fractional amount added to each stat's multiplier in
## [enum ModifierType.MULTIPLICATIVE] mode. For example, -0.3 reduces the stat by 30%.
@export var multiplier := 0.0
## If greater than zero, the modifiers expire after this many combat rounds.
@export var duration_rounds := 0
## Energy restored to each target after the modifiers are applied.
@export var energy_restored := 0


func execute() -> void:
	assert(not cached_targets.is_empty(), "A stats action requires a target.")
	
	await source.get_tree().create_timer(0.1).timeout

	# Animate a little jump from the source Battler to add some movement to the action.
	var origin := source.position

	var tween := source.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(source, "position", origin + Vector2(0, -JUMP_DISTANCE), 0.15)
	await tween.finished
	await source.get_tree().create_timer(0.1).timeout
	tween = source.create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(source, "position", origin, 0.15)
	await tween.finished

	# Apply the stat modifications to every target. Temporary modifiers are registered so they
	# can be removed automatically once their duration has elapsed (see BattlerStats.tick_round).
	await source.get_tree().create_timer(0.1).timeout
	for target in cached_targets:
		for stat_name in modified_stats:
			if modifier_type == ModifierType.MULTIPLICATIVE:
				if duration_rounds > 0:
					target.stats.add_timed_multiplier(stat_name, multiplier, duration_rounds)
				else:
					target.stats.add_multiplier(stat_name, multiplier)
			elif duration_rounds > 0:
				target.stats.add_timed_modifier(stat_name, added_value, duration_rounds)
			else:
				target.stats.add_modifier(stat_name, added_value)
		if energy_restored > 0:
			target.stats.energy += energy_restored

	await source.get_tree().create_timer(0.1).timeout
