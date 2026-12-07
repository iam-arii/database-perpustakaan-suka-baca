-- ============================================================
-- Database   : perpustakaan_suka_baca
-- Studi kasus: administrasi peminjaman & pengembalian buku
-- Target     : MySQL 8.0+ dan MariaDB 10.4+
-- Impor      : phpMyAdmin > Import > pilih database.sql
-- Catatan    : hanya DDL + DML, tanpa kode aplikasi/ORM/migration
-- ============================================================

CREATE DATABASE IF NOT EXISTS perpustakaan_suka_baca
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE perpustakaan_suka_baca;

SET NAMES utf8mb4;

-- Bersihkan tabel lama agar skrip aman dijalankan berulang (tabel anak lebih dulu)
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS detail_peminjaman;
DROP TABLE IF EXISTS peminjaman;
DROP TABLE IF EXISTS buku_penulis;
DROP TABLE IF EXISTS buku;
DROP TABLE IF EXISTS anggota;
DROP TABLE IF EXISTS petugas;
DROP TABLE IF EXISTS penulis;
DROP TABLE IF EXISTS kategori;
SET FOREIGN_KEY_CHECKS = 1;

-- Tabel kategori: referensi pengelompokan buku
CREATE TABLE kategori (
  id_kategori   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nama_kategori VARCHAR(50)  NOT NULL,
  deskripsi     VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id_kategori),
  UNIQUE KEY uq_kategori_nama (nama_kategori)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel penulis: data pengarang yang terhubung ke buku lewat tabel buku_penulis
CREATE TABLE penulis (
  id_penulis      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nama_penulis    VARCHAR(100) NOT NULL,
  kewarganegaraan VARCHAR(50)  DEFAULT NULL,
  PRIMARY KEY (id_penulis)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel petugas: staf penjaga perpustakaan yang menangani transaksi
CREATE TABLE petugas (
  id_petugas    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nama_petugas  VARCHAR(100) NOT NULL,
  jabatan       VARCHAR(50)  NOT NULL,
  no_telepon    VARCHAR(20)  DEFAULT NULL,
  tanggal_masuk DATE         NOT NULL,
  status        ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (id_petugas)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel anggota: data anggota perpustakaan yang berhak meminjam buku
CREATE TABLE anggota (
  id_anggota     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nama_anggota   VARCHAR(100) NOT NULL,
  alamat         VARCHAR(255) DEFAULT NULL,
  no_telepon     VARCHAR(20)  DEFAULT NULL,
  email          VARCHAR(100) DEFAULT NULL,
  tanggal_daftar DATE         NOT NULL,
  status         ENUM('aktif','nonaktif','diblokir') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (id_anggota),
  UNIQUE KEY uq_anggota_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel buku: katalog buku beserta harga dan stok
CREATE TABLE buku (
  id_buku       INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_kategori   INT UNSIGNED  NOT NULL,
  judul         VARCHAR(200)  NOT NULL,
  penerbit      VARCHAR(100)  DEFAULT NULL,
  tahun_terbit  YEAR          DEFAULT NULL,
  isbn          VARCHAR(20)   DEFAULT NULL,
  harga         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  stok_total    INT UNSIGNED  NOT NULL DEFAULT 0,
  stok_tersedia INT UNSIGNED  NOT NULL DEFAULT 0,
  status        ENUM('tersedia','habis','rusak') NOT NULL DEFAULT 'tersedia',
  PRIMARY KEY (id_buku),
  UNIQUE KEY uq_buku_isbn (isbn),
  KEY idx_buku_kategori (id_kategori),
  CONSTRAINT fk_buku_kategori FOREIGN KEY (id_kategori)
    REFERENCES kategori (id_kategori)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel buku_penulis: penghubung many-to-many antara buku dan penulis
CREATE TABLE buku_penulis (
  id_buku    INT UNSIGNED NOT NULL,
  id_penulis INT UNSIGNED NOT NULL,
  peran      ENUM('penulis','penerjemah','ilustrator') NOT NULL DEFAULT 'penulis',
  PRIMARY KEY (id_buku, id_penulis),
  KEY idx_buku_penulis_penulis (id_penulis),
  CONSTRAINT fk_buku_penulis_buku FOREIGN KEY (id_buku)
    REFERENCES buku (id_buku)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_buku_penulis_penulis FOREIGN KEY (id_penulis)
    REFERENCES penulis (id_penulis)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel peminjaman: header transaksi peminjaman yang dilakukan anggota
CREATE TABLE peminjaman (
  id_peminjaman       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_anggota          INT UNSIGNED NOT NULL,
  id_petugas          INT UNSIGNED NOT NULL,
  tanggal_pinjam      DATE         NOT NULL,
  tanggal_jatuh_tempo DATE         NOT NULL,
  status              ENUM('dipinjam','sebagian_kembali','selesai','terlambat') NOT NULL DEFAULT 'dipinjam',
  dibuat_pada         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_peminjaman),
  KEY idx_peminjaman_anggota (id_anggota),
  KEY idx_peminjaman_petugas (id_petugas),
  CONSTRAINT fk_peminjaman_anggota FOREIGN KEY (id_anggota)
    REFERENCES anggota (id_anggota)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_peminjaman_petugas FOREIGN KEY (id_petugas)
    REFERENCES petugas (id_petugas)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabel detail_peminjaman: rincian buku per transaksi, termasuk pengembalian dan denda
CREATE TABLE detail_peminjaman (
  id_detail       INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_peminjaman   INT UNSIGNED  NOT NULL,
  id_buku         INT UNSIGNED  NOT NULL,
  jumlah          INT UNSIGNED  NOT NULL DEFAULT 1,
  harga_satuan    DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  tanggal_kembali DATE          DEFAULT NULL,
  denda           DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  status          ENUM('dipinjam','dikembalikan','hilang') NOT NULL DEFAULT 'dipinjam',
  PRIMARY KEY (id_detail),
  UNIQUE KEY uq_detail_peminjaman_buku (id_peminjaman, id_buku),
  KEY idx_detail_buku (id_buku),
  CONSTRAINT fk_detail_peminjaman FOREIGN KEY (id_peminjaman)
    REFERENCES peminjaman (id_peminjaman)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_detail_buku FOREIGN KEY (id_buku)
    REFERENCES buku (id_buku)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data contoh: 10 kategori buku
INSERT INTO kategori (id_kategori, nama_kategori, deskripsi) VALUES
  (1,  'Fiksi',      'Novel, cerpen, dan karya fiksi lainnya'),
  (2,  'Non-Fiksi',  'Buku pengetahuan umum dan esai'),
  (3,  'Sains',      'Ilmu pengetahuan alam dan sains populer'),
  (4,  'Teknologi',  'Komputer, rekayasa, dan teknologi informasi'),
  (5,  'Sejarah',    'Sejarah nasional dan dunia'),
  (6,  'Biografi',   'Kisah hidup tokoh'),
  (7,  'Anak',       'Buku cerita dan edukasi anak'),
  (8,  'Komik',      'Komik dan novel grafis'),
  (9,  'Agama',      'Buku keagamaan dan spiritual'),
  (10, 'Bahasa',     'Kamus, tata bahasa, dan pembelajaran bahasa');

-- Data contoh: 10 penulis
INSERT INTO penulis (id_penulis, nama_penulis, kewarganegaraan) VALUES
  (1,  'Andrea Hirata',              'Indonesia'),
  (2,  'Pramoedya Ananta Toer',      'Indonesia'),
  (3,  'Tere Liye',                  'Indonesia'),
  (4,  'Yuval Noah Harari',          'Israel'),
  (5,  'Bill Gates',                 'Amerika Serikat'),
  (6,  'Raditya Dika',               'Indonesia'),
  (7,  'Dee Lestari',                'Indonesia'),
  (8,  'Habiburrahman El Shirazy',   'Indonesia'),
  (9,  'Henry Manampiring',          'Indonesia'),
  (10, 'J.K. Rowling',               'Inggris');

-- Data contoh: 10 petugas perpustakaan
INSERT INTO petugas (id_petugas, nama_petugas, jabatan, no_telepon, tanggal_masuk, status) VALUES
  (1,  'Andi Pratama',      'Kepala Perpustakaan', '081200000001', '2015-01-05', 'aktif'),
  (2,  'Sri Wahyuni',       'Pustakawan',          '081200000002', '2016-03-12', 'aktif'),
  (3,  'Joko Susilo',       'Staf Sirkulasi',      '081200000003', '2017-07-01', 'aktif'),
  (4,  'Rini Astuti',       'Staf Administrasi',   '081200000004', '2018-02-14', 'aktif'),
  (5,  'Bambang Hermawan',  'Staf Layanan',        '081200000005', '2018-09-20', 'aktif'),
  (6,  'Dewi Anggraini',    'Pustakawan',          '081200000006', '2019-04-08', 'aktif'),
  (7,  'Eko Prasetyo',      'Staf Sirkulasi',      '081200000007', '2020-06-15', 'aktif'),
  (8,  'Fitri Handayani',   'Staf Administrasi',   '081200000008', '2021-01-11', 'aktif'),
  (9,  'Gunawan Setiawan',  'Staf Katalog',        '081200000009', '2021-08-23', 'aktif'),
  (10, 'Hesti Purwanti',    'Staf Sirkulasi',      '081200000010', '2022-03-30', 'aktif');

-- Data contoh: 10 anggota perpustakaan
INSERT INTO anggota (id_anggota, nama_anggota, alamat, no_telepon, email, tanggal_daftar, status) VALUES
  (1,  'Budi Santoso',      'Jl. Merdeka No. 1, Jakarta',      '081300000001', 'budi.santoso@example.com',   '2021-02-01', 'aktif'),
  (2,  'Siti Aminah',       'Jl. Melati No. 2, Bandung',       '081300000002', 'siti.aminah@example.com',    '2021-05-17', 'aktif'),
  (3,  'Agus Wijaya',       'Jl. Kenanga No. 3, Surabaya',     '081300000003', 'agus.wijaya@example.com',    '2021-09-09', 'aktif'),
  (4,  'Rina Marlina',      'Jl. Anggrek No. 4, Yogyakarta',   '081300000004', 'rina.marlina@example.com',   '2022-01-14', 'aktif'),
  (5,  'Dedi Kurniawan',    'Jl. Mawar No. 5, Semarang',       '081300000005', 'dedi.kurniawan@example.com', '2022-04-22', 'aktif'),
  (6,  'Maya Sari',         'Jl. Dahlia No. 6, Medan',         '081300000006', 'maya.sari@example.com',      '2022-08-30', 'aktif'),
  (7,  'Fajar Nugroho',     'Jl. Cempaka No. 7, Makassar',     '081300000007', 'fajar.nugroho@example.com',  '2023-01-19', 'aktif'),
  (8,  'Lestari Wulandari', 'Jl. Flamboyan No. 8, Denpasar',   '081300000008', 'lestari.w@example.com',      '2023-06-05', 'aktif'),
  (9,  'Hendra Gunawan',    'Jl. Bougenville No. 9, Palembang', '081300000009', 'hendra.gunawan@example.com', '2023-11-27', 'aktif'),
  (10, 'Nurul Hidayah',     'Jl. Kamboja No. 10, Balikpapan',  '081300000010', 'nurul.hidayah@example.com',  '2024-02-13', 'aktif');

-- Data contoh: 12 buku
INSERT INTO buku (id_buku, id_kategori, judul, penerbit, tahun_terbit, isbn, harga, stok_total, stok_tersedia, status) VALUES
  (1,  1,  'Laskar Pelangi',                    'Bentang Pustaka',                2005, '9789793062792',  85000.00, 5, 5, 'tersedia'),
  (2,  1,  'Bumi Manusia',                      'Lentera Dipantara',              1980, '9789799731234', 120000.00, 4, 3, 'tersedia'),
  (3,  1,  'Hujan',                             'Gramedia Pustaka Utama',         2016, '9786020324784',  95000.00, 6, 6, 'tersedia'),
  (4,  3,  'Sapiens: Riwayat Singkat Umat Manusia', 'Kepustakaan Populer Gramedia', 2011, '9786024243539', 150000.00, 3, 1, 'tersedia'),
  (5,  4,  'The Road Ahead',                    'Penguin Books',                  1995, '9780140243512', 110000.00, 2, 1, 'tersedia'),
  (6,  1,  'Manusia Setengah Salmon',           'GagasMedia',                     2011, '9789797805869',  75000.00, 4, 4, 'tersedia'),
  (7,  1,  'Perahu Kertas',                     'Bentang Pustaka',                2009, '9789793062891',  90000.00, 5, 5, 'tersedia'),
  (8,  9,  'Ayat-Ayat Cinta',                   'Republika',                      2004, '9789793601854',  88000.00, 3, 2, 'tersedia'),
  (9,  2,  'Filosofi Teras',                    'Penerbit Buku Kompas',           2018, '9786024125187',  98000.00, 6, 5, 'tersedia'),
  (10, 7,  'Harry Potter dan Batu Bertuah',     'Gramedia Pustaka Utama',         1997, '9789796555966', 125000.00, 4, 4, 'tersedia'),
  (11, 1,  'Pulang',                            'Republika',                      2015, '9786020821788',  92000.00, 4, 4, 'tersedia'),
  (12, 7,  'Harry Potter dan Kamar Rahasia',    'Gramedia Pustaka Utama',         1998, '9789796555973', 125000.00, 3, 2, 'tersedia');

-- Data contoh: 12 relasi buku-penulis (many-to-many)
INSERT INTO buku_penulis (id_buku, id_penulis, peran) VALUES
  (1,  1,  'penulis'),
  (2,  2,  'penulis'),
  (3,  3,  'penulis'),
  (4,  4,  'penulis'),
  (5,  5,  'penulis'),
  (6,  6,  'penulis'),
  (7,  7,  'penulis'),
  (8,  8,  'penulis'),
  (9,  9,  'penulis'),
  (10, 10, 'penulis'),
  (11, 3,  'penulis'),
  (12, 10, 'penulis');

-- Data contoh: 10 transaksi peminjaman
INSERT INTO peminjaman (id_peminjaman, id_anggota, id_petugas, tanggal_pinjam, tanggal_jatuh_tempo, status, dibuat_pada) VALUES
  (1,  1,  2,  '2026-10-01', '2026-10-08', 'selesai',          '2026-10-01 09:15:00'),
  (2,  2,  4,  '2026-10-03', '2026-10-10', 'selesai',          '2026-10-03 10:20:00'),
  (3,  3,  2,  '2026-10-05', '2026-10-12', 'dipinjam',         '2026-10-05 13:05:00'),
  (4,  4,  6,  '2026-10-06', '2026-10-13', 'dipinjam',         '2026-10-06 08:45:00'),
  (5,  5,  5,  '2026-10-15', '2026-10-22', 'terlambat',        '2026-10-15 14:30:00'),
  (6,  6,  9,  '2026-10-20', '2026-10-27', 'selesai',          '2026-10-20 11:10:00'),
  (7,  7,  7,  '2026-11-25', '2026-12-02', 'dipinjam',         '2026-11-25 09:00:00'),
  (8,  8,  10, '2026-11-05', '2026-11-12', 'sebagian_kembali', '2026-11-05 16:25:00'),
  (9,  9,  3,  '2026-11-26', '2026-12-03', 'dipinjam',         '2026-11-26 10:40:00'),
  (10, 10, 8,  '2026-11-10', '2026-11-17', 'selesai',          '2026-11-10 15:50:00');

-- Data contoh: 16 detail peminjaman (buku yang dipinjam, kembali, dan denda)
INSERT INTO detail_peminjaman (id_detail, id_peminjaman, id_buku, jumlah, harga_satuan, tanggal_kembali, denda, status) VALUES
  (1,  1,  1,  1,  85000.00, '2026-10-07',     0.00, 'dikembalikan'),
  (2,  1,  3,  1,  95000.00, '2026-10-08',     0.00, 'dikembalikan'),
  (3,  2,  2,  1, 120000.00, '2026-10-09',     0.00, 'dikembalikan'),
  (4,  2,  7,  1,  90000.00, '2026-10-12',  4000.00, 'dikembalikan'),
  (5,  3,  4,  1, 150000.00, NULL,            0.00, 'dipinjam'),
  (6,  4,  9,  1,  98000.00, NULL,            0.00, 'dipinjam'),
  (7,  5,  8,  1,  88000.00, NULL,            5000.00, 'dipinjam'),
  (8,  6,  10, 1, 125000.00, '2026-10-27',     0.00, 'dikembalikan'),
  (9,  6,  6,  1,  75000.00, '2026-10-27',     0.00, 'dikembalikan'),
  (10, 7,  5,  1, 110000.00, NULL,            0.00, 'dipinjam'),
  (11, 8,  11, 1,  92000.00, '2026-11-15',  6000.00, 'dikembalikan'),
  (12, 8,  12, 1, 125000.00, NULL,            0.00, 'dipinjam'),
  (13, 9,  2,  1, 120000.00, NULL,            0.00, 'dipinjam'),
  (14, 9,  4,  1, 150000.00, NULL,            0.00, 'dipinjam'),
  (15, 10, 7,  1,  90000.00, '2026-11-17',     0.00, 'dikembalikan'),
  (16, 10, 8,  1,  88000.00, '2026-11-17',     0.00, 'dikembalikan');
