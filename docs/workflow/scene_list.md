# Daftar Scene Godot (.tscn): DungeonText

## 1. Scene Menu Utama (MainMenu.tscn)
Scene ini berfungsi sebagai layar pembuka permainan yang mengimplementasikan gaya visual Static Cinematic Art. Di dalamnya terdapat latar belakang berupa ilustrasi statis pemandangan kastil tua di atas bukit dengan suasana langit yang dramatis. Antarmuka scene ini mencakup tombol-tombol navigasi klasik seperti Start untuk memulai petualangan baru, Load untuk memuat data permainan, dan Options untuk pengaturan, yang semuanya disusun secara rapi di samping ilustrasi utama dengan tipografi medieval yang konsisten.

## 2. Scene Peta Dunia (WorldMap.tscn)
WorldMap.tscn adalah antarmuka interaktif skala makro yang menyajikan hirarki geografi dunia DungeonText yang sangat luas secara menyeluruh. Scene ini menampilkan peta yang mencakup tingkatan Benua (Continent), Negara atau Kerajaan (Kingdom), Kota (City), hingga tingkatan Desa (Village). Pemain dapat mengakses scene ini dengan cara menekan Minimap pada layar utama untuk melihat progres penjelajahan mereka di seluruh penjuru dunia.

## 3. Scene Wilayah Transit (TransitMap.tscn)
Scene ini merupakan komponen inti untuk penjelajahan wilayah antara kota, seperti Forest (Hutan), Ruins (Reruntuhan), atau Dungeon (Penjara Bawah Tanah). TransitMap.tscn menggunakan sistem TileMap Godot 4 yang dicat secara manual untuk menciptakan berbagai bioma. Di dalam scene ini terdapat logika tombol arah mata angin (Utara, Timur, Barat, Selatan) untuk berpindah map, sistem pemunculan atau spawn monster setiap 1 menit secara otomatis, serta mekanik Path Blocking di mana monster dapat menghalangi jalur pergerakan pemain.

## 4. Scene Sistem Lingkungan (EnvironmentSystem.tscn)
EnvironmentSystem.tscn bertugas menangani seluruh perubahan kondisi alam secara dinamis di layar permainan. Scene ini mengelola penggunaan Shader malam tipis yang memberikan efek redup saat siklus malam hari tiba tanpa mengganggu keterbacaan teks. Selain itu, scene ini juga mengatur pemunculan partikel garis hujan yang turun menyamping serta indikator khusus pada HUD yang menunjukkan waktu (bertambah 1 jam setiap pindah map) dan kondisi cuaca saat ini secara real-time.

## 5. Scene Pertempuran Grid (CombatGrid.tscn)
Scene ini adalah pusat dari seluruh aksi pertempuran otomatis yang melibatkan hingga 20 karakter party dan banyak musuh. CombatGrid.tscn mengimplementasikan sistem Real-time Simultaneous di mana seluruh unit bergerak dan menyerang secara bersamaan berdasarkan kecepatan Agility masing-masing. Scene ini menangani logika grid datar, perhitungan jarak serang 1 grid untuk melee, serta mekanisme serangan luas atau AOE yang dapat mencakup area 3 grid secara vertikal maupun horizontal.

## 6. Scene Dasar Entitas (EntityBase.tscn)
EntityBase.tscn berfungsi sebagai fondasi atau parent scene untuk seluruh karakter pemain dan monster di dalam game. Scene ini menyertakan Node Sprite2D untuk visualisasi karakter bergaya Pixel Art Retro (resolusi 16x16 atau 32x32 pixel). Di dalamnya juga terpasang sistem partikel untuk efek serangan serta koleksi Shaders status untuk menampilkan perubahan visual saat karakter terkena efek racun (hijau), api atau Burn (shader merah), es atau Freeze (shader biru), maupun efek berkedip saat menerima serangan.

## 7. Scene Bar Kesehatan (HealthBarOverlay.tscn)
Scene ini merupakan komponen UI kecil yang terpasang secara konstan tepat di atas sprite setiap entitas, baik itu karakter pemain maupun monster. HealthBarOverlay.tscn menampilkan bar kesehatan (Health Bar) yang memberikan informasi vital mengenai sisa darah karakter secara instan selama eksplorasi maupun saat berada di tengah pertempuran grid yang ramai.

## 8. Scene Teks Melayang (FloatingText.tscn)
FloatingText.tscn digunakan untuk memberikan umpan balik visual yang responsif selama pertempuran. Scene ini memunculkan teks melayang (Pop-up) di atas sprite karakter untuk memberitahukan besaran damage yang diterima, jumlah pemulihan kesehatan (seperti "+50 HP"), atau menampilkan nama kemampuan khusus atau skill yang sedang diaktifkan oleh karakter tersebut.

## 9. Scene Kota Pemain (PlayerCity.tscn)
Scene ini mengelola fitur pembangunan kota pribadi pemain pada lahan seluas 50x50 Grid. PlayerCity.tscn memiliki sistem Build Mode yang memunculkan panduan grid transparan dan umpan balik penempatan berupa bayangan bangunan (Ghost Image) yang berwarna Hijau jika lokasi valid atau Merah jika terhalang. Scene ini juga mengelola transisi ke Mode Hapus untuk meruntuhkan bangunan yang sudah ada.

## 10. Scene Dasar Bangunan (BuildingBase.tscn)
BuildingBase.tscn adalah fondasi untuk semua struktur yang dapat dibangun di kota. Scene ini dibedakan berdasarkan skala grid-nya, mencakup Townhall dengan ukuran masif 6x6 Grid serta bangunan fasilitas seperti Pertanian (Farm), Player Shop, dan Warehouse yang berukuran 3x3 Grid. Setiap bangunan di dalam scene ini menyimpan data poin kesehatan (HP) sendiri untuk mendukung mekanisme pertahanan kota saat diserang monster.

## 11. Scene Tower Pertahanan (DefenseTower.tscn)
Scene khusus ini mewakili struktur pertahanan otomatis di kota pemain. DefenseTower.tscn dilengkapi dengan logika AI yang mampu mendeteksi dan menembak musuh secara otomatis apabila terdapat monster yang masuk ke dalam radius serangan sejauh 5 grid dari posisi tower tersebut berada.

## 12. Scene Antarmuka Gudang (WarehouseUI.tscn)
WarehouseUI.tscn menangani sistem penyimpanan global di kota pemain. Scene ini mengatur kapasitas inventaris awal sebanyak 50 slot dan mengelola penambahan 10 slot setiap kali level gudang ditingkatkan. Di dalamnya juga terdapat logika integrasi sumber daya otomatis yang memotong jumlah stok bahan secara langsung saat pemain melakukan aktivitas pembangunan atau peracikan ramuan Alchemy.

## 13. Scene Manajemen Karakter (CharacterManagement.tscn)
Scene ini adalah pusat pengelolaan 20 karakter party yang menggunakan sistem Character Tab System. Di bagian sisi kiri layar terdapat daftar nama seluruh anggota tim yang disusun secara vertikal agar mudah dipilih. Bagian sisi kanan scene akan menampilkan panel detail dinamis yang mencakup pengaturan 3 slot inventory untuk petarung atau 10 slot untuk Porter, slot equipment, slot skill, serta menu pengaturan persiapan belanja otomatis sebelum berpetualang.

## 14. Scene Alokasi Statistik (StatAllocationUI.tscn)
Sub-scene ini berfungsi sebagai antarmuka bagi pemain untuk membagikan poin statistik secara manual setiap kali karakter naik level. Pemain dapat mengalokasikan poin ke dalam enam statistik utama yaitu Strength, Intelligence, Agility, Vitality, Resistance, dan Dexterity untuk menentukan spesialisasi peran masing-masing karakter di dalam tim.

## 15. Scene Pohon Kemampuan (SkillTreeUI.tscn)
SkillTreeUI.tscn menyediakan antarmuka bagi pemain untuk menentukan perkembangan kemampuan karakter sesuai dengan Class dan Job mereka. Seluruh tampilan dan percabangan skill di dalam scene ini dibuat secara dinamis dengan membaca struktur data dari file JSON eksternal yang mendefinisikan skill khusus untuk setiap jalur kelas.

## 16. Scene Rekrutmen Tavern (TavernRecruitment.tscn)
Scene ini mengelola proses penambahan anggota baru melalui sistem Gacha di Tavern atau Guild. TavernRecruitment.tscn menampilkan daftar karakter yang tersedia secara statis tanpa animasi yang rumit. Saat sebuah nama karakter ditekan, akan muncul panel informasi detail di sampingnya yang menyertakan tombol Recruit beserta harga Gold yang dibutuhkan untuk merekrut karakter tersebut.

## 17. Scene Perilaku Porter (PorterSupport.tscn)
PorterSupport.tscn berisi logika AI khusus untuk kelas Porter di dalam medan tempur grid. Scene ini mengatur agar unit pembawa barang selalu bergerak otomatis menjauh dari jangkauan monster untuk mengamankan diri, namun tetap berusaha berada dalam jarak yang cukup dekat untuk dapat melemparkan Potion bantuan ke arah rekan tim yang sedang bertarung dalam jangkauan lemparan 5 grid.

## 18. Scene Menu Toko (ShopMenu.tscn)
ShopMenu.tscn menangani aktivitas perdagangan di Kota atau Desa dengan gaya visual Minimalist List View. Antarmuka scene ini menampilkan daftar barang beserta ikon dan harga di atas latar belakang perkamen. Terdapat fitur tombol Arrow (Panah) untuk menentukan kuantitas barang yang ingin dibeli atau dijual secara manual sebelum menekan tombol Beli yang berada di posisi bawah.

## 19. Scene Pasar Gelap (BlackMarketUI.tscn)
Scene khusus ini hanya dapat diakses oleh pemain apabila Stat Moral mereka berada pada angka negatif atau minus. BlackMarketUI.tscn menyediakan berbagai barang langka, peralatan terlarang, serta item unik lainnya yang tidak tersedia di toko-toko biasa di kota besar, memberikan keuntungan tersendiri bagi pemain yang menempuh jalur sebagai Villain.

## 20. Scene Papan Quest (GuildBoard.tscn)
GuildBoard.tscn berfungsi sebagai pusat pengambilan misi petualangan di Guild atau Tavern. Scene ini mengatur batasan pengambilan hanya 1 misi utama dalam satu waktu dan menampilkan daftar quest yang tersedia berdasarkan Ranking Guild pemain (E hingga S). Di dalamnya juga terdapat antarmuka untuk memantau progres sub-quest dari misi yang sedang dijalani.

## 21. Scene Antarmuka Dialog (DialogUI.tscn)
DialogUI.tscn adalah sarana interaksi naratif yang mengimplementasikan sistem Side Portrait UI. Saat percakapan terjadi, scene ini akan memunculkan potret karakter yang berukuran besar di sisi layar untuk merepresentasikan pembicara, sementara teks dialog ditampilkan di bagian tengah layar dengan latar belakang gulungan kertas perkamen kuno.

## 22. Scene Efek Naik Level (LevelUpEffect.tscn)
Scene ini bertugas memberikan visualisasi perayaan saat seorang karakter naik level. LevelUpEffect.tscn memunculkan teks emas bertuliskan "LEVEL UP!" di atas sprite karakter yang bersangkutan, diiringi dengan partikel kilatan bintang pixel art dan angka-angka kecil yang melayang ke atas menunjukkan peningkatan statistik (seperti +5 HP atau +1 ATK).

## 23. Scene Toko Permata (GemsStoreUI.tscn)
GemsStoreUI.tscn merupakan antarmuka untuk pengelolaan mata uang premium Gems. Di dalam scene ini, pemain dapat melakukan transaksi pembelian Gems melalui aplikasi, serta melakukan penukaran Gems menjadi Gold atau menggunakannya untuk fitur-fitur percepatan progres permainan dan bantuan fitur lainnya.

## 24. Scene Game Over (GameOver.tscn)
Scene terakhir ini menangani kondisi kekalahan total saat seluruh 20 karakter party tewas. GameOver.tscn menampilkan layar yang meredup dengan Shader hitam pekat pada tekstur perkamen yang tampak rusak atau terbakar. Di tengah layar muncul teks kaligrafi besar "Perjalananmu Telah Berakhir" beserta narasi tentang hilangnya seluruh progres, serta tombol tunggal untuk melakukan reset total dan memulai perjalanan baru dari awal.
