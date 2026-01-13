extends Control

# -----------------------------------------------------------------------------
# CombatScene.gd
# Skrip pengendali scene utama pertempuran. 
# Menghubungkan CombatManager dengan data dari WorldManager.
# -----------------------------------------------------------------------------

@onready var combat_manager = $CombatManager
@onready var entity_layer = $GridContainer/EntityLayer

func _ready():
    print("[CombatScene] Scene loaded. Initializing battle components...")
    
    if not entity_layer:
        push_error("[CombatScene] CRITICAL: EntityLayer not found in scene tree!")
        return
        
    # Hubungkan layer visual ke manager
    combat_manager.entity_container = entity_layer
    
    # Ambil data dari State Global Autoload
    var party_ids = PartyManager.character_ids
    var encounter_id = WorldManager.active_encounter_id
    
    # Debugging info
    print("   > Current Party: ", party_ids)
    print("   > Current Encounter: ", encounter_id)
    
    # Fallback data jika testing langsung dari scene ini
    if party_ids.is_empty():
        push_warning("[CombatScene] Party is empty. Using fallback character.")
        party_ids = ["char_001"]
    
    if encounter_id == "":
        push_warning("[CombatScene] No encounter ID. Using fallback monster.")
        encounter_id = "monster_goblin_warrior"
        
    # Mulai proses inisialisasi pertempuran
    combat_manager.initialize_combat(party_ids, encounter_id)
    
    print("[CombatScene] Combat initialization complete.")
