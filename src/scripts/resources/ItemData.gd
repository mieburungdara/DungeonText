extends Resource
class_name ItemData

# -----------------------------------------------------------------------------
# ItemData.tres
# Mendefinisikan item konsumsi, equipment, dan tools.
# -----------------------------------------------------------------------------

@export_group("Identity")
@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export_enum("Consumable", "Weapon", "Armor", "Tool", "Material") var type: String = "Consumable"
@export_enum("Common", "Rare", "Epic", "Legendary") var rarity: String = "Common"
@export var icon: Texture2D
@export var price_gold: int = 0

@export_group("Equipment Stats")
@export var bonus_strength: int = 0
@export var bonus_intelligence: int = 0
@export var bonus_agility: int = 0
@export var bonus_vitality: int = 0
@export var bonus_resistance: int = 0
@export var bonus_dexterity: int = 0
@export var innate_skill: Resource # SkillData

@export_group("Consumable Effects")
@export var recovery_amount: int = 0
@export_enum("Health", "Mana", "Stamina") var recovery_type: String = "Health"

@export_group("Tool Properties")
@export_enum("None", "Mining", "Logging") var job_type: String = "None"
@export var speed_multiplier: float = 1.0
