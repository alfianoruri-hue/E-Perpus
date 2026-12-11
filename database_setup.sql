-- E-Perpus RFID Integration
-- Jalankan di phpMyAdmin > database perpustakaan > tab SQL.
-- Jika tabel mahasiswa sudah ada, CREATE TABLE IF NOT EXISTS tidak menghapus data lama.

CREATE DATABASE IF NOT EXISTS perpustakaan
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE perpustakaan;

CREATE TABLE IF NOT EXISTS mahasiswa (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nama VARCHAR(100) NOT NULL,
    nim VARCHAR(30) NOT NULL,
    jurusan VARCHAR(100) NOT NULL,
    rfid_uid VARCHAR(50) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_mahasiswa_nim (nim),
    UNIQUE KEY uq_mahasiswa_rfid_uid (rfid_uid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS rfid_pending_registrations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nama VARCHAR(100) NOT NULL,
    nim VARCHAR(30) NOT NULL,
    jurusan VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    rfid_uid VARCHAR(50) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME NULL,
    PRIMARY KEY (id),
    KEY idx_pending_status_id (status, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS rfid_scans (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    rfid_uid VARCHAR(50) NOT NULL,
    event_type VARCHAR(30) NOT NULL DEFAULT 'scan',
    status VARCHAR(30) NOT NULL,
    nama VARCHAR(100) NULL,
    nim VARCHAR(30) NULL,
    jurusan VARCHAR(100) NULL,
    message VARCHAR(255) NULL,
    scanned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_rfid_scans_id (id),
    KEY idx_rfid_scans_nim (nim),
    KEY idx_rfid_scans_time (scanned_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Setelah menjalankan file ini, periksa tabel mahasiswa.
-- Jika tabel lama sudah ada, pastikan memiliki kolom: nama, nim, jurusan, rfid_uid, created_at.
-- File ini tidak menghapus atau menimpa data mahasiswa yang sudah ada.
