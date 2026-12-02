<?php
require_once __DIR__ . '/config/auth.php';
if (isset($_SESSION['user']['id_user'])) redirect_role();
header('Location: ' . url('login.php')); exit;
