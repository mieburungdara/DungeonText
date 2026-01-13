# Track Plan: Sistem Pemunculan Monster dan Aktivasi Grinding di Map

## Phase 1: Pembaruan Data dan Infrastruktur Spawn
Tujuan: Menyiapkan data titik spawn dan sistem instansiasi monster liar dengan visualisasi aman.

- [x] Task: Pembaruan file JSON lokasi (contoh `forest_whispers.json`, `ruins_of_old_keep.json`) untuk menyertakan data pemunculan. [878e1a6]
  - [ ] Sub-task: Tambahkan array `spawn_points` yang berisi daftar koordinat `Vector2` spesifik untuk setiap lokasi map.
  - [ ] Sub-task: Pastikan setiap lokasi memiliki minimal 15-20 titik spawn agar pemilihan 5-10 monster terasa variatif.
- [x] Task: Implementasi fungsi `spawn_monsters_on_map()` di dalam `src/ui/TransitMap.gd`. [8e16b3d]
  - [ ] Sub-task: Logika pemilihan jumlah monster acak (Randomize antara 5 hingga 10 unit).
  - [ ] Sub-task: Logika pemilihan titik spawn unik (tanpa duplikasi) dari daftar `spawn_points` di JSON.
  - [ ] Sub-task: Instansiasi objek monster menggunakan `EntityBase.tscn`.
  - [ ] Sub-task: Integrasi dengan `AssetManager` untuk memuat sprite; pastikan menggunakan `placeholder.png` secara otomatis jika aset monster belum tersedia.
  - [ ] Sub-task: Masukkan setiap instans monster yang berhasil di-spawn ke dalam array `active_monsters` untuk manajemen state di map.
- [x] Task: Conductor - User Manual Verification 'Phase 1: Pembaruan Data dan Infrastruktur Spawn' (Protocol in workflow.md) [8e16b3d]

## Phase 2: Implementasi AI Wandering dan Pengejaran Teritorial
Tujuan: Membuat monster liar memiliki perilaku dinamis yang terbatas pada wilayah asalnya.

- [x] Task: Penambahan variabel state pada `src/entities/CombatEntity.gd` khusus untuk mode penjelajahan map. [c13dfca]
  - [ ] Sub-task: Tambahkan variabel `spawn_origin` (Vector2), `territory_radius` (float), dan `is_returning` (bool).
- [x] Task: Implementasi fungsi `ai_wandering()` di `CombatEntity.gd`. [cd43265]
  - [ ] Sub-task: Logika pemilihan titik target acak di dalam grid yang masih berada dalam jangkauan `territory_radius` dari `spawn_origin`.
  - [ ] Sub-task: Gunakan Tween untuk menggerakkan sprite monster ke titik wandering tersebut secara halus.
  - [ ] Sub-task: Tambahkan Timer acak agar monster tidak bergerak terus-menerus (ada jeda diam).
- [x] Task: Implementasi Logika Pengejaran Teritorial (Chasing logic). [09c9888]
- [x] Task: Conductor - User Manual Verification 'Phase 2: Implementasi AI Wandering dan Pengejaran Teritorial' (Protocol in workflow.md) [09c9888]

## Phase 3: Integrasi Fitur Grinding dan Mekanik Reset Map
Tujuan: Menghubungkan unit visual di map dengan antarmuka menu Grinding dan sistem transisi map yang bersih.

- [x] Task: Sinkronisasi array `active_monsters` dengan `MonsterList` pada menu Grinding di `TransitMap.gd`. [59cc14a]
  - [ ] Sub-task: Bersihkan daftar UI lama sebelum memuat daftar monster yang benar-benar ada di layar saat ini.
  - [ ] Sub-task: Pastikan sinyal `pressed` pada tombol buru terhubung ke instans monster spesifik yang dipilih pemain.
- [x] Task: Implementasi perburuan aktif; saat tombol buru ditekan, karakter pemain berjalan otomatis (Tween) menuju posisi monster tersebut untuk memicu combat. [59cc14a]
- [x] Task: Implementasi Logika Pembersihan (Cleanup) dan Reset Map. [ba1b023]
- [x] Task: Conductor - User Manual Verification 'Phase 3: Integrasi Fitur Grinding dan Mekanik Reset Map' (Protocol in workflow.md) [ba1b023]