## Run after importing the project: godot --headless --path . --script res://tests/elemental_affinity_test.gd
extends SceneTree


func _initialize() -> void:
	var fire := Elements.Types.FIRE
	var ice := Elements.Types.ICE
	var lightning := Elements.Types.LIGHTNING
	var none := Elements.Types.NONE

	# Cover both directions of every matchup, plus neutral and same-element hits.
	for matchup in [[fire, ice], [ice, lightning], [lightning, fire]]:
		assert(Elements.get_damage_multiplier(matchup[0], matchup[1]) == 1.5)
		assert(Elements.get_damage_multiplier(matchup[1], matchup[0]) == 0.75)
	for element in [fire, ice, lightning]:
		assert(Elements.get_damage_multiplier(element, element) == 1.0)
		assert(Elements.get_damage_multiplier(element, none) == 1.0)
		assert(Elements.get_damage_multiplier(none, element) == 1.0)

	var fireball := load("res://combat/battlers/squirrel/fireball.tres") as RangedBattlerAction
	var bugcat := load("res://combat/battlers/bugcat/bugcat_stats.tres") as BattlerStats
	var wolf := load("res://combat/battlers/wolf/wolf_stats.tres") as BattlerStats
	assert(fireball.element == fire)
	assert(bugcat.affinity == ice)
	assert(wolf.affinity == fire)

	# Damage is scaled before defense, rounded, and clamped to a minimum of one.
	var hit := BattlerHit.new(40, 100.0, fireball.element)
	assert(hit.calculate_damage(bugcat) == 50) # 40 * 1.5 - 10
	assert(hit.calculate_damage(wolf) == 30) # 40 - 10
	hit.element = ice
	assert(hit.calculate_damage(wolf) == 20) # 40 * 0.75 - 10
	wolf.defense = 100
	assert(hit.calculate_damage(wolf) == 1)
	assert(BattlerHit.new(-20, 100.0, fire).calculate_damage(bugcat) == -20)
	assert(BattlerHit.new(0, 100.0, fire).calculate_damage(bugcat) == 0)

	print("Elemental affinity tests passed.")
	quit()
