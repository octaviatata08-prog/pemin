<?php
require_once __DIR__ . '/config/auth.php';
if (isset($_SESSION['user']['id_user'])) redirect_role();
$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = trim($_POST['username'] ?? '');
    $password = (string)($_POST['password'] ?? '');
    $s = $koneksi->prepare("SELECT id_user,nama_lengkap,username,password,role,status FROM users WHERE username=? AND status='aktif' LIMIT 1");
    $s->execute([$username]);
    $user = $s->fetch();
    // Database praktikum yang dipakai saat ini menyimpan SHA-256 hex.
    if ($user && hash_equals((string)$user['password'], hash('sha256', $password))) {
        session_regenerate_id(true);
        $_SESSION['user'] = ['id_user'=>(int)$user['id_user'],'nama_lengkap'=>$user['nama_lengkap'],'username'=>$user['username'],'role'=>$user['role']];
        log_activity((int)$user['id_user'], 'Login', 'Berhasil login ke sistem');
        redirect_role();
    }
    $error = 'Username atau password salah, atau akun tidak aktif.';
}
?><!doctype html><html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Login · Peminjaman Alat</title><script src="https://cdn.tailwindcss.com"></script><link rel="stylesheet" href="<?= e(url('assets/css/app.css')) ?>"></head><body class="login-page"><section class="login-box"><div style="width:45px;height:45px;border-radius:12px;background:#e3f3ee;color:#176b5e;display:grid;place-items:center;font-weight:900;font-size:20px;margin-bottom:17px">PA</div><h1>PEMINJAMAN ALAT</h1><p>SMK PGRI 2 Ponorogo · Silakan masuk ke akun Anda.</p><?php if($error): ?><div class="alert alert-error"><?= e($error) ?></div><?php endif; ?><form method="post"><input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>"><div class="field"><label>Username</label><input class="input" name="username" autocomplete="username" required autofocus></div><div class="field"><label>Password</label><input class="input" type="password" name="password" autocomplete="current-password" required></div><button class="btn" type="submit">Masuk ke Aplikasi</button></form><p style="margin:18px 0 0;font-size:11px">Gunakan akun yang tersedia pada database sekolah.</p></section></body></html>
