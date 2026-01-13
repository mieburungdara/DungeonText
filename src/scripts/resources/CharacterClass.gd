extends Resource
class_name CharacterClass

# -----------------------------------------------------------------------------
# CharacterClass.gd
# Mendefinisikan data statis untuk kelas karakter (Stats, Growth, Inventory).
# -----------------------------------------------------------------------------

@export_group("Identity")
@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D

@export_group("Base Stats")
@export var base_hp: int = 50
@export var base_strength: int = 5
@export var base_intelligence: int = 5
@export var base_agility: int = 5
@export var base_vitality: int = 5
@export var base_resistance: int = 5
@export var base_dexterity: int = 5

@export_group("Growth Stats (Per Level)")
@export var growth_hp: float = 10.0
@export var growth_strength: float = 1.0
@export var growth_intelligence: float = 1.0
@export var growth_agility: float = 1.0
@export var growth_vitality: float = 1.0
@export var growth_resistance: float = 1.0
@export var growth_dexterity: float = 1.0

@export_group("Capabilities")
@export var base_inventory_capacity: int = 3
@export var allow_combat: bool = true
@export var innate_skills: Array[SkillData] = [] # Diperbarui ke Array[SkillData]
@export var promotion_paths: Array[CharacterClass] = [] # Diperbarui ke Array[CharacterClass]
