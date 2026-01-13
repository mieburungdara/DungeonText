# Riset: Implementasi Sistem State Modular di Godot Engine untuk DungeonText

## 1. Pendekatan Arsitektur Modular State
Dalam pengembangan DungeonText, sebuah permainan RPG yang kompleks dengan banyak sistem interaksi dan data dinamis, pendekatan arsitektur "Modular State" merupakan pilihan yang sangat strategis. Konsep ini bertujuan untuk memecah pengelolaan seluruh data dan logika permainan ke dalam modul-modul yang lebih kecil, mandiri, dan berinteraksi secara longgar. Berbeda dengan pendekatan monolitik di mana satu objek utama mengelola segalanya, modular state mempromosikan pemisahan tanggung jawab yang jelas, memudahkan skalabilitas, pengujian, dan pemeliharaan kode. Hal ini sangat krusial mengingat skala permainan DungeonText yang melibatkan 20 karakter party, pembangunan kota 50x50, dan sistem Hardcore yang menuntut konsistensi data tinggi.

## 2. Struktur Modul State Manager Terpisah
Setiap aspek utama permainan akan memiliki "State Manager" atau "Service" yang bertanggung jawab penuh atas pengelolaan data dan logika terkait domainnya. Misalnya, daripada memiliki satu `GameManager` yang menampung semua informasi, kita akan memiliki beberapa manajer spesifik:
*   **`PlayerManager`**: Bertanggung jawab atas data profil pemain (Gold, Gems, Ranking Guild, Stat Moral).
*   **`PartyManager`**: Mengelola daftar 20 karakter party, status inventory global, dan pengaturan logistik belanja otomatis.
*   **`WorldManager`**: Mengontrol status dunia (current map ID, waktu, cuaca) dan memuat/mengatur data lokasi dari file JSON.
*   **`CityManager`**: Mengelola status kota pemain, layout grid 50x50, level Townhall, serta daftar bangunan yang ada dan kondisi HP-nya.
*   **`SaveManager`**: Bertanggung jawab secara eksklusif untuk proses Auto-Save dan Load data ke/dari satu slot penyimpanan terenkripsi, serta penanganan Total Reset saat Game Over.
Setiap manajer ini akan diimplementasikan sebagai Node singleton (Autoload) di Godot agar mudah diakses dari mana saja tanpa perlu referensi manual.

## 3. Pemisahan Data dari Logika Implementasi
Dalam arsitektur modular state, prinsip pemisahan data dan logika sangat ditekankan. Data statis yang mendefinisikan item, skill, karakter, kelas, dan monster akan tetap disimpan dalam format JSON modular yang sudah kita buat (`data/classes/`, `data/skills/`, dll.). Data dinamis yang merepresentasikan kondisi permainan saat ini (seperti HP karakter, inventaris party, atau status bangunan kota) akan disimpan dalam bentuk objek data murni, seperti `Dictionary` GDScript atau custom `Resource` (`.tres`). Objek data ini bersifat pasif dan tidak mengandung logika permainan aktif. Logika untuk memanipulasi data-data ini sepenuhnya menjadi tanggung jawab manajer masing-masing. Misalnya, `PartyManager` akan memuat data karakter dari `DataLoader` dan menyimpan instans data status kesehatan karakter dalam sebuah `Dictionary` yang diakses oleh `CombatEntity` saat pertempuran.

## 4. Komunikasi Antar Modul Melalui Sinyal Global (Global Signals)
Agar modul-modul yang terpisah ini dapat berinteraksi tanpa menciptakan ketergantungan yang kaku, komunikasi akan dilakukan secara asinkron menggunakan sistem "Global Signals" di Godot. Setiap manajer dapat mengeluarkan sinyal ketika terjadi perubahan signifikan pada datanya, dan manajer lain yang berkepentingan dapat mendengarkan sinyal tersebut. Contoh:
*   `PartyManager` dapat mengeluarkan sinyal `party_member_died(character_id)` ketika salah satu anggota party gugur.
*   `SaveManager` akan mendengarkan sinyal tersebut dan memicu proses Auto-Save. Jika sinyal ini diikuti oleh `all_party_members_dead()`, `SaveManager` akan memicu protokol penghapusan save file dan transisi ke Scene Game Over.
*   `WorldManager` dapat mengeluarkan sinyal `time_passed_one_hour(new_hour)` setiap kali waktu dunia maju. `CityManager` bisa mendengarkan ini untuk memicu produksi pertanian otomatis.
Pendekatan sinyal ini memastikan modul tetap terpisah, fleksibel, dan mengurangi risiko bug yang muncul dari coupling yang erat.

## 5. Implementasi Modular State di Godot
Untuk mengimplementasikan modular state, setiap manajer akan diatur sebagai **Autoload** (Singleton) di Godot. Ini memungkinkan mereka untuk selalu aktif di sepanjang siklus hidup permainan dan dapat diakses dari mana saja (misalnya, `PlayerManager.gold_amount`). `DataLoader` juga akan menjadi Autoload untuk memastikan data JSON dapat diakses secara global oleh semua manajer yang membutuhkannya untuk menginisialisasi status. Dengan demikian, `Scene` di Godot akan lebih fokus pada visualisasi dan interaksi UI, sementara logika permainan yang kompleks dipegang oleh manajer-manajer state ini.
