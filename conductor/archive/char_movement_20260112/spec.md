# Track Spec: Visualisasi Pergerakan Karakter dan Transisi Peta Transit

## Overview
Track ini bertujuan untuk mengimplementasikan representasi visual karakter pemain di dalam `TransitMap` serta mekanik navigasi otomatis antar lokasi. Fokus utamanya adalah memberikan pengalaman eksplorasi yang lebih hidup dengan animasi pergerakan karakter, integrasi transisi peta yang mulus berdasarkan arah mata angin, serta fitur perburuan monster aktif (Grinding).

## Functional Requirements
1.  **Representasi Karakter:** Menampilkan satu unit Sprite2D (Pixel Art) di layar penjelajahan yang mewakili seluruh anggota party.
2.  **Sistem Titik Masuk/Keluar (Portal):** Setiap peta lokasi harus memiliki node `Marker2D` yang menentukan posisi pintu keluar/masuk untuk empat arah mata angin (North, South, East, West).
3.  **Mekanik Auto-walking (Navigasi):**
    *   Saat pemain menekan tombol arah di UI, karakter secara otomatis berjalan menuju Marker pintu yang sesuai.
    *   Setelah mencapai Marker pintu, sistem akan memicu pemuatan map baru.
4.  **Mekanik Grinding (Aktif):**
    *   Tersedia tombol "Grinding" di UI penjelajahan.
    *   Saat ditekan, muncul daftar monster yang tersedia di lokasi tersebut.
    *   Setelah pemain memilih satu monster, karakter akan otomatis berjalan menuju koordinat monster tersebut.
    *   Kontak antara karakter dan monster pilihan akan memicu transisi ke `CombatScene`.
5.  **Tombol Stop:** Tersedia tombol "Stop" yang muncul saat karakter sedang berjalan otomatis. Menekan tombol ini menghentikan karakter secara instan di lokasinya saat ini.
6.  **Logika Muncul Berlawanan:** Saat berpindah map melalui navigasi, karakter otomatis diletakkan di posisi pintu yang berlawanan dengan arah kedatangannya.
7.  **Interupsi Pergerakan (Combat Trigger):**
    *   Jika karakter masuk ke radius deteksi monster liar saat berjalan, monster akan mengejar.
    *   Karakter tidak berhenti berjalan meskipun sedang dikejar, kecuali pemain menekan "Stop".
    *   Jika monster berhasil mencapai/menangkap karakter, pertempuran dimulai secara otomatis.

## Non-Functional Requirements
- **Fluiditas:** Pergerakan karakter harus terasa halus dengan kecepatan yang konsisten.
- **Efisiensi:** Logika pengecekan jarak monster liar selama karakter bergerak harus efisien.

## Acceptance Criteria
- Karakter muncul di lokasi awal atau arah kedatangan sebelumnya dengan benar.
- Tombol navigasi, tombol grinding, dan tombol stop berfungsi mengontrol pergerakan karakter.
- Transisi map terjadi secara otomatis setelah karakter sampai di portal tujuan.
- Pertempuran terpicu jika monster berhasil menyentuh karakter di tengah perjalanannya.
