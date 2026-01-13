extends Resource
class_name MonsterData

# -----------------------------------------------------------------------------
# MonsterData.gd
# Mendefinisikan data musuh (Stats, AI, Drops, Visual).
# -----------------------------------------------------------------------------

@export_group("Identity")
@export var id: String = ""
@export var display_name: String = ""
@export_enum("Goblin", "Beast", "Undead", "Human") var type: String = "Goblin"
@export_enum("Common", "Rare", "Epic", "Boss") var rarity: String = "Common"
@export var icon: Texture2D

@export_group("Base Stats")
@export var base_hp: int = 50
@export var strength: int = 10
@export var intelligence: int = 5
@export var agility: int = 8
@export var vitality: int = 12
@export var resistance: int = 5
@export var dexterity: int = 8

@export_group("AI Behavior")
@export var detection_range_grids: int = 3
@export var attack_range_grids: int = 1
@export_enum("Aggressive", "Evasive", "Defensive") var behavior_personality: String = "Aggressive"
@export var skills: Array[SkillData] = [] # Diperbarui ke Array[SkillData]

@export_group("Time Influence")
@export var day_stat_modifier: float = 1.0
@export var night_stat_modifier: float = 1.0
@export var night_detection_modifier: float = 1.0

@export_group("Rewards")
@export var drop_table: Array[Dictionary] = [] # Array of {item: Resource, chance: float, amount: int}
