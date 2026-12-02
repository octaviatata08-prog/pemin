
<?php
require_once __DIR__ . '/config/auth.php';
require_roles(['admin', 'petugas']);

$uid = (int) current_user()['id_user'];
$id = (int) ($_GET['id'] ?? $_POST['id_peminjaman'] ?? 0);

if ($id < 1) {
    flash('error', 'ID peminjaman tidak valid.');
    header('Location: ' . url('peminjaman.php'));
    exit;
}

function ambilDataPeminjaman(PDO $db, int $id): array {
    $sql = "SELECT p.*, a.nama_alat, a.kode_alat, u.nama_lengkap
            FROM peminjaman p
            JOIN alat a ON a.id_alat = p.id_alat
            JOIN users u ON u.id_user = p.id_user
            WHERE p.id_peminjaman = ?";
    $stmt = $db->prepare($sql);
    $stmt->execute([$id]);
    return $stmt->fetch() ?: [];
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();

    try {
        $aksi = $_POST['aksi'] ?? '';

        if ($aksi === 'scan') {
            $kode = trim($_POST['barcode'] ?? '');

            if ($kode === '') {
                throw new RuntimeException('Barcode wajib diisi.');
            }

            $koneksi->beginTransaction();

            $stmt = $koneksi->prepare(
                "SELECT id_peminjaman, id_alat, jumlah, status
                 FROM peminjaman
                 WHERE id_peminjaman = ?
                 FOR UPDATE"
            );
            $stmt->execute([$id]);
            $p = $stmt->fetch();

            if (!$p || $p['status'] !== 'menunggu') {
                throw new RuntimeException('Pengajuan sudah diproses atau tidak ditemukan.');
            }

            $stmt = $koneksi->prepare(
                "SELECT id_unit, id_alat, kode_aset, status
                 FROM alat_unit
                 WHERE kode_aset = ?
                   AND deleted_at IS NULL
                 FOR UPDATE"
            );
            $stmt->execute([$kode]);
            $unit = $stmt->fetch();

            if (!$unit) {
                throw new RuntimeException('Barcode tidak ditemukan.');
            }

            if ((int)$unit['id_alat'] !== (int)$p['id_alat']) {
                throw new RuntimeException('Barcode bukan milik alat yang diajukan.');
            }

            if ($unit['status'] !== 'tersedia') {
                throw new RuntimeException('Unit tidak tersedia.');
            }

            // Pastikan unit belum dipilih oleh pengajuan lain.
            $stmt = $koneksi->prepare(
                "SELECT COUNT(*)
                 FROM detail_peminjaman d
                 JOIN peminjaman p ON p.id_peminjaman = d.id_peminjaman
                 WHERE d.id_unit = ?
                   AND p.id_peminjaman <> ?
                   AND p.status IN ('menunggu', 'disetujui')"
            );
            $stmt->execute([$unit['id_unit'], $id]);

            if ((int)$stmt->fetchColumn() > 0) {
                throw new RuntimeException('Unit sudah dicadangkan untuk transaksi lain.');
            }

            $stmt = $koneksi->prepare(
                "SELECT COUNT(*)
                 FROM detail_peminjaman
                 WHERE id_peminjaman = ?"
            );
            $stmt->execute([$id]);
            $jumlahScan = (int)$stmt->fetchColumn();

            if ($jumlahScan >= (int)$p['jumlah']) {
                throw new RuntimeException('Jumlah scan sudah mencukupi.');
            }

            $stmt = $koneksi->prepare(
                "INSERT INTO detail_peminjaman
                 (id_peminjaman, id_unit, kondisi_keluar)
                 VALUES (?, ?, 'baik')"
            );
            $stmt->execute([$id, $unit['id_unit']]);

            $jumlahScan++;

            if ($jumlahScan === (int)$p['jumlah']) {
                $stmt = $koneksi->prepare(
                    "SELECT stok FROM alat WHERE id_alat = ? FOR UPDATE"
                );
                $stmt->execute([$p['id_alat']]);
                $stok = (int)$stmt->fetchColumn();

                if ($stok < (int)$p['jumlah']) {
                    throw new RuntimeException('Stok alat tidak mencukupi.');
                }

                $stmt = $koneksi->prepare(
                    "SELECT id_unit
                     FROM detail_peminjaman
                     WHERE id_peminjaman = ?
                     FOR UPDATE"
                );
                $stmt->execute([$id]);
                $unitIds = $stmt->fetchAll(PDO::FETCH_COLUMN);

                if (count($unitIds) !== (int)$p['jumlah']) {
                    throw new RuntimeException('Jumlah unit hasil scan tidak sesuai.');
                }

                $marks = implode(',', array_fill(0, count($unitIds), '?'));

                $stmt = $koneksi->prepare(
                    "UPDATE alat_unit
                     SET status = 'dipinjam'
                     WHERE id_unit IN ($marks)
                       AND status = 'tersedia'"
                );
                $stmt->execute($unitIds);

                if ($stmt->rowCount() !== count($unitIds)) {
                    throw new RuntimeException('Ada unit yang sudah tidak tersedia.');
                }

                $stmt = $koneksi->prepare(
                    "UPDATE alat SET stok = stok - ?
                     WHERE id_alat = ? AND stok >= ?"
                );
                $stmt->execute([
                    $p['jumlah'],
                    $p['id_alat'],
                    $p['jumlah']
                ]);

                if ($stmt->rowCount() !== 1) {
                    throw new RuntimeException('Gagal memperbarui stok alat.');
                }

                $stmt = $koneksi->prepare(
                    "UPDATE peminjaman
                     SET status = 'disetujui', id_petugas = ?
                     WHERE id_peminjaman = ? AND status = 'menunggu'"
                );
                $stmt->execute([$uid, $id]);

                if ($stmt->rowCount() !== 1) {
                    throw new RuntimeException('Gagal menyetujui peminjaman.');
                }
            }

            $koneksi->commit();

            if ($jumlahScan === (int)$p['jumlah']) {
                log_activity(
                    $uid,
                    'Serah Terima Alat',
                    'Peminjaman #' . $id . ' disetujui setelah seluruh unit dipindai.'
                );
                flash('success', 'Serah terima selesai. Peminjaman berhasil disetujui.');
            } else {
                flash(
                    'success',
                    'Barcode diterima. Progres scan: ' .
                    $jumlahScan . '/' . $p['jumlah'] . ' unit.'
                );
            }

        } elseif ($aksi === 'reset') {
            $koneksi->beginTransaction();

            $stmt = $koneksi->prepare(
                "SELECT status FROM peminjaman
                 WHERE id_peminjaman = ? FOR UPDATE"
            );
            $stmt->execute([$id]);
            $status = $stmt->fetchColumn();

            if ($status !== 'menunggu') {
                throw new RuntimeException('Scan hanya dapat dibatalkan saat pengajuan masih menunggu.');
            }

            $stmt = $koneksi->prepare(
                "DELETE FROM detail_peminjaman WHERE id_peminjaman = ?"
            );
            $stmt->execute([$id]);

            $koneksi->commit();
            flash('success', 'Daftar scan sementara berhasil dikosongkan.');

        } else {
            throw new RuntimeException('Aksi tidak dikenal.');
        }

    } catch (Throwable $e) {
        if ($koneksi->inTransaction()) {
            $koneksi->rollBack();
        }

        flash('error', $e->getMessage());
    }

    header('Location: ' . url('serah_terima.php?id=' . $id));
    exit;
}

$p = ambilDataPeminjaman($koneksi, $id);

if (!$p) {
    flash('error', 'Data peminjaman tidak ditemukan.');
    header('Location: ' . url('peminjaman.php'));
    exit;
}

$stmt = $koneksi->prepare(
    "SELECT d.id_detail, d.kondisi_keluar, u.kode_aset, u.nama_seri
     FROM detail_peminjaman d
     JOIN alat_unit u ON u.id_unit = d.id_unit
     WHERE d.id_peminjaman = ?
     ORDER BY d.id_detail"
);
$stmt->execute([$id]);
$detail = $stmt->fetchAll();

$jumlahScan = count($detail);
$flashData = get_flash();

require __DIR__ . '/includes/header.php';
?>

<div class="page-head">
    <div>
        <h1>Serah Terima Barcode</h1>
        <p>Pindai setiap unit sebelum menyetujui peminjaman.</p>
    </div>
</div>

<?php if ($flashData): ?>
<div class="alert <?= e($flashData['type']) ?>">
    <?= e($flashData['message']) ?>
</div>
<?php endif; ?>

<section class="card">
    <h2>Informasi Pengajuan</h2>

    <div class="form-grid">
        <div>
            <b>Nama Peminjam</b>
            <p><?= e($p['nama_lengkap']) ?></p>
        </div>
        <div>
            <b>Nama Alat</b>
            <p><?= e($p['nama_alat']) ?></p>
        </div>
        <div>
            <b>Jumlah Diminta</b>
            <p><?= (int)$p['jumlah'] ?> unit</p>
        </div>
        <div>
            <b>Status</b>
            <p><?= e(ucfirst($p['status'])) ?></p>
        </div>
    </div>

    <p>
        <b>Progres: <?= $jumlahScan ?> dari <?= (int)$p['jumlah'] ?> unit</b>
    </p>

    <progress
        value="<?= $jumlahScan ?>"
        max="<?= max(1, (int)$p['jumlah']) ?>"
        style="width:100%;height:18px">
    </progress>
</section>

<?php if ($p['status'] === 'menunggu'): ?>
<section class="card">
    <h2>Pindai Barcode Unit</h2>

    <?php if ($jumlahScan < (int)$p['jumlah']): ?>
    <form method="post" class="actions" id="formScan">
        <input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>">
        <input type="hidden" name="id_peminjaman" value="<?= $id ?>">
        <input type="hidden" name="aksi" value="scan">

        <input
            class="input"
            type="text"
            name="barcode"
            id="barcode"
            placeholder="Scan atau ketik kode aset..."
            autocomplete="off"
            required
            autofocus>

        <button class="btn" type="submit">Tambahkan Unit</button>
    </form>
    <?php else: ?>
    <p>Semua unit sudah dipindai.</p>
    <?php endif; ?>

    <?php if ($jumlahScan > 0): ?>
    <form method="post" style="margin-top:15px">
        <input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>">
        <input type="hidden" name="id_peminjaman" value="<?= $id ?>">
        <input type="hidden" name="aksi" value="reset">

        <button
            class="btn btn-danger"
            type="submit"
            onclick="return confirm('Kosongkan seluruh hasil scan sementara?')">
            Batalkan Semua Scan
        </button>
    </form>
    <?php endif; ?>
</section>
<?php endif; ?>

<section class="card">
    <h2>Daftar Unit yang Dipindai</h2>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>No</th>
                    <th>Kode Aset</th>
                    <th>Kondisi Keluar</th>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($detail as $i => $d): ?>
                <tr>
                    <td><?= $i + 1 ?></td>
                    <td><?= e($d['kode_aset']) ?></td>
                    <td><?= e($d['kondisi_keluar']) ?></td>
                </tr>
                <?php endforeach; ?>

                <?php if (!$detail): ?>
                <tr>
                    <td colspan="3">Belum ada unit yang dipindai.</td>
                </tr>
                <?php endif; ?>
            </tbody>
        </table>
    </div>
</section>

<a class="btn btn-light" href="<?= e(url('peminjaman.php')) ?>">
    Kembali ke Peminjaman
</a>

<?php require __DIR__ . '/includes/footer.php'; ?>
