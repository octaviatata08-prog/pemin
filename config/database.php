<?php
require_once __DIR__ . '/app.php';
$host = 'localhost';
$db   = 'db_peminjaman_alat';
$user = 'root';
$pass = '';
try {
    $koneksi = new PDO(
        "mysql:host={$host};dbname={$db};charset=utf8mb4",
        $user,
        $pass,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );
} catch (PDOException $e) {
    http_response_code(500);
    exit('Koneksi database gagal. Periksa config/database.php dan pastikan MySQL aktif. Detail: ' . htmlspecialchars($e->getMessage(), ENT_QUOTES, 'UTF-8'));
}
