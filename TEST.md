# Rencana Pengujian: Verifikasi Arsitektur Modular State

## Fase 1: Pembaruan Skrip Pengujian
1.  **Analisis `TestCombatSystem.gd`:** Membaca skrip pengujian yang ada di `tests/TestCombatSystem.gd` untuk memahami cara kerjanya saat ini.
2.  **Refactor Skrip:** Memperbarui skrip `TestCombatSystem.gd` untuk menghapus instansiasi manajer secara manual (`.new()`) dan menggantinya dengan akses langsung ke Autoloads yang telah terdaftar (misalnya, `SaveManager`, `DataLoader`, `PartyManager`).
3.  **Verifikasi Panggilan:** Memastikan skrip pengujian memanggil `CombatManager` untuk menginisialisasi pertempuran menggunakan data dari `PartyManager` yang kini bersifat global.

## Fase 2: Eksekusi dan Verifikasi
1.  **Menjalankan Tes:** Mengeksekusi skrip `tests/TestCombatSystem.gd` yang telah diperbarui menggunakan Godot Engine dalam mode headless untuk mensimulasikan pemuatan data, *spawning* entitas, dan satu siklus logika AI.
2.  **Verifikasi Output:** Menganalisis output konsol atau file log yang dihasilkan oleh skrip pengujian untuk memastikan tidak ada error dan semua manajer (Autoloads) berhasil diinisialisasi dan diakses dengan benar.
3.  **Pengecekan Kode Akhir:** Menjalankan helper `check_syntax.ps1` sekali lagi untuk memastikan tidak ada *error* atau *warning* baru yang muncul di seluruh basis kode setelah refactoring.
