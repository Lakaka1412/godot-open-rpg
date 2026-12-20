class_name Elements extends RefCounted

#enum Types { NONE, BUG, BREAK, SEEK, VOID, STATIC, CONTROL, GUARD, EXCEPTION }
# NOTE: New element types must be appended at the end so that the integer values already stored in
# resource files (BattlerStats.affinity, BattlerAction.element) remain valid.
enum Types { NONE, BUG, BREAK, SEEK, FIRE, ICE, LIGHTNING }

## Damage multiplier applied when an attack's element has an advantage over the target's affinity.
const ADVANTAGE_MULTIPLIER := 1.5
## Damage multiplier applied when an attack's element is at a disadvantage against the target's
## affinity.
const DISADVANTAGE_MULTIPLIER := 0.75

## Elements may have an advantage against others (attack power, chance-to-hit, etc.). These
## relationships are stored in the following dictionary.
## Dictionary values are the elements against which the dictionary key is strong. The weak elements
## are stored as a list. An empty list indicates that the element has no advantage against others.
## The elemental cycle for the classic trio is: FIRE > ICE > LIGHTNING > FIRE.
const ADVANTAGES := {
	Types.NONE: [],
	Types.BUG: [Types.BREAK],
	Types.BREAK: [Types.NONE, Types.SEEK],
	Types.SEEK: [Types.BUG],
	Types.FIRE: [Types.ICE],
	Types.ICE: [Types.LIGHTNING],
	Types.LIGHTNING: [Types.FIRE],
}


## Returns `true` if an attack of type `attack_type` has an advantage over `defense_type`.
static func has_advantage(attack_type: Types, defense_type: Types) -> bool:
	if attack_type == Types.NONE:
		return false
	var strong_against: Array = ADVANTAGES.get(attack_type, [])
	return defense_type in strong_against


## Returns the damage multiplier for an attack of type `attack_type` hitting a target whose
## elemental affinity is `defense_type`.
## Returns [constant ADVANTAGE_MULTIPLIER] if the attack has the advantage, 
## [constant DISADVANTAGE_MULTIPLIER] if it is at a disadvantage, and `1.0` otherwise.
static func get_damage_multiplier(attack_type: Types, defense_type: Types) -> float:
	if has_advantage(attack_type, defense_type):
		return ADVANTAGE_MULTIPLIER
	if has_advantage(defense_type, attack_type):
		return DISADVANTAGE_MULTIPLIER
	return 1.0
