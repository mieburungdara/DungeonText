# Plan: Implementasi Arsitektur Modular State

Fase ini berfokus pada refactoring kode yang ada untuk mengadopsi arsitektur Modular State yang lebih bersih dan terorganisir, serta mendaftarkan setiap manajer sebagai Autoload (Singleton) di Godot.

## Fase 1: Membuat Global Signal Bus
1.  **Buat `GlobalSignals.gd`:** Buat skrip baru di `src/core/` yang berfungsi sebagai bus sinyal global. Skrip ini hanya akan berisi deklarasi sinyal (contoh: `signal party_member_died(character_id)`).
2.  **Daftarkan sebagai Autoload:** Daftarkan `GlobalSignals.gd` sebagai Autoload di `project.godot` dengan nama `GlobalSignals` agar dapat diakses secara global.

## Fase 2: Refactor Manajer yang Ada
1.  **`SaveManager.gd`:**
    *   Ubah skrip agar dapat diakses sebagai Autoload.
    *   Hubungkan fungsinya ke sinyal dari `GlobalSignals`. Contoh: `GlobalSignals.party_member_died.connect(save_game)`.
2.  **`DataLoader.gd` & `AssetManager.gd`:**
    *   Refactor kedua skrip ini menjadi Autoload dengan nama `DataLoader` dan `AssetManager` untuk akses data global yang mudah.
3.  **Daftarkan sebagai Autoload:** Tambahkan `SaveManager.gd`, `DataLoader.gd`, dan `AssetManager.gd` ke dalam daftar Autoload di `project.godot`.

## Fase 3: Membuat Manajer State Baru
1.  **`PlayerManager.gd`:**
    *   Buat skrip di `src/core/` untuk mengelola data Gold, Gems, dan Stat Moral.
    *   Daftarkan sebagai Autoload dengan nama `PlayerManager`.
2.  **`PartyManager.gd`:**
    *   Buat skrip di `src/core/` untuk mengelola daftar 20 karakter, inventory, dan pengaturan belanja otomatis.
    *   Skrip ini akan mengeluarkan sinyal seperti `party_member_died`.
    *   Daftarkan sebagai Autoload dengan nama `PartyManager`.
3.  **`WorldManager.gd`:**
    *   Buat skrip di `src/core/` untuk mengelola waktu dunia, cuaca, dan `current_map_id`.
    *   Skrip ini akan mengeluarkan sinyal seperti `time_passed_one_hour`.
    *   Daftarkan sebagai Autoload dengan nama `WorldManager`.
4.  **`CityManager.gd`:**
    *   Buat skrip di `src/core/` untuk mengelola data pembangunan kota (layout 50x50, level Townhall, HP bangunan).
    *   Daftarkan sebagai Autoload dengan nama `CityManager`.

## Fase 4: Refactor Skrip yang Bergantung
1.  **`CombatManager.gd` & `CombatEntity.gd`:**
    *   Hapus instansiasi manual (`.new()`) dari manajer-manajer di dalamnya.
    *   Ganti semua pemanggilan dengan akses Autoload global (contoh: `DataLoader.load_class_data(...)` atau `PartyManager.get_party_members()`).
    *   Pastikan skrip ini mengeluarkan sinyal ke `GlobalSignals` untuk memberitahu manajer lain tentang kejadian di pertempuran.
2.  **`MainMenu.gd`:**
    *   Ubah skrip agar menggunakan `SaveManager` sebagai Autoload global, bukan membuat instans baru.

## Fase 5: Pengujian Integrasi
1.  **Update `TestCombatSystem.gd`:** Ubah skrip pengujian agar tidak lagi membuat instans manajer secara manual, melainkan mengandalkan Autoload yang sudah terdaftar di `project.godot`.
2.  **Jalankan Pengujian:** Jalankan kembali tes untuk memastikan semua sistem masih berfungsi dengan baik setelah refactoring ke arsitektur modular.
