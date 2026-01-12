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

- [ ] Task: Implementasi logika pemilihan skill di `CombatEntity.decide_next_action()`.
  - [ ] Sub-task: Tulis unit test untuk memverifikasi skill di Slot 1 dieksekusi sebelum Slot 2 jika keduanya siap.
  - [ ] Sub-task: Implementasi iterasi daftar skill dan pengecekan cooldown.
- [ ] Task: Conductor - User Manual Verification 'Phase 2: Sistem Prioritas Skill Otomatis' (Protocol in workflow.md)

## Phase 3: Visualisasi Umpan Balik (Pop-ups & Particles)
Tujuan: Memberikan umpan balik visual yang responsif saat terjadi aksi di grid.

- [ ] Task: Pembuatan scene `FloatingText.tscn` dan skrip pengelolanya.
  - [ ] Sub-task: Tulis unit test untuk pembuatan instans pop-up dengan warna berbeda (Merah/Hijau).
  - [ ] Sub-task: Implementasi animasi melayang dan fade out minimalis.
- [ ] Task: Integrasi sistem partikel `GPUParticles2D` pada entitas.
  - [ ] Sub-task: Implementasi pemicu partikel elemen (Api/Fisik) saat skill mengenai target.
- [ ] Task: Conductor - User Manual Verification 'Phase 3: Visualisasi Umpan Balik' (Protocol in workflow.md)

## Phase 4: Visualisasi Grid dan Fitur Debug
Tujuan: Menampilkan grid pertempuran yang jelas dan alat bantu pengembangan.

- [ ] Task: Implementasi overlay garis grid di `CombatGrid.tscn`.
  - [ ] Sub-task: Gunakan TileMap untuk merender garis grid tipis semi-transparan.
- [ ] Task: Implementasi label koordinat debug (X, Y).
  - [ ] Sub-task: Buat fungsi toggle untuk menampilkan/menyembunyikan angka koordinat di setiap cell.
- [ ] Task: Conductor - User Manual Verification 'Phase 4: Visualisasi Grid dan Fitur Debug' (Protocol in workflow.md)
