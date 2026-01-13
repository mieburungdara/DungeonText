extends Resource
class_name LocationData

# -----------------------------------------------------------------------------
# LocationData.gd
# Mendefinisikan lokasi di peta dunia (Kota, Desa, Hutan).
# Menggunakan String ID untuk koneksi guna menghindari Cyclic Dependency.
# -----------------------------------------------------------------------------

@export_group("Identity")
@export var id: String = ""
@export var display_name: String = ""
@export_enum("City", "Village", "Transit_Forest", "Ruins", "Dungeon") var type: String = "Village"
@export_multiline var description: String = ""

@export_group("Hierarchy")
@export var parent_kingdom_id: String = ""

@export_group("Features")
@export var has_tavern: bool = false
@export var has_guild: bool = false
@export var has_shop: bool = false
@export var has_teleport: bool = false
@export var teleport_cost: int = 0

@export_group("Connections (Location IDs)")
@export var connected_north: String = ""
@export var connected_south: String = ""
@export var connected_east: String = ""
@export var connected_west: String = ""

@export_group("Spawning")
@export var monster_pool: Array[Resource] = [] # Array of MonsterData
@export var rare_monster_pool: Array[Resource] = []
@export var plant_pool: Array[Resource] = [] # Array of ItemData
@export var spawn_points: Array[Vector2] = []