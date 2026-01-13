# Tech Stack: DungeonText

## Engine & Bahasa
*   **Godot Engine:** Versi 4.x
*   **Bahasa Pemrograman:** GDScript
*   **Animation System:** Tween (Godot 4) untuk simulasi pergerakan grid.
*   **Scene Management:** Sistem Loading Screen perantara untuk inisialisasi data combat yang aman.

## Manajemen Data
*   **Format Data:** JSON (untuk data modular karakter, skill, item, monster, dll.)

## Struktur Proyek
*   **Arsitektur:** Modular (folder `src/core`, `src/entities`, `src/ui`, `data/`, `docs/`, `tests/`)
*   **Pola Desain:** Menggunakan pendekatan Modular State dengan Autoload (Singleton) untuk manajer global.
