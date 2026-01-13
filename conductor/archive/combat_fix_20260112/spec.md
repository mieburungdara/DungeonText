# Track Spec: Perbaikan Spawning Monster dan Karakter di Combat Mode

## Overview
Track ini bertujuan untuk memperbaiki masalah kritis di mana karakter dan monster tidak muncul (invisible/missing) saat scene berpindah ke `CombatGrid.tscn`. Masalah ini teridentifikasi disebabkan oleh penggunaan `Node2D.new()` alih-alih instansiasi scene `.tscn` yang lengkap, serta logika inisialisasi visual yang tidak konsisten.

## Functional Requirements
1.  **Instansiasi Scene yang Benar:** `CombatManager` harus memuat `EntityBase.tscn` saat membuat karakter dan monster, bukan membuat node kosong.
2.  **Sinkronisasi Data:** `CombatScene.gd` harus benar-benar mengambil data dari `PartyManager` dan `WorldManager` (Autoload) saat `_ready()`.
3.  **Visualisasi Placeholder:** Memastikan `CombatEntity` selalu memiliki tekstur (minimal placeholder) jika aset asli tidak ditemukan.
4.  **Logika AI Combat:** Mengaktifkan kembali logika `approach_nearest_enemy` dan serangan agar unit tidak diam saja.

## Acceptance Criteria
- Saat masuk ke combat, karakter pemain muncul di sisi kiri grid.
- Monster muncul di sisi kanan grid.
- Semua unit memiliki bar HP dan sprite (atau placeholder).
- Unit bergerak mendekat dan saling menyerang.
