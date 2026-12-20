## Represents a damage-dealing hit to be applied to a target Battler.
## Encapsulates calculations for how hits are applied based on some properties.
class_name BattlerHit extends RefCounted

## The minimum amount of damage a damaging hit will deal, even against heavy defense.
const MIN_DAMAGE := 1

## The raw damage of the hit, before the target's defense and elemental affinity are taken into
## account. Negative values heal the target instead of damaging it.
var damage := 0
var hit_chance := 100.0
## The [enum Elements.Types] of the hit's source action. Used to determine elemental effectiveness
## against the target's [member BattlerStats.affinity].
var element: Elements.Types = Elements.Types.NONE


func _init(dmg: int, to_hit := 100.0, elem: Elements.Types = Elements.Types.NONE) -> void:
	damage = dmg
	hit_chance = to_hit
	element = elem


func is_successful() -> bool:
	return randf() * 100.0 < hit_chance


## Calculates the damage actually dealt to a target with the given [param target_stats].
## Damaging hits are scaled by elemental affinity (see [method Elements.get_damage_multiplier])
## and then reduced by the target's [member BattlerStats.defense], down to at least
## [constant MIN_DAMAGE]. Healing hits (negative damage) are returned unchanged.
func calculate_damage(target_stats: BattlerStats) -> int:
	if damage <= 0:
		return damage

	var modified_damage := float(damage)
	modified_damage *= Elements.get_damage_multiplier(element, target_stats.affinity)

	var final_damage := roundi(modified_damage) - target_stats.defense
	return maxi(final_damage, MIN_DAMAGE)
