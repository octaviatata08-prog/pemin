<?php
require_once __DIR__ . '/../config/auth.php';
$pageTitle = $pageTitle ?? APP_NAME;
$user = current_user();
$role = current_role();
$nav = [
 ['label'=>'Dashboard','href'=>'admin/index.php','roles'=>['admin']],
 ['label'=>'Data Alat','href'=>'alat.php','roles'=>['admin','petugas']],
 ['label'=>'Kategori','href'=>'kategori.php','roles'=>['admin']],
 ['label'=>'Pengguna','href'=>'pengguna.php','roles'=>['admin']],
 ['label'=>'Peminjaman','href'=>'peminjaman.php','roles'=>['admin','petugas','peminjam']],
 ['label'=>'Pengembalian','href'=>'pengembalian.php','roles'=>['admin','petugas']],
 ['label'=>'Cetak Barcode','href'=>'barcode.php','roles'=>['admin','petugas']],
 ['label'=>'Scan Barcode','href'=>'scan_barcode.php','roles'=>['admin','petugas']],
 ['label'=>'Laporan','href'=>'laporan.php','roles'=>['admin','petugas']],
 ['label'=>'Log Aktivitas','href'=>'aktivitas.php','roles'=>['admin']],
 ['label'=>'Backup Database','href'=>'backup.php','roles'=>['admin']],
 ['label'=>'Restore Database','href'=>'restore.php','roles'=>['admin']],
];
?>
<!doctype html><html lang="id"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= e($pageTitle) ?> · <?= e(APP_NAME) ?></title>
<script src="https://cdn.tailwindcss.com"></script>
<link rel="stylesheet" href="<?= e(url('assets/css/app.css')) ?>">
</head><body class="app-body">
<header class="topbar"><a class="brand" href="<?= e(url($role==='admin'?'admin/index.php':'peminjaman.php')) ?>">Peminjaman Alat</a><div class="top-user"><span><?= e($user['nama_lengkap'] ?? '') ?></span><small><?= e(ucfirst($role)) ?></small><a class="btn btn-light btn-sm" href="<?= e(url('logout.php')) ?>">Keluar</a></div></header>
<div class="layout"><aside class="sidebar"><div class="side-caption">MENU UTAMA</div>
<?php foreach ($nav as $item): if (!in_array($role, $item['roles'], true)) continue; $active = basename($_SERVER['PHP_SELF']) === basename($item['href']); ?>
<a class="nav-link <?= $active?'active':'' ?>" href="<?= e(url($item['href'])) ?>"><?= e($item['label']) ?></a>
<?php endforeach; ?>
</aside><main class="main-content">
<?php $notice = get_flash(); if ($notice): ?><div class="alert <?= $notice['type']==='success'?'alert-success':'alert-error' ?>"><?= e($notice['message']) ?></div><?php endif; ?>
