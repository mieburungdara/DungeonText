extends Resource
class_name SkillData

# -----------------------------------------------------------------------------
# SkillData.tres
# Mendefinisikan parameter skill (Cooldown, Damage, AOE, Visual).
# -----------------------------------------------------------------------------

@export_group("Identity")
@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D

@export_group("Mechanics")
@export_enum("Active", "Passive") var type: String = "Active"
@export_enum("Enemy", "Self", "Ally") var target_type: String = "Enemy"
@export var cooldown_duration: float = 0.0
@export var damage_multiplier: float = 1.0
@export_enum("Physical", "Fire", "Ice", "Dark", "Holy") var element: String = "Physical"
@export_enum("strength", "intelligence", "agility", "vitality", "dexterity") var stat_scaling: String = "strength"

@export_group("Area of Effect")
@export_enum("None", "Horizontal", "Vertical") var aoe_shape: String = "None"
@export var aoe_size: int = 1

@export_group("Special Effects")
@export var stealth_duration_grids: int = 0
@export var max_throw_range: int = 0
@export var healing_multiplier: float = 0.0

@export_group("Visuals")
@export var animation_trigger: String = ""
