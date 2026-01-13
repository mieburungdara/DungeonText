# Track Plan: Mekanik Eksekusi Skill dan Visualisasi Damage

## Phase 1: Logika Perhitungan Damage dan HP
Tujuan: Memastikan perhitungan kerusakan fisik/sihir akurat dan HP unit berkurang dengan benar.

- [x] Task: Implementasi fungsi `calculate_damage` dan `take_damage` di `CombatEntity`. [8c41bdc]
- [x] Task: Integrasi sinkronisasi HP dengan signal global. [8c41bdc]
  - [ ] Sub-task: Tulis unit test untuk memastikan signal `hp_changed` terpancar saat damage diterima.
  - [ ] Sub-task: Pastikan unit yang tewas (HP 0) memancarkan signal `died`.
- [ ] Task: Conductor - User Manual Verification 'Phase 1: Logika Perhitungan Damage dan HP' (Protocol in workflow.md)

## Phase 2: Sistem Prioritas Skill Otomatis
Tujuan: Mengatur AI agar menggunakan skill berdasarkan urutan letak di daftar skill karakter.

- [x] Task: Implementasi logika pemilihan skill di `CombatEntity.decide_next_action()`. [63394dd]
- [x] Task: Conductor - User Manual Verification 'Phase 2: Sistem Prioritas Skill Otomatis' (Protocol in workflow.md) [63394dd]

## Phase 3: Visualisasi Umpan Balik (Pop-ups & Particles)
Tujuan: Memberikan umpan balik visual yang responsif saat terjadi aksi di grid.

- [x] Task: Pembuatan scene `FloatingText.tscn` dan skrip pengelolanya. [63394dd]
- [x] Task: Integrasi sistem partikel `GPUParticles2D` pada entitas. [63394dd]
- [x] Task: Conductor - User Manual Verification 'Phase 3: Visualisasi Umpan Balik' (Protocol in workflow.md) [63394dd]

## Phase 4: Visualisasi Grid dan Fitur Debug
Tujuan: Menampilkan grid pertempuran yang jelas dan alat bantu pengembangan.

- [x] Task: Implementasi overlay garis grid di `CombatGrid.tscn`. [63394dd]
- [x] Task: Implementasi label koordinat debug (X, Y). [63394dd]
- [x] Task: Conductor - User Manual Verification 'Phase 4: Visualisasi Grid dan Fitur Debug' (Protocol in workflow.md) [63394dd]
