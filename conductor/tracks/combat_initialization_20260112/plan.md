# Track Plan: Implementasi Inisialisasi, Spawning, dan Loading Screen Combat

## Phase 1: Manajemen State Encounter dan Loading Screen
Tujuan: Menyiapkan alur transfer data dan scene perantara.

- [x] Task: Penambahan variabel `active_encounter_id` pada `WorldManager.gd`. [ba88d2d]
- [x] Task: Modifikasi `TransitMap.gd` untuk menyetel data encounter dan memicu transisi ke Loading Screen. [69a0046]
- [x] Task: Pembuatan scene `LoadingScreen.tscn` dan skrip `LoadingScreen.gd`. [32bbc01]
  - [ ] Sub-task: Visualisasi statis gaya perkamen dengan label "Mempersiapkan Pertempuran...".
- [~] Task: Conductor - User Manual Verification 'Phase 1: Manajemen State Encounter dan Loading Screen' (Protocol in workflow.md)

## Phase 2: Logika Scaling dan Spawning Otomatis
Tujuan: Mengimplementasikan kalkulasi jumlah pasukan dan penempatan grid.

- [ ] Task: Implementasi logika `generate_enemy_wave(monster_id)` di `CombatManager.gd`.
  - [ ] Sub-task: Logika penentuan jumlah unit (1-20) berdasarkan level monster.
  - [ ] Sub-task: Logika pemunculan varian campuran (misal Slime + Goblin) untuk level tinggi.
- [ ] Task: Integrasi pemanggilan `initialize_combat` pada saat `CombatGrid.tscn` dimuat.
  - [ ] Sub-task: Pastikan `entity_container` sudah siap sebelum spawning dimulai.
- [ ] Task: Conductor - User Manual Verification 'Phase 2: Logika Scaling dan Spawning Otomatis' (Protocol in workflow.md)

## Phase 3: Sinkronisasi Visual dan Pembersihan
Tujuan: Memastikan transisi berjalan mulus dan memori terjaga.

- [ ] Task: Implementasi transisi otomatis dari Loading Screen ke Combat Grid setelah inisialisasi selesai.
- [ ] Task: Tambahkan log debug mendetail pada setiap tahap pemuatan data di konsol Godot.
- [ ] Task: Conductor - User Manual Verification 'Phase 3: Sinkronisasi Visual dan Pembersihan' (Protocol in workflow.md)
