# Track Plan: Visualisasi Pergerakan Karakter dan Transisi Peta Transit

## Phase 1: Infrastruktur Player dan Portal
Tujuan: Menampilkan karakter pemain (dengan fallback placeholder) dan menyiapkan titik navigasi di map.

- [x] Task: Penambahan Node `Sprite2D` untuk Player di `TransitMap.tscn`. [8c41bdc]
- [x] Task: Penempatan Node `Marker2D` sebagai portal (N, S, E, W) di `TransitMap.tscn`. [8c41bdc]
- [x] Task: Conductor - User Manual Verification 'Phase 1: Infrastruktur Player dan Portal' (Protocol in workflow.md) [8c41bdc]

## Phase 2: Mekanik Auto-walking, Tombol Stop, dan Transisi Map
Tujuan: Menggerakkan karakter ke target, memberikan kontrol penuh kepada pemain, dan menangani perpindahan lokasi.

- [x] Task: Implementasi fungsi `move_to_target(target_pos)` menggunakan Tween di `TransitMap.gd`. [8c41bdc]
- [x] Task: Implementasi Tombol "Stop" di UI Penjelajahan. [8c41bdc]
- [x] Task: Integrasi tombol navigasi mata angin dengan fungsi auto-walking menuju Marker pintu. [8c41bdc]
- [x] Task: Implementasi logika transisi scene dan posisi "Muncul Berlawanan". [8c41bdc]
- [x] Task: Conductor - User Manual Verification 'Phase 2: Mekanik Auto-walking, Tombol Stop, dan Transisi Map' (Protocol in workflow.md) [8c41bdc]

## Phase 3: Implementasi Fitur Grinding Aktif
Tujuan: Memberikan antarmuka bagi pemain untuk memilih dan memburu monster tertentu di map secara proaktif.

- [x] Task: Pembuatan UI Daftar Monster untuk menu Grinding bergaya Medieval Scroll. [8c41bdc]
- [x] Task: Implementasi logika berjalan otomatis menuju monster pilihan pemain. [8c41bdc]
- [x] Task: Conductor - User Manual Verification 'Phase 3: Implementasi Fitur Grinding Aktif' (Protocol in workflow.md) [8c41bdc]

## Phase 4: Sistem Deteksi Ancaman dan Pengejaran Selama Berjalan
Tujuan: Mengelola interaksi dengan monster liar yang mengejar saat karakter sedang dalam proses berjalan otomatis.

- [x] Task: Implementasi monitoring real-time posisi karakter selama durasi Tween berjalan. [8c41bdc]
- [x] Task: Integrasi pengecekan radius deteksi monster liar (Aggro) secara terus-menerus. [8c41bdc]
- [x] Task: Logika pemicu combat otomatis jika monster pengejar berhasil menangkap (bersentuhan dengan) karakter di tengah perjalanannya. [8c41bdc]
- [x] Task: Conductor - User Manual Verification 'Phase 4: Sistem Deteksi Ancaman dan Pengejaran Selama Berjalan' (Protocol in workflow.md) [8c41bdc]
