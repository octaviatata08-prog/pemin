<?php
require_once __DIR__ . '/config/auth.php';
require_roles(['admin']);
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    $mysqldump = 'C:\\xampp\\mysql\\bin\\mysqldump.exe';
    if (!is_file($mysqldump)) $mysqldump = 'mysqldump';
    $tmp = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'db_peminjaman_alat_' . bin2hex(random_bytes(5)) . '.sql';
    $host = 'localhost'; $db = 'db_peminjaman_alat'; $user = 'root'; $pass = '';
    $command = escapeshellarg($mysqldump)
        . ' --host=' . escapeshellarg($host)
        . ' --user=' . escapeshellarg($user)
        . ($pass !== '' ? ' --password=' . escapeshellarg($pass) : '')
        . ' --routines --triggers --events --single-transaction --default-character-set=utf8mb4 '
        . escapeshellarg($db) . ' > ' . escapeshellarg($tmp) . ' 2>&1';
    $output = []; $status = 1;
    if (function_exists('exec')) exec($command, $output, $status);
    if ($status !== 0 || !is_file($tmp) || filesize($tmp) < 100) {
        $detail = implode("\n", $output);
        if (is_file($tmp)) { $detail .= "\n" . file_get_contents($tmp); @unlink($tmp); }
        flash('error', 'Backup gagal. Pastikan mysqldump tersedia dan fungsi exec tidak dinonaktifkan. ' . $detail);
        header('Location: ' . url('backup.php')); exit;
    }
    log_activity((int)current_user()['id_user'], 'Backup Database', 'Mengunduh backup database beserta routine dan trigger');
    header('Content-Type: application/sql; charset=utf-8');
    header('Content-Disposition: attachment; filename="db_peminjaman_alat_' . date('Ymd_His') . '.sql"');
    header('Content-Length: ' . filesize($tmp));
    readfile($tmp); @unlink($tmp); exit;
}
$pageTitle = 'Backup Database';
require __DIR__ . '/includes/header.php';
?>
<div class="page-head"><div><h1>Backup Database</h1><p>Unduh database lengkap termasuk Stored Procedure, trigger, dan event.</p></div></div>
<section class="card"><h2>Backup db_peminjaman_alat</h2><p class="muted" style="margin-bottom:16px">Backup tidak mengubah database. Simpan file SQL di tempat aman sebelum melakukan perubahan.</p><form method="post"><input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>"><button class="btn">Unduh Backup SQL</button></form></section>
<?php require __DIR__ . '/includes/footer.php'; ?>
