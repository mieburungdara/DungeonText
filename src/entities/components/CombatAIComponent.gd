extends Node
class_name CombatAIComponent

# -----------------------------------------------------------------------------
# CombatAIComponent.gd
# Mengelola seluruh logika pertempuran grid (Combat Mode).
# Menangani: Action Bar Timing, Pengambilan Keputusan Skill, dan Serangan Mandiri.
# TIDAK ADA RINGKASAN: Semua detail pertempuran dipertahankan dari versi asli.
# -----------------------------------------------------------------------------

var entity: CombatEntity

func process_combat_timing(delta: float):
    if not entity or entity.current_hp <= 0:
        return

    # Manajemen waktu aksi dan cooldown skill secara simultan
    # Base 30 + Agility multiplier untuk pertempuran yang lebih cepat
    var action_speed = 30.0 + (float(entity.agility) * 1.5)
    entity.action_bar += action_speed * delta
    
    for s_id in entity.skill_cooldowns.keys():
        if entity.skill_cooldowns[s_id] > 0:
            entity.skill_cooldowns[s_id] -= delta

    if entity.action_bar >= 100.0:
        decide_next_combat_action()
        entity.action_bar = 0.0

func decide_next_combat_action():
    # Cek kepribadian pengecut
    if entity.has_trait("Coward") and (entity.current_hp / entity.max_hp) < 0.3:
        entity._perform_flee_movement()
        return
        
    # LOGIKA MENYERANG MANDIRI: Cek musuh di sekitar (jarak 1 grid)
    var nearby_enemy = entity._find_any_enemy_in_range(1)
    if nearby_enemy:
        for skill in entity.active_skills:
            if entity.skill_cooldowns.get(skill.id, 0.0) <= 0:
                entity.try_use_skill_on_target(skill, nearby_enemy)
                return # Selesai aksi ronde ini
            
    # Jika tidak ada musuh yang menempel, baru mencoba mendekat
    entity.approach_nearest_enemy()
