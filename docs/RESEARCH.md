# Dokumentasi Konsep Game: DungeonText

## 1. Visi Utama
Game RPG berbasis teks yang dikembangkan menggunakan Godot Engine dengan tantangan tinggi (Hardcore/Roguelike) dan skala pertempuran besar.

## 2. Detail Konsep Dasar
*   **Tema/Setting:** Dark Fantasy Open World. Eksplorasi mencakup Dungeon, Castle, Kota, Desa, Ruins, dan Berbagai Bioma.
*   **Mekanik Navigasi Utama:** Contextual Button Menu. Pemain menekan tombol untuk aksi seperti: Pergi ke Utara, Selatan, Barat, Timur (jika lokasi tersedia), Masuk Dungeon, Lihat Inventory, Bicara dengan Pedagang, Beli/Jual Barang.
*   **Sistem Pertarungan Dasar:** 
    *   **Grid-based Combat:** Pertarungan terjadi di sebuah scene khusus berbasis grid.
    *   **Struktur Grid:** Grid bersifat datar tanpa adanya konsep elevasi (ketinggian) atau rintangan (obstacles) yang menghalangi jalur pergerakan karakter.
    *   **Kapasitas Grid:** 1 karakter menempati 1 grid.
    *   **Jarak Serang (Range):** Karakter melee (seperti Swordman atau Slime) memiliki jarak serang 1 grid.
    *   **Animasi Pertarungan:** Karakter bergerak dengan animasi meloncati grid untuk mendekati musuh. Saat grid mereka bersebelahan dan dalam jarak serang, mereka akan bertarung.
    *   **Otomatisasi:** Karakter mengeluarkan skill sendiri secara otomatis; penggunaan item seperti Health Potion dari inventory juga dilakukan secara otomatis oleh karakter jika darah berkurang.
    *   **Kontrol Pemain:** Pemain mengontrol tombol "Serang" untuk memulai atau melanjutkan pertarungan dan tombol "Kabur" jika karakter hampir mati atau situasi mendesak.

## 3. Sistem Karakter & Progresi (Sangat Detail)
*   **Starting Class:** Karakter dimulai sebagai seorang **Novice**.
*   **Class Path:** Karakter hanya dapat mempelajari skill dasar seorang Novice di awal. Karakter bisa naik kelas (Class Promotion) secara linear seperti Swordman ke Paladin, atau Thief ke Assassin.
*   **Batasan Kelas:** Setelah karakter memilih jalur kelas tertentu, karakter tersebut tidak dapat berpindah jalur kelas lain (misal: dari Swordman tidak bisa pindah menjadi Mage).
*   **Stat Resistance:** Setiap karakter memiliki stat **Resistance** yang menentukan seberapa besar ketahanan mereka terhadap efek buruk dari elemen grid atau serangan elemen musuh.
*   **Skill Acquisition (Cara Mendapatkan Skill):** 
    1.  **Level Up:** Mendapatkan skill baru secara otomatis saat naik level sesuai dengan kelasnya.
    2.  **Kondisi Khusus (Hidden/Achievement):** Skill yang didapat melalui kondisi tertentu. Contoh: Karakter mendapatkan skill "Iron Body" setelah berhasil menahan total 1000 damage.
    3.  **Equipment-Based Skills:** Senjata atau armor tertentu memiliki skill yang karakter dapat gunakan. Jika karakter menggunakan equipment tersebut, maka karakter mendapatkan skill dari equipment tersebut pada slot skill-nya.
*   **Skill Tree UI:** Tersedia UI Skill Tree untuk masing-masing karakter sesuai Class dan Job-nya. Pemain dapat menentukan sendiri karakter tersebut mendapatkan skill apa.
*   **Skill Tree Data:** Struktur data disimpan dalam format **JSON**, mendefinisikan skill khusus untuk Class dan Role tertentu.
*   **Mekanik Skill Pertarungan:**
    *   **Area of Effect (AOE):** Skill dapat mengeluarkan serangan yang mempengaruhi area luas, seperti 3 grid vertikal atau 3 grid horizontal.
    *   **Skill Slots:** Karakter memiliki slot terbatas yang diisi oleh skill kelas maupun skill yang didapat dari equipment.

## 4. Sistem Party & Rekrutmen (Reputasi)
*   **Skala Party:** Dimulai dengan 1 karakter novice, pemain dapat menambah anggota tim atau tetap sendiri hingga maksimal **20 karakter dalam 1 party**.
*   **Rekrutmen:** Dilakukan di Tavern atau Guild melalui sistem **Gacha** dengan berbagai tingkat kelangkaan (Common, Rare, Epic, Legendary).
*   **Batasan Rekrutmen (Reputasi):** Karakter dengan ranking tinggi tidak mau direkrut jika reputasi atau ranking guild pemain masih rendah. Hal ini menambah kesan realistis di mana karakter merasa pemain belum memiliki reputasi yang cukup untuk memimpin mereka.
*   **Unit Summon:** Class tertentu seperti **Necromancer** dapat memanggil unit bantuan seperti Skeleton ke dalam grid pertarungan untuk membantu bertarung.

## 5. Kematian Permanen & Risiko (Hardcore)
*   **Perma-death:** Jika karakter mati dalam pertempuran, kematiannya bersifat permanen dan karakter tersebut hilang selamanya (termasuk karakter hasil gacha).
*   **Game Over:** Terjadi jika pemain tidak memiliki satu pun karakter tersisa (seluruh 20 karakter mati semua).
*   **Total Reset:** Jika Game Over terjadi, pemain harus memulai "New Game" dari awal. Seluruh progres, level, inventory permainan sebelumnya, serta item-item yang telah didapatkan akan hilang total.

## 6. Sistem Equipment, Shop & Upgrade
*   **Hierarki Kekuatan:** Ditentukan utama oleh tingkat kelangkaan atau **Rarity** (Common, Rare, Epic, Legendary).
*   **Sistem Bintang (1-5 Stars):** Senjata memiliki status bintang untuk meningkatkan status dasarnya.
*   **Logika Kekuatan:** Rarity jauh lebih penting daripada bintang. Walaupun senjata common memiliki 5 bintang, tetap tidak sebanding dengan senjata legendary 1 bintang.
*   **Monster Drops:** Monster sangat jarang sekali untuk memberikan drop item atau equipment, namun hal itu tetap bisa terjadi dalam peluang kecil.
*   **Sistem Shop:** Tersedia di Kota atau Desa. Pemain dapat menyuruh karakternya pergi ke shop, lalu muncul UI agar pemain dapat membeli secara manual item apa saja yang diperlukan seperti Potion atau Senjata.

## 7. Struktur Dunia, Navigasi & Waktu
*   **Hirarki Dunia:** Dunia yang sangat luas yang dibagi menjadi tingkatan Benua, Negara, Kota, dan Desa.
*   **Mekanik Waktu (Action-based):** 
    *   Waktu berjalan **1 jam setiap kali karakter berpindah map**. 
    *   Berapa lama pun karakter berdiam di suatu map, waktu tetap tidak berjalan (berhenti).
    *   **Siklus Siang & Malam:** Mempengaruhi munculnya monster khusus. Karakter malam seperti Werewolf atau Vampire hanya muncul saat malam hari dan tidak dapat ditemukan di siang hari.
    *   **Kekuatan Monster:** Ada monster yang lemah di malam hari tapi kuat di siang hari (seperti monster tumbuhan), dan ada vampire yang sangat kuat di malam hari.
    *   **Deteksi Malam:** Jarak pandang monster berkurang di malam hari (jarak deteksi grid mengecil), namun ada monster tertentu yang tetap dapat melihat dengan baik pada malam hari.
*   **Sistem Cuaca:** 
    *   Muncul secara random. Hujan mungkin muncul 3 jam sekali atau tidak muncul sama sekali pada hari itu.
    *   Durasi Cuaca: Hujan akan muncul selama 2 jam atau selama 2 kali pemain berpindah map.
    *   **Efek Elemen:** Skill elemen api akan melemah saat terjadi hujan; begitu juga skill air akan melemah jika berada di bioma gurun.
*   **Mekanik Navigasi Wilayah Transit (Forest/Ruins):**
    *   **Directional UI:** Muncul tombol arah (Utara, Timur, Barat, Selatan) untuk berpindah map jika lokasi tersedia.
    *   **Path Blocking & Detection:** Monster memiliki radius pengawasan beberapa grid. Jika karakter memasuki grid pengawasan, monster akan mengejar dan menyerang. Jalur harus dibersihkan dari monster sebelum karakter dapat lanjut ke map berikutnya.
    *   **Auto Behavior:** Pemain memiliki opsi untuk mengatur karakter agar Otomatis Menyerang atau Otomatis Kabur saat diserang atau terdeteksi oleh monster.
    *   **Spawn Monster:** Saat karakter diam di map, 1 monster akan spawn setiap 1 menit secara tanpa batas selama karakter masih ada di map tersebut.
*   **Fast Travel:** Sistem teleportasi tersedia di kota untuk berpindah cepat ke kota lain yang sudah ditemukan dengan biaya uang.
*   **No Stamina System:** Karakter tidak memiliki sistem kelelahan. Pemain dapat terus bertualang tanpa perlu beristirahat atau makan untuk memulihkan tenaga.
*   **No Mount System:** Seluruh perjalanan dilakukan dengan berjalan kaki untuk memastikan eksplorasi maksimal dan pertemuan event di map.

## 8. Quest, Moralitas & Resource Gathering
*   **Guild Ranking:** Bersifat reward. Pemain mengambil misi di guild atau tavern sesuai rankingnya (E ke S). Pemain hanya dapat mengambil **1 misi** saja dalam satu waktu. Jika berhasil, ranking akan meningkat dan membuka akses ke quest serta rekrutmen karakter yang lebih tinggi.
*   **Dynamic Map Quest:** Quest bisa muncul secara acak di map dengan pemberitahuan. Pemain dapat memilih untuk menolong atau membiarkan, yang akan mempengaruhi Stat Moral pemain.
*   **Moralitas NPC:** Pemain dapat bertemu dengan NPC yang lewat di map dan dapat memilih untuk **merampok** NPC tersebut atau tidak, yang juga mempengaruhi Stat Moral.
*   **Stat Moral & Dampaknya:**
    *   **Harga & Akses Toko:** Moral tinggi (Hero) mendapatkan diskon di kota-kota besar dan akses ke area suci. Moral rendah (Villain) mendapatkan harga mahal di kota biasa namun memiliki akses ke **Black Market** (Pasar Gelap) yang menjual barang langka dan terlarang.
    *   **Konflik & Loyalitas Party:** Karakter dengan prinsip kuat seperti Paladin bisa menolak bergabung atau keluar dari tim jika Moral pemain terlalu rendah.
    *   **Jalur Cerita:** Moral menentukan pilihan dialog, jalur quest utama, dan ending permainan.
    *   **Buff Elemen:** Moral tinggi memberikan buff pada skill Cahaya/Penyembuh, sedangkan Moral rendah memberikan buff pada skill Kegelapan/Serangan.
*   **Main Quest:** Memiliki struktur main quest dengan sub-quest di dalamnya untuk memberikan rasa progres permainan.
*   **Resource Gathering & Jobs:**
    *   **Alchemy:** Tanaman muncul tersebar acak di forest dan spawn setiap 10 detik sekali.
    *   **Pekerjaan (Mining & Logging):** Membutuhkan peralatan kerja (Pickaxe/Axe). Peralatan tidak memiliki durabilitas (tidak bisa rusak). Tingkat kualitas alat serta level job karakter yang meningkat akan mempercepat kecepatan pengumpulan resource.
    *   **Efisiensi Kelompok:** Jika memiliki lebih dari 1 karakter, saat menambang semua karakter akan mencari sumber daya di map tersebut dan menambang bersama agar proses lebih cepat.

## 9. Sistem Pembangunan Kota (Player City)
*   **Land Acquisition:** Pemain dapat menemukan reruntuhan desa atau area kosong untuk dijadikan kota sendiri setelah membersihkannya dari monster.
*   **Grid Pembangunan:** Luas area kota adalah **50x50 Grid**.
*   **Sistem Townhall (Pusat Kota):**
    *   Pemain harus membangun dan melakukan **Upgrade Townhall** untuk membuka akses pembangunan lainnya.
    *   **Syarat Upgrade Townhall:** Membutuhkan Resource yang mencukupi, populasi minimal beberapa karakter, mengalahkan Boss tertentu di dungeon terdekat, dan kondisi Moral Stat.
    *   **Identitas Kota:** Jika Moral Stat pemain minus (negatif) saat upgrade, pemain mendapatkan pilihan kota terbangun dengan cara **Kota Penjahat (Villain City)**.
    *   **Batasan Kapasitas Bangunan:** Level 1 (1 bangunan), Level 2 (3 bangunan), Level 3 (5 bangunan), Level 4 (7 bangunan), Level 5 (10 bangunan).
    *   **Unlock Mekanik:** Saat Townhall naik level, UI memunculkan pilihan jenis bangunan baru. Pemain juga dapat upgrade bangunan yang sudah ada dengan menekannya.
*   **Mekanik Bangunan & Tower:** Build mode bebas di grid 50x50. Tower pertahanan memiliki radius serang sejauh 5 grid. Pemain bisa menugaskan 20 karakter party sebagai Petani, Penjaga Toko, atau Penjaga Kota.
*   **Base Defense Event:** Monster menyerang dalam gelombang; Tower menembak otomatis; Pemain harus melindungi bangunan agar HP-nya tidak mencapai 0.

## 10. Mekanik Dungeon Elemental
*   **Elemental Grid Tiles:** Di dalam Dungeon Elemental, grid pertempuran memiliki status elemen seperti Api, Air, atau Listrik.
*   **Efek Grid:** Karakter yang berdiri di atasnya akan terkena damage atau efek status setiap giliran jika tidak memiliki Resistance yang cukup.

## 11. Sistem Ekonomi & Mata Uang (Dual Currency)
*   **Gold:** Mata uang yang didapatkan dari hasil grinding (mengalahkan monster) atau dengan berjualan item. Digunakan untuk transaksi di Shop, biaya Teleportasi, dan pembangunan kota.
*   **Gems:** Mata uang premium yang didapatkan dari pembelian di dalam aplikasi. Gems dapat digunakan untuk ditukarkan dengan Gold, melakukan Gacha karakter, mempercepat jalannya permainan, serta untuk fitur-fitur yang membantu pemain dalam bermain lebih cepat dan memudahkan pemain.

## 12. Sistem Inventory & Class Porter (Support)
*   **Kapasitas Inventory Standar:** Karakter petarung memiliki kapasitas terbatas sebanyak **3 slot**.
*   **Class Khusus: Porter (Pembawa Barang):**
    *   **Kapasitas:** Memiliki kapasitas besar sebanyak **10 slot**. Dihitung sebagai salah satu karakter dalam party.
    *   **Combat Mode:** Porter tidak ikut bertarung dan akan otomatis menjauh dari monster untuk mengamankan diri saat pertempuran dimulai.
    *   **Fungsi Support:** Dapat melemparkan Potion ke arah karakter yang bertarung dengan batas jarak lempar sejauh **5 grid**. Jika ada lebih dari satu petarung, Porter dapat melempar ke siapa saja yang masuk dalam jangkauan grid-nya.

---
*Terakhir diperbarui: 2026-01-11*