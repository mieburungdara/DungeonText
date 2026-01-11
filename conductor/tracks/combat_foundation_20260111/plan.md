# Track Plan: Implementasi Sistem Pertarungan Dasar

## Phase 1: Integrasi Data dan Spawning
Tujuan: Memastikan entitas dapat dimuat dari JSON dan ditempatkan di grid dengan benar.

- [ ] Task: Integrasi `DataLoader` ke dalam `CombatManager` untuk pemuatan party dan wave musuh.
- [ ] Task: Implementasi fungsi `place_entity_on_grid` dengan validasi okupansi grid.
- [ ] Task: Penambahan logika inisialisasi visual otomatis (Sprite + HealthBar) saat entitas masuk grid.
- [ ] Task: Conductor - User Manual Verification 'Phase 1: Integrasi Data dan Spawning' (Protocol in workflow.md)

## Phase 2: Logika AI dan Pergerakan
Tujuan: Mengimplementasikan sistem Action Bar dan logika pergerakan otomatis berdasarkan peran dan sifat.

- [ ] Task: Implementasi sistem pengisian Action Bar real-time di `CombatEntity` berdasarkan Agility.
- [ ] Task: Implementasi logika pergerakan `approach_nearest_enemy` untuk petarung.
- [ ] Task: Implementasi perbedaan visual antara pergerakan `Heavy` (Swordman) dan `Agile`.
- [ ] Task: Implementasi logika dasar `move_away_from_enemies` untuk Porter dan unit penakut (Trait Coward).
- [ ] Task: Conductor - User Manual Verification 'Phase 2: Logika AI dan Pergerakan' (Protocol in workflow.md)

## Phase 3: Fitur Khusus dan Sinkronisasi
Tujuan: Menambahkan mekanik khusus seperti Stealth dan sinkronisasi status.

- [ ] Task: Implementasi mekanik Stealth untuk kelas Assassin (tidak terlihat sepanjang 5 grid).
- [ ] Task: Sinkronisasi pembaruan Health Bar dan umpan balik visual saat entitas berpindah.
- [ ] Task: Conductor - User Manual Verification 'Phase 3: Fitur Khusus dan Sinkronisasi' (Protocol in workflow.md)
