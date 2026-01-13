extends Resource
class_name SkillResource

# -----------------------------------------------------------------------------
# SkillResource.gd
# Mendefinisikan konten kemampuan karakter (Skill).
# -----------------------------------------------------------------------------

@export_group("Identity")
@export var skill_id: String = ""
@export var skill_name: String = ""
@export_multiline var description: String = ""

@export_group("Mechanics")
@export var cooldown_duration: float = 5.0
@export var damage_multiplier: float = 1.0
@export_enum("Physical", "Fire", "Ice", "Lightning", "Holy", "Dark") var element: String = "Physical"

@export_group("Visual & Audio")
@export var icon: Texture2D
@export var sfx_trigger: AudioStream
@export var animation_name: String = "attack"
