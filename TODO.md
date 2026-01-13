# TODO: Implementasi Arsitektur Modular State

### Fase 1: Membuat Global Signal Bus
- [ ] `[core]` Buat skrip `src/core/GlobalSignals.gd`
  - [ ] `[core]` Deklarasikan sinyal: `party_member_died(character_id: String)`
  - [ ] `[core]` Deklarasikan sinyal: `time_passed_one_hour(hour: int)`
  - [ ] `[core]` Deklarasikan sinyal: `game_over()`
- [ ] `[config]` Daftarkan `GlobalSignals.gd` sebagai Autoload/Singleton di `project.godot` dengan nama `GlobalSignals`

### Fase 2: Refactor Manajer yang Ada
- [ ] `[core]` [Parallel] Refactor `src/core/SaveManager.gd`
  - [ ] `[core]` Hapus `.new()` dari penggunaan dan siapkan untuk Autoload
  - [ ] `[core]` Tambahkan fungsi koneksi sinyal (e.g., `_on_party_member_died`)
- [ ] `[core]` [Parallel] Refactor `src/core/DataLoader.gd`
  - [ ] `[core]` Ubah menjadi Autoload
- [ ] `[core]` [Parallel] Refactor `src/core/AssetManager.gd`
  - [ ] `[core]` Ubah menjadi Autoload
- [ ] `[config]` Daftarkan `SaveManager`, `DataLoader`, dan `AssetManager` sebagai Autoload di `project.godot`

### Fase 3: Membuat Manajer State Baru
- [ ] `[core]` [Parallel] Buat skrip `src/core/PlayerManager.gd`
  - [ ] `[core]` Tambahkan variabel untuk data `gold`, `gems`, `moral_stat`, `guild_ranking`
  - [ ] `[config]` Daftarkan sebagai Autoload dengan nama `PlayerManager`
- [ ] `[core]` [Parallel] Buat skrip `src/core/PartyManager.gd`
  - [ ] `[core]` Tambahkan variabel untuk daftar 20 karakter
  - [ ] `[core]` Tambahkan fungsi untuk mengeluarkan sinyal `party_member_died`
  - [ ] `[config]` Daftarkan sebagai Autoload dengan nama `PartyManager`
- [ ] `[core]` [Parallel] Buat skrip `src/core/WorldManager.gd`
  - [ ] `[core]` Tambahkan variabel untuk `current_map_id`, `play_time_hours`, `weather`
  - [ ] `[core]` Tambahkan fungsi untuk mengeluarkan sinyal `time_passed_one_hour`
  - [ ] `[config]` Daftarkan sebagai Autoload dengan nama `WorldManager`
- [ ] `[core]` [Parallel] Buat skrip `src/core/CityManager.gd`
  - [ ] `[core]` Tambahkan variabel untuk data layout grid 50x50, level Townhall, dan HP bangunan
  - [ ] `[config]` Daftarkan sebagai Autoload dengan nama `CityManager`

### Fase 4: Refactor Skrip yang Bergantung
- [ ] `[entity]` Refactor `src/entities/CombatEntity.gd`
  - [ ] `[entity]` Ganti pemanggilan `.new()` dengan akses Autoload global (e.g., `DataLoader.load_skill_data(...)`)
  - [ ] `[entity]` Keluarkan sinyal ke `GlobalSignals` saat HP mencapai 0
- [ ] `[ui]` Refactor `src/ui/MainMenu.gd`
  - [ ] `[ui]` Ganti instansiasi `SaveManager.new()` dengan akses Autoload global `SaveManager`

### Fase 5: Pengujian Integrasi
- [ ] `[test]` Update `tests/TestCombatSystem.gd`
  - [ ] `[test]` Hapus instansiasi manajer manual (`.new()`)
  - [ ] `[test]` Ganti dengan pemanggilan fungsi dari Autoload global
- [ ] `[test]` Jalankan pengujian integrasi untuk memastikan arsitektur modular berfungsi
