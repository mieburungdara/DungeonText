# Track Plan: Perbaikan Spawning Monster dan Karakter di Combat Mode

## Phase 1: Perbaikan Instansiasi dan Visual
Tujuan: Memastikan unit muncul secara visual di scene combat.

- [x] Task: Refactor `CombatManager.gd` untuk menggunakan `EntityBaseScene.instantiate()`. [done]
- [x] Task: Perbarui `CombatScene.gd` untuk mengambil data party/encounter dari Autoload dengan fallback yang aman. [done]
- [x] Task: Verifikasi `EntityBase.tscn` memiliki struktur node yang benar (VisualSprite, HealthBar). [done]
- [x] Task: Conductor - User Manual Verification 'Phase 1: Perbaikan Instansiasi dan Visual' (Protocol in workflow.md) [done]

## Phase 2: Perbaikan Logika AI Combat
Tujuan: Memastikan unit bergerak dan bertarung.

- [x] Task: Audit `CombatEntity.gd` untuk memastikan logika `process_combat_timing` dan `decide_next_combat_action` aktif. [done]
- [x] Task: Pastikan `is_in_map_mode` diset ke `false` saat di combat. [done]
- [x] Task: Conductor - User Manual Verification 'Phase 2: Perbaikan Logika AI Combat' (Protocol in workflow.md) [done]
