class_name WeaponData
extends ItemData

@export var damage: float = 10.0
@export var attack_speed: float = 1.0
@export var mana_consumed: float = 1.0 # not in guide - probably gets hooked up to player code - come back to later
@export var damage_type: DamageType = DamageType.MAGICAL
@export var weapon_class: WeaponClass = WeaponClass.STAFF

enum DamageType { MAGICAL, PHYSICAL, FIRE, ICE, LIGHTNING, NONE }
enum WeaponClass { STAFF, SPELL, FAMILIAR } # other types from example: SWORD, AXE, MACE, DAGGER, BOW, WAND 

func _init() -> void:
	item_type = ItemType.WEAPON
	max_stack_size = 1  # Weapons don't stack
