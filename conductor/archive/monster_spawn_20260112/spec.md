# Track Spec: Sistem Pemunculan Monster dan Aktivasi Grinding di Map

## Overview
Track ini bertujuan untuk menghidupkan fitur penjelajahan dengan memunculkan monster secara fisik di atas `TransitMap` dengan perilaku AI sederhana (Wandering dan Chasing). Hal ini memungkinkan mekanisme "Path Blocking" dan "Grinding" berjalan sesuai rencana konsep permainan.

## Functional Requirements
1.  **Definisi Spawn Points:** Memperbarui data JSON lokasi untuk menyertakan daftar koordinat `spawn_points`.
2.  **Logika Inisialisasi Monster:**
    *   Saat `TransitMap` dimuat, sistem memunculkan 5 hingga 10 monster secara acak pada titik-titik spawn yang tersedia.
    *   Setiap monster menggunakan `placeholder.png` jika aset asli belum tersedia.
3.  **Mekanik Wandering (Patroli Lokal):**
    *   Monster secara berkala akan bergerak secara acak ke grid di sekitarnya dalam radius tertentu dari titik asalnya (Spawn Point).
    *   Monster tidak akan berjalan keluar dari batas wilayah teritorialnya.
4.  **Mekanik Chasing & Teritorial:**
    *   Monster mulai mengejar (Aggro) jika karakter pemain masuk ke radius deteksi.
    *   Jika karakter pemain keluar dari radius pengejaran maksimal, monster berhenti mengejar dan kembali ke titik asalnya untuk melanjutkan perilaku Wandering.
5.  **Integrasi Grinding:** Menghubungkan unit monster di map dengan antarmuka menu Grinding agar karakter dapat memburu mereka secara aktif.
6.  **Mekanik Reset on Entry:** Seluruh populasi monster di map di-reset saat pemain berpindah map dan masuk kembali.

## Non-Functional Requirements
- **Animasi Halus:** Pergerakan Wandering dan kembali ke asal harus menggunakan Tween agar tidak kaku.
- **Efisiensi AI:** Logika monitoring jarak harus dioptimalkan untuk performa.

## Acceptance Criteria
- 5-10 monster muncul di map dengan visualisasi yang aman.
- Monster terlihat bergerak-gerak kecil di sekitar titik spawn mereka.
- Monster mengejar pemain jika dekat, dan kembali ke asal jika pemain menjauh.
- Tombol Grinding berhasil memicu perburuan ke monster di layar.
