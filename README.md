# Integrasi E-Perpus: Website + ESP-12F + RC522 + MySQL

Paket ini mempertahankan website HTML yang dikirim dan menambahkan alur pendaftaran KTM serta pencatatan tap RFID melalui PHP/MySQL.

## Isi paket

- `index.html` — website yang telah ditambah menu **Pendaftaran KTM Mahasiswa**, daftar kartu MySQL, riwayat tap, dan indikator verifikasi KTM pada daftar peminjaman.
- `api/db.php` — koneksi PHP ke MySQL.
- `api/start-card-registration.php` — menyiapkan pendaftaran untuk satu KTM.
- `api/cancel-card-registration.php` — membatalkan pendaftaran yang menunggu.
- `api/rfid.php` — menerima UID dari ESP-12F, memeriksa/ mendaftarkan kartu, dan menyimpan riwayat tap.
- `api/students.php` — mengambil daftar KTM yang terdaftar.
- `api/latest-rfid.php` — mengambil riwayat tap terbaru untuk ditampilkan website.
- `database_setup.sql` — membuat tabel yang dibutuhkan.
- `database_migration_if_needed.sql` — opsi migrasi jika tabel `mahasiswa` lama belum punya kolom `rfid_uid` (jalankan hanya jika kolom memang belum ada).
- `arduino/ESP12F_RFID_LCD_MySQL.ino` — sketch ESP-12F + RFID RC522 + LCD 16x2 + Wi-Fi + API.
- `Perpustakaan_Syariah_dan_Hukum_Revisi_asli.html` — salinan sumber website asli sebagai cadangan.

## A. Pasang berkas pada XAMPP

1. Cadangkan folder website lama sebelum menyalin berkas.
2. Salin isi folder `perpustakaan` dari ZIP ke `C:\xampp\htdocs\perpustakaan\`.
3. Pastikan URL website menjadi `http://localhost/perpustakaan/`.
4. Buka XAMPP Control Panel, lalu nyalakan Apache dan MySQL.
5. Jangan membuka `index.html` dengan klik ganda (`file://`). Fungsi integrasi menggunakan `fetch()` ke API, jadi website harus dibuka melalui Apache/XAMPP.

## B. Siapkan database di phpMyAdmin

1. Buka `http://localhost/phpmyadmin`.
2. Pilih database `perpustakaan`.
3. Klik tab **SQL**.
4. Buka `database_setup.sql` dengan editor teks, salin seluruh isinya ke tab SQL phpMyAdmin, kemudian klik **Go/Kirim**.
5. Periksa tabel `mahasiswa`, `rfid_pending_registrations`, dan `rfid_scans`.
6. Jika tabel `mahasiswa` sudah ada, pastikan kolom `nama`, `nim`, `jurusan`, `rfid_uid`, dan `created_at` tersedia. Jangan jalankan file migrasi jika kolom `rfid_uid` sudah ada.

Konfigurasi database di `api/db.php` menggunakan XAMPP standar: user `root`, password kosong. Sesuaikan jika instalasi MySQL Anda memakai password atau port lain.

## C. Siapkan sketch ESP-12F

1. Buka `arduino/ESP12F_RFID_LCD_MySQL.ino` di Arduino IDE.
2. Ganti `NAMA_WIFI` dan `PASSWORD_WIFI` dengan jaringan Wi-Fi 2,4 GHz Anda. Jangan membagikan password tersebut.
3. Pastikan alamat pada `API_URL` menggunakan IP laptop yang menjalankan XAMPP. Nilai contoh pada sketch adalah `192.168.1.22`; cek kembali dengan `ipconfig` jika alamat berubah.
4. Laptop dan ESP-12F harus berada pada jaringan yang sama. Jika Windows Firewall meminta izin, izinkan Apache pada jaringan privat.
5. Pasang library `MFRC522`, `LiquidCrystal I2C`, dan `ArduinoJson` di Arduino IDE. `SPI`, `Wire`, Wi-Fi, dan HTTPClient berasal dari core ESP8266.
6. Pilih board ESP8266 yang sesuai, pilih COM yang terdeteksi, lalu upload. Buka Serial Monitor pada `115200`.

### Wiring yang diasumsikan

RC522:
- SDA/SS → GPIO5
- SCK → GPIO14
- MOSI → GPIO13
- MISO → GPIO12
- RST → GPIO4
- 3.3V → 3V3, GND → GND

LCD I2C 16x2:
- SDA → D4/GPIO2
- SCL → D3/GPIO0
- VCC sesuai spesifikasi modul, GND → GND

Pastikan sinyal I2C tidak ditarik ke 5 V. GPIO0 dan GPIO2 memengaruhi proses boot ESP8266; pastikan modul I2C tidak menahan keduanya LOW saat boot.

## D. Cara mendaftarkan KTM melalui website

1. Buka `http://localhost/perpustakaan/` dan login admin melalui halaman yang sudah ada.
2. Buka menu **Pendaftaran KTM Mahasiswa**.
3. Isi nama, NIM, dan jurusan mahasiswa.
4. Klik **MULAI PENDAFTARAN KTM**. Website akan menyimpan satu pendaftaran yang menunggu tap.
5. Tempelkan kartu yang akan didaftarkan pada RC522.
6. ESP mengirim UID ke `api/rfid.php`; server menghubungkan UID dengan mahasiswa di MySQL. Website akan memperbarui daftar KTM dan menunjukkan aktivitas tap.
7. Untuk membatalkan proses yang menunggu, gunakan tombol pembatalan di halaman tersebut.

Satu proses pendaftaran aktif pada satu waktu. Jika UID yang ditap sudah terdaftar, server akan mengembalikan pemilik kartu yang ada dan tidak menghabiskan pendaftaran yang menunggu.

## E. Uji kartu

- **Kartu terdaftar:** Serial Monitor dan LCD menampilkan nama, NIM, dan jurusan berdasarkan MySQL.
- **Kartu belum terdaftar dan tidak ada proses pendaftaran menunggu:** Serial Monitor/LCD menolak kartu.
- **Sedang ada pendaftaran menunggu:** tap kartu yang belum terdaftar akan mendaftarkan kartu tersebut ke mahasiswa yang disiapkan di website.
- Browser website menampilkan riwayat tap terbaru pada menu pendaftaran KTM.

Untuk menguji API melalui browser, alamat `http://localhost/perpustakaan/api/rfid.php` akan menjawab `Gunakan metode POST`; itu wajar, karena pembacaan UID dikirim menggunakan POST oleh ESP.

## Batasan penting pada versi ini

Website asli menggunakan `localStorage` untuk akun pengguna, buku, dan pesanan peminjaman. Paket ini menambahkan identitas kartu dan riwayat tap ke MySQL, serta menandai pesanan yang ada di `localStorage` browser tersebut ketika NIM dari kartu cocok. Ini belum memigrasikan seluruh akun/buku/pesanan website ke MySQL. Karena itu, data pesanan website tetap berada pada browser/profil yang sama. Agar seluruh transaksi tersinkron lintas komputer/perangkat, fungsi akun dan peminjaman perlu dimigrasikan juga ke API/MySQL pada tahap berikutnya.

Jika website sebelumnya dibuka dengan klik ganda (`file://`), `localStorage` untuk alamat tersebut berbeda dari `http://localhost/perpustakaan/`. Saat mulai menggunakan XAMPP, akun dan pesanan lama bisa tidak tampil karena origin browser berbeda. Simpan/cadangkan data lama sebelum beralih.

Paket ini ditujukan untuk prototipe di jaringan lokal. Endpoint pendaftaran KTM belum memiliki autentikasi admin sisi server; jangan membuka API ke internet sebelum menambahkan autentikasi dan pembatasan akses yang layak.
