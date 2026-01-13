# Track Spec: Mekanik Eksekusi Skill dan Visualisasi Damage

## Overview
Track ini bertujuan untuk mengimplementasikan sistem pertarungan yang fungsional dan responsif secara visual. Fokus utama adalah pada eksekusi skill otomatis berdasarkan prioritas, perhitungan damage yang nyata, serta pemberian umpan balik visual kepada pemain melalui partikel dan angka kerusakan melayang.

## Functional Requirements
1.  **Sistem Prioritas Skill:** AI karakter harus mengecek daftar skill dari urutan teratas. Skill pertama yang cooldown-nya selesai akan dieksekusi saat Action Bar penuh.
2.  **Mekanik Damage & HP:** Implementasi fungsi `take_damage()` yang mengurangi HP target berdasarkan kalkulasi stat (Strength/Intelligence vs Resistance).
3.  **Damage Pop-ups (Scene FloatingText):**
    *   Warna Merah untuk damage, Hijau untuk heal.
    *   Menampilkan teks naratif seperti "Critical!" atau "Miss".
    *   Animasi melayang ke atas dengan efek fade out minimalis.
4.  **Sistem Partikel (GPUParticles2D):** Menambahkan efek visual saat skill dieksekusi (misal: percikan api untuk Fireball).
5.  **Visualisasi Grid (CombatGrid):**
    *   Overlay garis grid tipis di atas TileMap pertempuran.
    *   Opsi untuk menampilkan angka koordinat (X, Y) di setiap cell grid untuk kebutuhan debug.

## Non-Functional Requirements
- **Efisiensi:** Animasi pop-up dan partikel tidak boleh menghambat performa meskipun terdapat 40 unit (20 vs 20) di grid.
- **Konsistensi:** Gaya pop-up dan partikel harus selaras dengan tema Pixel Art Retro.

## Acceptance Criteria
- Karakter mengeksekusi skill sesuai urutan slot (prioritas).
- HP karakter/musuh berkurang secara akurat dan memicu pop-up damage yang sesuai warna.
- Efek partikel muncul di posisi grid target saat skill mengenai sasaran.
- Garis grid terlihat jelas namun tidak mengganggu imersi visual map.

## Out of Scope
- Animasi karakter yang kompleks (hanya fokus pada partikel dan shader).
- Sistem status effect lanjutan (seperti Poison/Burn yang bertahan lama) di luar shader dasar.
