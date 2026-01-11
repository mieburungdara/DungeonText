# Track Spec: Implementasi Sistem Pertarungan Dasar

## Overview
Track ini berfokus pada pembangunan fondasi teknis untuk sistem pertarungan berbasis grid di DungeonText. Tujuannya adalah untuk mengintegrasikan logika pemuatan data, manajemen grid, dan entitas visual sehingga karakter dan monster dapat dimunculkan dan melakukan pergerakan AI dasar.

## Scope
- Integrasi `DataLoader` untuk memuat data kelas dan karakter secara nyata dalam pertempuran.
- Implementasi sistem penempatan entitas (Spawning) di grid oleh `CombatManager`.
- Implementasi logika pergerakan AI dasar di `CombatEntity` (mendekati musuh/menjauh).
- Visualisasi pergerakan (Heavy vs Agile) di atas grid menggunakan placeholder.

## Success Criteria
- Karakter dan musuh berhasil dimunculkan pada posisi grid yang benar sesuai data JSON.
- Entitas dapat melakukan pergerakan AI (mendekati musuh) setiap kali Action Bar penuh.
- Pergerakan Swordman (Heavy) dan Assassin (Agile) memiliki logika visual/teknis yang berbeda.
- Tidak ada error sintaks atau crash saat simulasi pertempuran dijalankan.
