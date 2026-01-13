# Mekanik Sistem Penyimpanan (Save & Load): DungeonText

## 1. Filosofi Satu Kesempatan (Single Playthrough Slot)
DungeonText menerapkan sistem penyimpanan yang sangat ketat guna mendukung identitas permainan yang Hardcore dan berisiko tinggi. Permainan ini hanya menyediakan **Satu Slot Penyimpanan (Single Playthrough Slot)** untuk setiap instalasi game. Pemain tidak diperbolehkan untuk memiliki lebih dari satu sesi petualangan secara bersamaan. Hal ini bertujuan agar setiap keputusan yang diambil oleh pemain, setiap pertempuran yang dilalui, serta setiap langkah pembangunan kota memiliki bobot tanggung jawab yang nyata. Tidak ada opsi untuk melakukan eksperimen pada slot lain; pemain harus hidup dengan konsekuensi dari pilihan mereka di satu-satunya dunia yang tersedia bagi mereka.

## 2. Mekanisme Penyimpanan Otomatis (Auto-Save) Tanpa Manual Save
Untuk mencegah terjadinya manipulasi data guna menghindari kematian karakter atau kegagalan strategi (Save-Scumming), DungeonText tidak menyediakan fitur simpan manual. Sebagai gantinya, permainan menggunakan sistem **Penyimpanan Otomatis (Auto-Save)** yang bekerja secara berkelanjutan di balik layar. Sistem akan mencatat seluruh progres permainan secara instan pada momen-momen krusial, antara lain: saat terjadi perpindahan map (ketika waktu bertambah 1 jam), sesaat setelah proses rekrutmen karakter di Tavern berakhir, setiap kali pemain keluar dari mode pembangunan kota (Build Mode), serta sesaat sebelum dan sesudah pertempuran besar di dalam grid dimulai. Dengan mekanisme ini, pemain tidak dapat mengulang kembali aksi yang sudah terjadi dengan cara memuat ulang data lama.

## 3. Struktur Data Penyimpanan yang Mendalam
Seluruh informasi permainan akan disimpan ke dalam struktur data yang sangat mendetail guna memastikan keberlanjutan pengalaman pemain. Data yang disimpan mencakup:
*   **Profil Pemain:** Jumlah akumulasi Gold, mata uang premium Gems, tingkat Ranking Guild saat ini, serta statistik Moral Stat yang menentukan identitas pemain di mata dunia.
*   **Data Pasukan (Party):** Detail lengkap dari maksimal 20 karakter anggota party, termasuk statistik manual (STR, INT, AGI, VIT, RES, DEX), kombinasi Trait permanen maupun evolusi dinamis, Job Level pekerjaan, serta seluruh peralatan atau equipment yang sedang digunakan.
*   **Status Dunia:** Posisi koordinat map saat ini, siklus waktu dunia, kondisi cuaca yang sedang aktif, serta daftar misi atau quest yang sedang dijalani beserta progresnya.
*   **Infrastruktur Kota:** Seluruh layout grid 50x50 dari kota pribadi pemain, level bangunan Townhall, kondisi poin kesehatan (HP) setiap bangunan, serta daftar lengkap seluruh item yang tersimpan di dalam Warehouse global.

## 4. Konsekuensi Game Over dan Penghapusan Data Permanen
Sejalan dengan prinsip Hardcore, kondisi **Game Over** (di mana seluruh 20 karakter tewas) akan memicu protokol penghapusan data secara otomatis. Saat layar perpisahan "Perjalananmu Telah Berakhir" muncul, sistem secara permanen akan **Menghapus File Simpanan** tersebut dari penyimpanan perangkat. Tidak ada cara bagi pemain untuk memulihkan progres, level, maupun item yang telah hilang. Pemain diwajibkan untuk memulai "New Game" dari awal pada satu-satunya slot tersebut, menciptakan siklus permainan Roguelike yang benar-benar menantang dan autentik.
