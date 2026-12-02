<?php
require_once __DIR__ . '/database.php';
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_name('PEMINJAMAN_FINAL_SESSID');
    session_start();
}
function e($value): string { return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8'); }
function url(string $path = ''): string { return APP_BASE . ($path === '' ? '' : '/' . ltrim($path, '/')); }
function current_user(): array { return $_SESSION['user'] ?? []; }
function current_role(): string { return (string)(current_user()['role'] ?? ''); }
function require_login(): void {
    if (!isset($_SESSION['user']['id_user'])) { header('Location: ' . url('login.php')); exit; }
}
function require_roles(array $roles): void {
    require_login();
    if (!in_array(current_role(), $roles, true)) {
        http_response_code(403);
        exit('Akses ditolak. Akun Anda tidak memiliki hak akses untuk halaman ini.');
    }
}
function csrf_token(): string {
    if (empty($_SESSION['_csrf'])) $_SESSION['_csrf'] = bin2hex(random_bytes(32));
    return $_SESSION['_csrf'];
}
function verify_csrf(): void {
    $posted = (string)($_POST['_csrf'] ?? '');
    if (!hash_equals(csrf_token(), $posted)) {
        http_response_code(419);
        exit('Sesi formulir kedaluwarsa. Muat ulang halaman lalu coba lagi.');
    }
}
function flash(string $type, string $message): void { $_SESSION['_flash'] = ['type'=>$type, 'message'=>$message]; }
function get_flash(): ?array { $v = $_SESSION['_flash'] ?? null; unset($_SESSION['_flash']); return $v; }
function log_activity(int $idUser, string $activity, string $description = ''): void {
    global $koneksi;
    try {
        $s = $koneksi->prepare('INSERT INTO log_aktivitas (id_user, aktivitas, keterangan) VALUES (?, ?, ?)');
        $s->execute([$idUser, $activity, $description]);
    } catch (Throwable $e) { /* Pencatatan log tidak boleh membatalkan transaksi yang sudah selesai. */ }
}
function redirect_role(): void {
    $role = current_role();
    if ($role === 'admin') header('Location: ' . url('admin/index.php'));
    elseif (in_array($role, ['petugas','peminjam'], true)) header('Location: ' . url('peminjaman.php'));
    else header('Location: ' . url('login.php'));
    exit;
}
function call_procedure(string $sql, array $params): array {
    global $koneksi;
    $stmt = $koneksi->prepare($sql);
    $stmt->execute($params);
    $rows = [];
    $sets = [];
    do {
        if ($stmt->columnCount() > 0) {
            $current = $stmt->fetchAll(PDO::FETCH_ASSOC);
            $sets[] = $current;
            foreach ($current as $row) $rows[] = $row;
        }
    } while ($stmt->nextRowset());
    $stmt->closeCursor();
    return [$rows, $sets];
}
function db_columns(string $table): array {
    global $koneksi;
    $s = $koneksi->prepare('SELECT COLUMN_NAME, IS_NULLABLE, COLUMN_DEFAULT, EXTRA, DATA_TYPE FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? ORDER BY ORDINAL_POSITION');
    $s->execute([$table]);
    return $s->fetchAll(PDO::FETCH_ASSOC);
}
