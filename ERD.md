# ERD Database Perpustakaan Suka Baca

Dokumen ini menjelaskan struktur database `perpustakaan_suka_baca` yang dipakai oleh staf penjaga perpustakaan untuk mencatat peminjaman dan pengembalian buku secara terkomputerisasi. Skrip pembuatan ada di `database.sql` (MySQL 8.0+ / MariaDB 10.4+).

## 1. Daftar Tabel

| No | Nama Tabel | Fungsi | Primary Key | Jumlah Kolom |
|----|------------|--------|-------------|--------------|
| 1 | `kategori` | Referensi kategori/genre buku | `id_kategori` | 3 |
| 2 | `penulis` | Data pengarang buku | `id_penulis` | 3 |
| 3 | `petugas` | Data staf penjaga perpustakaan | `id_petugas` | 6 |
| 4 | `anggota` | Data anggota perpustakaan | `id_anggota` | 7 |
| 5 | `buku` | Katalog buku, harga, dan stok | `id_buku` | 10 |
| 6 | `buku_penulis` | Penghubung many-to-many buku dan penulis | (`id_buku`, `id_penulis`) | 3 |
| 7 | `peminjaman` | Header transaksi peminjaman | `id_peminjaman` | 7 |
| 8 | `detail_peminjaman` | Rincian buku per transaksi, pengembalian, dan denda | `id_detail` | 8 |

## 2. Kolom dan Kunci

### Tabel `kategori`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_kategori` | INT UNSIGNED AUTO_INCREMENT | Tidak | PK | Identitas kategori |
| `nama_kategori` | VARCHAR(50) | Tidak | UK | Nama kategori, unik |
| `deskripsi` | VARCHAR(255) | Ya | - | Deskripsi singkat kategori |

### Tabel `penulis`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_penulis` | INT UNSIGNED AUTO_INCREMENT | Tidak | PK | Identitas penulis |
| `nama_penulis` | VARCHAR(100) | Tidak | - | Nama lengkap penulis |
| `kewarganegaraan` | VARCHAR(50) | Ya | - | Asal negara penulis |

### Tabel `petugas`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_petugas` | INT UNSIGNED AUTO_INCREMENT | Tidak | PK | Identitas petugas |
| `nama_petugas` | VARCHAR(100) | Tidak | - | Nama lengkap petugas |
| `jabatan` | VARCHAR(50) | Tidak | - | Jabatan di perpustakaan |
| `no_telepon` | VARCHAR(20) | Ya | - | Nomor telepon |
| `tanggal_masuk` | DATE | Tidak | - | Tanggal mulai bekerja |
| `status` | ENUM('aktif','nonaktif') | Tidak | - | Status kepegawaian |

### Tabel `anggota`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_anggota` | INT UNSIGNED AUTO_INCREMENT | Tidak | PK | Identitas anggota |
| `nama_anggota` | VARCHAR(100) | Tidak | - | Nama lengkap anggota |
| `alamat` | VARCHAR(255) | Ya | - | Alamat tempat tinggal |
| `no_telepon` | VARCHAR(20) | Ya | - | Nomor telepon |
| `email` | VARCHAR(100) | Ya | UK | Surel anggota, unik |
| `tanggal_daftar` | DATE | Tidak | - | Tanggal mendaftar |
| `status` | ENUM('aktif','nonaktif','diblokir') | Tidak | - | Status keanggotaan |

### Tabel `buku`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_buku` | INT UNSIGNED AUTO_INCREMENT | Tidak | PK | Identitas buku |
| `id_kategori` | INT UNSIGNED | Tidak | FK | Mengacu ke `kategori.id_kategori` |
| `judul` | VARCHAR(200) | Tidak | - | Judul buku |
| `penerbit` | VARCHAR(100) | Ya | - | Nama penerbit |
| `tahun_terbit` | YEAR | Ya | - | Tahun terbit |
| `isbn` | VARCHAR(20) | Ya | UK | ISBN, unik |
| `harga` | DECIMAL(12,2) | Tidak | - | Harga buku dalam rupiah |
| `stok_total` | INT UNSIGNED | Tidak | - | Jumlah seluruh salinan |
| `stok_tersedia` | INT UNSIGNED | Tidak | - | Jumlah salinan siap dipinjam |
| `status` | ENUM('tersedia','habis','rusak') | Tidak | - | Kondisi ketersediaan buku |

### Tabel `buku_penulis`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_buku` | INT UNSIGNED | Tidak | PK, FK | Mengacu ke `buku.id_buku` |
| `id_penulis` | INT UNSIGNED | Tidak | PK, FK | Mengacu ke `penulis.id_penulis` |
| `peran` | ENUM('penulis','penerjemah','ilustrator') | Tidak | - | Peran penulis pada buku |

Primary key gabungan (`id_buku`, `id_penulis`) mencegah pasangan buku-penulis tercatat dua kali.

### Tabel `peminjaman`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_peminjaman` | INT UNSIGNED AUTO_INCREMENT | Tidak | PK | Identitas transaksi peminjaman |
| `id_anggota` | INT UNSIGNED | Tidak | FK | Mengacu ke `anggota.id_anggota` |
| `id_petugas` | INT UNSIGNED | Tidak | FK | Mengacu ke `petugas.id_petugas` |
| `tanggal_pinjam` | DATE | Tidak | - | Tanggal buku dipinjam |
| `tanggal_jatuh_tempo` | DATE | Tidak | - | Batas akhir pengembalian |
| `status` | ENUM('dipinjam','sebagian_kembali','selesai','terlambat') | Tidak | - | Status transaksi |
| `dibuat_pada` | DATETIME | Tidak | - | Waktu transaksi dicatat |

### Tabel `detail_peminjaman`

| Kolom | Tipe Data | Null | Kunci | Keterangan |
|-------|-----------|------|-------|------------|
| `id_detail` | INT UNSIGNED AUTO_INCREMENT | Tidak | PK | Identitas baris detail |
| `id_peminjaman` | INT UNSIGNED | Tidak | FK | Mengacu ke `peminjaman.id_peminjaman` |
| `id_buku` | INT UNSIGNED | Tidak | FK | Mengacu ke `buku.id_buku` |
| `jumlah` | INT UNSIGNED | Tidak | - | Jumlah salinan yang dipinjam |
| `harga_satuan` | DECIMAL(12,2) | Tidak | - | Harga satuan saat transaksi |
| `tanggal_kembali` | DATE | Ya | - | Tanggal buku dikembalikan (NULL = belum) |
| `denda` | DECIMAL(12,2) | Tidak | - | Denda keterlambatan/kerusakan |
| `status` | ENUM('dipinjam','dikembalikan','hilang') | Tidak | - | Status per buku |

Kunci unik gabungan `uq_detail_peminjaman_buku (id_peminjaman, id_buku)` mencegah buku yang sama dicatat dua kali dalam satu transaksi.

## 3. Relasi Antar Tabel

| No | Tabel Anak | Kolom FK | Tabel Induk | Kolom Induk | Kardinalitas | Aksi Hapus |
|----|------------|----------|-------------|-------------|--------------|------------|
| 1 | `buku` | `id_kategori` | `kategori` | `id_kategori` | banyak ke satu | RESTRICT |
| 2 | `buku_penulis` | `id_buku` | `buku` | `id_buku` | banyak ke satu | CASCADE |
| 3 | `buku_penulis` | `id_penulis` | `penulis` | `id_penulis` | banyak ke satu | CASCADE |
| 4 | `peminjaman` | `id_anggota` | `anggota` | `id_anggota` | banyak ke satu | RESTRICT |
| 5 | `peminjaman` | `id_petugas` | `petugas` | `id_petugas` | banyak ke satu | RESTRICT |
| 6 | `detail_peminjaman` | `id_peminjaman` | `peminjaman` | `id_peminjaman` | banyak ke satu | CASCADE |
| 7 | `detail_peminjaman` | `id_buku` | `buku` | `id_buku` | banyak ke satu | RESTRICT |

Relasi many-to-many utama: `buku` dan `penulis` dihubungkan oleh tabel `buku_penulis`. Satu buku dapat ditulis beberapa penulis, dan satu penulis dapat menulis banyak buku. Tabel `detail_peminjaman` juga berperan sebagai penghubung antara `peminjaman` dan `buku` dengan atribut tambahan (jumlah, denda, status).

## 4. Diagram Mermaid

```mermaid
erDiagram
    kategori ||--o{ buku : "mengelompokkan"
    buku ||--o{ buku_penulis : "memiliki"
    penulis ||--o{ buku_penulis : "menulis"
    anggota ||--o{ peminjaman : "melakukan"
    petugas ||--o{ peminjaman : "melayani"
    peminjaman ||--o{ detail_peminjaman : "berisi"
    buku ||--o{ detail_peminjaman : "dipinjam_dalam"

    kategori {
        int id_kategori PK
        varchar nama_kategori UK
        varchar deskripsi
    }

    penulis {
        int id_penulis PK
        varchar nama_penulis
        varchar kewarganegaraan
    }

    petugas {
        int id_petugas PK
        varchar nama_petugas
        varchar jabatan
        varchar no_telepon
        date tanggal_masuk
        enum status
    }

    anggota {
        int id_anggota PK
        varchar nama_anggota
        varchar alamat
        varchar no_telepon
        varchar email UK
        date tanggal_daftar
        enum status
    }

    buku {
        int id_buku PK
        int id_kategori FK
        varchar judul
        varchar penerbit
        year tahun_terbit
        varchar isbn UK
        decimal harga
        int stok_total
        int stok_tersedia
        enum status
    }

    buku_penulis {
        int id_buku PK
        int id_penulis PK
        enum peran
    }

    peminjaman {
        int id_peminjaman PK
        int id_anggota FK
        int id_petugas FK
        date tanggal_pinjam
        date tanggal_jatuh_tempo
        enum status
        datetime dibuat_pada
    }

    detail_peminjaman {
        int id_detail PK
        int id_peminjaman FK
        int id_buku FK
        int jumlah
        decimal harga_satuan
        date tanggal_kembali
        decimal denda
        enum status
    }
```
