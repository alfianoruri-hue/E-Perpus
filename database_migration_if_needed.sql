-- JALANKAN HANYA JIKA tabel mahasiswa LAMA BELUM memiliki kolom rfid_uid.
-- Jangan jalankan jika kolom rfid_uid sudah ada.
ALTER TABLE mahasiswa ADD COLUMN rfid_uid VARCHAR(50) NULL;
-- Setelahnya, periksa apakah UID perlu diberi indeks unik. Jalankan hanya jika belum ada indeks unik pada rfid_uid:
-- ALTER TABLE mahasiswa ADD UNIQUE KEY uq_mahasiswa_rfid_uid (rfid_uid);
