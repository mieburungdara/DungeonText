extends Resource
class_name ClassResource

# -----------------------------------------------------------------------------
# ClassResource.gd
# Mendefinisikan template data untuk kelas karakter.
# -----------------------------------------------------------------------------

@export_group("Identity")
@export var class_id: String = ""
@export var class_name: String = ""

@export_group("Base Content")
@export var base_stats: StatResource
@export var innate_skills: Array[SkillResource] = []

@export_group("Visuals")
@export var default_icon: Texture2D
