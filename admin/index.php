<?php
require_once __DIR__ . '/../config/auth.php';
require_roles(['admin']);
$pageTitle='Dashboard Admin';
function total_query(string $sql): int { global $koneksi; try { return (int)$koneksi->query($sql)->fetchColumn(); } catch(Throwable $e) { return 0; } }
$totalAlat=total_query('SELECT COUNT(*) FROM alat');
$sedang=total_query("SELECT COUNT(*) FROM peminjaman WHERE status='disetujui'");
$terlambat=total_query("SELECT COUNT(*) FROM peminjaman WHERE status='disetujui' AND tgl_kembali_rencana < CURDATE()");
$totalDenda=0; try {$totalDenda=(float)$koneksi->query('SELECT COALESCE(SUM(denda),0) FROM pengembalian')->fetchColumn();}catch(Throwable $e){}
$menunggu=total_query("SELECT COUNT(*) FROM peminjaman WHERE status='menunggu'");
require __DIR__ . '/../includes/header.php';
?>
<div class="page-head"><div><h1>Dashboard Admin</h1><p>Ringkasan inventaris dan transaksi peminjaman alat.</p></div><a class="btn" href="<?= e(url('peminjaman.php')) ?>">Lihat Peminjaman</a></div>
<div class="stats"><div class="stat"><small>Total Jenis Alat</small><strong><?= $totalAlat ?></strong></div><div class="stat"><small>Sedang Dipinjam</small><strong><?= $sedang ?></strong></div><div class="stat"><small>Peminjaman Terlambat</small><strong><?= $terlambat ?></strong></div><div class="stat"><small>Total Denda</small><strong>Rp <?= number_format($totalDenda,0,',','.') ?></strong></div></div>
<div class="card"><h2>Ringkasan Pengajuan</h2><p class="muted">Ada <b><?= $menunggu ?></b> pengajuan yang menunggu keputusan.</p><div class="actions" style="margin-top:16px"><a class="btn" href="<?= e(url('alat.php')) ?>">Kelola Alat</a><a class="btn" href="<?= e(url('pengguna.php')) ?>">Kelola Pengguna</a><a class="btn" href="<?= e(url('barcode.php')) ?>">Cetak Barcode</a><a class="btn" href="<?= e(url('laporan.php')) ?>">Lihat Laporan</a></div></div>
<?php require __DIR__ . '/../includes/footer.php'; ?>
