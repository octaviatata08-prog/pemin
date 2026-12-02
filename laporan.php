<?php
require_once __DIR__ . '/config/auth.php';
require_roles(['admin','petugas']);
$view = null;
foreach (['v_laporan_peminjaman','vw_laporan_peminjaman'] as $candidate) {
    $s = $koneksi->prepare('SELECT TABLE_NAME FROM information_schema.VIEWS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=?');
    $s->execute([$candidate]);
    if ($s->fetchColumn()) { $view = $candidate; break; }
}
$data = $view ? $koneksi->query("SELECT * FROM `$view`")->fetchAll(PDO::FETCH_ASSOC) : [];
$pageTitle = 'Laporan';
require __DIR__ . '/includes/header.php';
?>
<div class="page-head">
  <div><h1>Laporan Peminjaman</h1><p>Data laporan diambil dari VIEW database.</p></div>
  <div class="actions no-print">
    <?php if (current_role() === 'admin'): ?><a class="btn" href="<?= e(url('laporan_pdf.php')) ?>">Download PDF</a><?php endif; ?>
    <button class="btn btn-light" onclick="window.print()" type="button">Cetak</button>
  </div>
</div>
<section class="card">
  <h2><?= e($view ?? 'VIEW tidak ditemukan') ?></h2>
  <?php if (!$view): ?><div class="alert alert-error">VIEW v_laporan_peminjaman maupun vw_laporan_peminjaman tidak ditemukan. Periksa nama VIEW database.</div>
  <?php else: ?>
    <div class="table-wrap"><table><thead><tr><?php foreach (array_keys($data[0] ?? []) as $column): ?><th><?= e($column) ?></th><?php endforeach; ?></tr></thead><tbody>
    <?php foreach ($data as $row): ?><tr><?php foreach ($row as $value): ?><td><?= e($value) ?></td><?php endforeach; ?></tr><?php endforeach; ?>
    <?php if (!$data): ?><tr><td class="empty">VIEW tersedia, tetapi belum ada data laporan.</td></tr><?php endif; ?>
    </tbody></table></div>
  <?php endif; ?>
</section>
<?php require __DIR__ . '/includes/footer.php'; ?>
