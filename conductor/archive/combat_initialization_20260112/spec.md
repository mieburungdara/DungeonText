# Track Spec: Implementasi Inisialisasi, Spawning, dan Loading Screen Combat

## Overview
Track ini bertujuan untuk memperbaiki masalah layar kosong pada `CombatGrid.tscn` dengan mengimplementasikan alur transfer data yang aman melalui Loading Screen. Sistem akan memproses data party dan pasukan musuh di balik layar sebelum menampilkan grid pertempuran yang sudah terisi penuh.

## Functional Requirements
1.  **Encounter State Management:**
    *   `TransitMap.gd` menyimpan ID monster pemicu ke `WorldManager.active_encounter_id`.
    *   Alih-alih langsung ke `CombatGrid`, transisi diarahkan ke `LoadingScreen.tscn`.
2.  **Loading Screen Logic:**
    *   Menampilkan visual statis (tekstur perkamen) dengan indikator teks "Mempersiapkan Pertempuran...".
    *   Memproses pemuatan data karakter (Party) dan kalkulasi pasukan musuh (Scaling) di balik layar.
3.  **Logika Spawning & Scaling (CombatManager):**
    *   Menghitung jumlah musuh (1-20) dan komposisi (varian/campuran) berdasarkan level monster di map.
    *   Menempatkan entitas ke koordinat grid yang benar (Pemain di Kiri, Musuh di Kanan).
4.  **Scene Switch Final:** Setelah data siap, Loading Screen otomatis berpindah ke `CombatGrid.tscn` yang sudah terinisialisasi.

## Non-Functional Requirements
- **Visual:** Loading Screen mengikuti estetika "Medieval Scroll Style".
- **Performance:** Memastikan memori dibersihkan dari scene sebelumnya sebelum pertempuran dimulai.

## Acceptance Criteria
- Pemain melihat Loading Screen saat berpindah dari Map ke Combat.
- Saat Combat dimuat, seluruh karakter dan monster sudah muncul di grid masing-masing.
- Logika jumlah monster (1-20) bekerja sesuai dengan level ancaman di map.
