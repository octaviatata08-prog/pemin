<?php
require_once __DIR__ . '/config/auth.php';
require_roles(['admin']);
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    try {
        if (($_POST['konfirmasi'] ?? '') !== 'RESTORE') throw new RuntimeException('Ketik RESTORE sebagai konfirmasi. Proses ini dapat menimpa data yang ada.');
        if (!isset($_FILES['file_sql']) || $_FILES['file_sql']['error'] !== UPLOAD_ERR_OK) throw new RuntimeException('Pilih file SQL yang valid.');
        if ($_FILES['file_sql']['size'] < 1 || $_FILES['file_sql']['size'] > 50 * 1024 * 1024) throw new RuntimeException('Ukuran file harus di bawah 50 MB.');
        $name = $_FILES['file_sql']['name'] ?? '';
        if (strtolower(pathinfo($name, PATHINFO_EXTENSION)) !== 'sql') throw new RuntimeException('File harus berekstensi .sql.');
        $mysql = 'C:\\xampp\\mysql\\bin\\mysql.exe';
        if (!is_file($mysql)) $mysql = 'mysql';
        $host='localhost'; $db='db_peminjaman_alat'; $user='root'; $pass='';
        $tmp = $_FILES['file_sql']['tmp_name'];
        $command = escapeshellarg($mysql)
            . ' --host=' . escapeshellarg($host)
            . ' --user=' . escapeshellarg($user)
            . ($pass !== '' ? ' --password=' . escapeshellarg($pass) : '')
            . ' ' . escapeshellarg($db)
            . ' < ' . escapeshellarg($tmp) . ' 2>&1';
        $output=[]; $status=1;
        if (function_exists('exec')) exec($command, $output, $status);
        if ($status !== 0) throw new RuntimeException('Import gagal: '.implode(' ', $output));
        log_activity((int)current_user()['id_user'],'Restore Database','Mengimpor file SQL: '.$name);
        flash('success','Restore selesai. Keluar lalu login kembali dan periksa data.');
    } catch(Throwable $e) { flash('error',$e->getMessage()); }
    header('Location: '.url('restore.php')); exit;
}
$pageTitle='Restore Database'; require __DIR__.'/includes/header.php';
?>
<div class="page-head"><div><h1>Restore Database</h1><p>Impor file backup SQL ke database praktikum.</p></div></div>
<section class="card"><div class="alert alert-error">PERINGATAN: proses restore dapat menghapus atau menimpa data yang sedang ada. Unduh backup terbaru sebelum melanjutkan.</div><form method="post" enctype="multipart/form-data"><input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>"><div class="field"><label>File backup (.sql, maksimal 50 MB)</label><input class="input" type="file" name="file_sql" accept=".sql" required></div><div class="field"><label>Ketik RESTORE untuk mengonfirmasi</label><input class="input" name="konfirmasi" autocomplete="off" required></div><button class="btn btn-danger" onclick="return confirm('Yakin ingin mengimpor file SQL?')">Mulai Restore</button></form><p class="muted" style="margin-top:12px">Fitur ini memerlukan program mysql.exe dan fungsi exec PHP yang aktif.</p></section>
<?php require __DIR__.'/includes/footer.php'; ?>
