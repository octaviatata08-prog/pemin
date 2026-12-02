# Aplikasi Peminjaman Alat — Paket mandiri

Paket ini disiapkan sebagai folder baru agar tidak menimpa project lama. Folder di dalam ZIP bernama `peminjaman_alat_final`.

## Instalasi XAMPP

1. Ekstrak folder `peminjaman_alat_final` ke `C:\xampp\htdocs\`.
2. Pastikan Apache dan MySQL aktif dari XAMPP.
3. Pastikan database `db_peminjaman_alat` yang sudah berisi tabel dan Stored Procedure praktikum tersedia. Paket ini **tidak mengimpor atau menimpa database**, supaya data inventaris lama tetap aman.
4. Periksa `config/database.php`. Default XAMPP: host `localhost`, database `db_peminjaman_alat`, user `root`, password kosong.
5. Buka `http://localhost/peminjaman_alat_final/login.php`.

Jika nama folder diganti, sesuaikan `APP_BASE` pada `config/app.php`.

## Akun demo

Gunakan akun yang sudah ada di tabel `users`. Berdasarkan database yang diperiksa saat penyusunan paket:

| Role | Username | Password |
|---|---|---|
| Admin | `admin` | `admin123` |
| Petugas | `petugas1` | `petugas123` |
| Peminjam | `siswa1` | `siswa123` |
| Peminjam | `siswa2` | `siswa123` |

Login memvalidasi SHA-256 hex karena bentuk hash tersebut yang terdeteksi pada database praktikum saat ini.

## Fitur yang disertakan

- Login dan pembatasan akses role Admin, Petugas, dan Peminjam.
- Dashboard KPI Admin.
- Form pengajuan peminjaman memakai `sp_ajukan_peminjaman` (validasi batas 3 aktif berada di Stored Procedure database).
- Persetujuan memakai `sp_setujui_peminjaman`, termasuk transaksi stok dan rollback yang sudah ada di prosedur database.
- Penolakan memakai `sp_tolak_peminjaman`.
- Pengembalian memakai `sp_proses_pengembalian` dan menampilkan riwayat denda dari tabel `pengembalian`.
- Halaman data alat sederhana, kategori, pengguna, log, laporan dengan unduh PDF (tanpa library tambahan), cetak barcode CODE128 dari `v_inventaris_alat`, backup SQL dengan routine/trigger melalui `mysqldump`, dan restore SQL dengan konfirmasi admin.

## Catatan kompatibilitas database

Paket ini disusun dari struktur dan Stored Procedure yang dibagikan di percakapan. Sebelum demo, buka `diagnostik.php` setelah login admin untuk mengecek tabel dan Stored Procedure. Pastikan tabel `log_aktivitas` memiliki kolom `id_log`, `id_user`, `aktivitas`, `keterangan`, `created_at` atau sesuaikan query log jika nama kolom waktu berbeda. Halaman aktivitas mencoba menampilkan `created_at`/`waktu`.

Database yang terdeteksi memiliki VIEW `vw_laporan_peminjaman`; aplikasi mencoba `v_laporan_peminjaman` lebih dulu, lalu `vw_laporan_peminjaman`.

Barcode membutuhkan akses internet untuk memuat pustaka JsBarcode dari jsDelivr. Bila jaringan sekolah memblokir CDN, unduh `JsBarcode.all.min.js` dan simpan ke `assets/js/`, kemudian ubah sumber script pada `barcode.php` menjadi `assets/js/JsBarcode.all.min.js`.

## Backup database

Jangan gunakan paket source ini untuk mengganti database. Untuk backup database lengkap dengan routine dan trigger melalui PowerShell:

```powershell
C:\xampp\mysql\bin\mysqldump.exe -u root --routines --triggers --events --single-transaction db_peminjaman_alat > db_peminjaman_alat_backup.sql
```

Simpan file backup di tempat aman sebelum melakukan perubahan skema. Halaman Restore Database tersedia untuk admin dan meminta konfirmasi `RESTORE`; fitur ini memerlukan `mysql.exe` serta fungsi `exec` aktif. Restore dapat menimpa data saat ini.

## Pemeriksaan cepat

- Sintaks PHP dapat diperiksa dengan `php -l nama_file.php`.
- Login admin menuju `admin/index.php`.
- Petugas dan peminjam menuju `peminjaman.php`.
- Pengajuan, persetujuan, penolakan, dan pengembalian wajib dijalankan melalui Stored Procedure yang sudah terpasang.

## Pemindai barcode kamera

Halaman `scan_barcode.php` menyediakan pemindaian kamera berbasis BarcodeDetector pada browser Chromium yang mendukungnya (Chrome/Edge terbaru). Buka melalui `http://localhost/peminjaman_alat_final/scan_barcode.php`, izinkan akses kamera, lalu arahkan kamera ke barcode. Jika fitur BarcodeDetector tidak tersedia atau kamera ditolak, gunakan input kode aset manual. Hasil pemindaian mencari unit pada tabel `alat_unit` berdasarkan `kode_aset`.

**Batas integrasi:** pemindaian saat ini berfungsi untuk mencari dan memeriksa identitas/status unit. Proses persetujuan dan pengembalian tetap mengikuti Stored Procedure yang sudah ada di database; pemindaian belum otomatis menetapkan unit ke transaksi. Integrasi transaksi per-unit memerlukan pemeriksaan dan penyesuaian Stored Procedure pada database asli. Jangan mengklaim fitur scan otomatis mengubah transaksi.

## Export laporan PDF

Admin dapat membuka menu Laporan lalu klik **Download PDF**. File PDF dibuat langsung oleh PHP tanpa Composer atau library eksternal, berdasarkan VIEW laporan yang tersedia. Petugas tetap dapat melihat dan mencetak laporan melalui browser.
