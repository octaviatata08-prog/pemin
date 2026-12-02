<?php
require_once __DIR__ . '/config/auth.php';require_roles(['admin']);
$checks=[];foreach(['users','alat','peminjaman','pengembalian','log_aktivitas'] as $t){try{$koneksi->query("SELECT 1 FROM `$t` LIMIT 1");$checks[$t]='OK';}catch(Throwable $e){$checks[$t]='GAGAL: '.$e->getMessage();}}
$procs=$koneksi->query("SELECT ROUTINE_NAME FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA=DATABASE() AND ROUTINE_TYPE='PROCEDURE'")->fetchAll(PDO::FETCH_COLUMN);
?><!doctype html><html lang="id"><meta charset="utf-8"><title>Diagnostik</title><body style="font-family:Arial;padding:25px"><h1>Diagnostik Aplikasi</h1><pre><?php print_r($checks); ?></pre><h3>Stored Procedure terdeteksi</h3><pre><?php print_r($procs); ?></pre><p>Hapus file diagnostik.php setelah pemeriksaan selesai.</p><a href="<?= e(url('admin/index.php')) ?>">Kembali</a></body></html>
