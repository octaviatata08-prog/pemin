<?php
require_once __DIR__ . '/config/auth.php';
require_roles(['admin','petugas','peminjam']);
$role=current_role(); $uid=(int)current_user()['id_user'];
if ($_SERVER['REQUEST_METHOD']==='POST') {
    verify_csrf(); $aksi=$_POST['aksi']??'';
    try {
        if ($role==='peminjam' && $aksi==='ajukan') {
            $idAlat=(int)($_POST['id_alat']??0); $jumlah=(int)($_POST['jumlah']??0);
            $pinjam=$_POST['tgl_pinjam']??''; $kembali=$_POST['tgl_kembali']??'';
            $d1=DateTime::createFromFormat('!Y-m-d',$pinjam); $d2=DateTime::createFromFormat('!Y-m-d',$kembali);
            if($idAlat<1||$jumlah<1||!$d1||!$d2||$d1->format('Y-m-d')!==$pinjam||$d2->format('Y-m-d')!==$kembali) throw new RuntimeException('Lengkapi alat, jumlah, dan tanggal dengan benar.');
            if($pinjam<date('Y-m-d')||$kembali<$pinjam) throw new RuntimeException('Tanggal peminjaman tidak valid.');
            $a=$koneksi->prepare('SELECT stok FROM alat WHERE id_alat=?');$a->execute([$idAlat]);$alat=$a->fetch();
            if(!$alat) throw new RuntimeException('Alat tidak ditemukan.');
            if((int)$alat['stok']<$jumlah) throw new RuntimeException('Stok saat ini tidak mencukupi.');
            [$rows,$sets]=call_procedure('CALL sp_ajukan_peminjaman(?,?,?,?,?)',[$uid,$idAlat,$jumlah,$pinjam,$kembali]);
            foreach($rows as $r) if(isset($r['pesan']) && stripos($r['pesan'],'GAGAL')===0) throw new RuntimeException($r['pesan']);
            $newId=null; foreach($rows as $r) if(isset($r['id_peminjaman'])) $newId=$r['id_peminjaman'];
            log_activity($uid,'Ajukan Peminjaman','Pengajuan alat ID '.$idAlat.', jumlah '.$jumlah);
            flash('success','Pengajuan berhasil dikirim. Nomor peminjaman: '.($newId??'-').'. Menunggu persetujuan.');
        } elseif(in_array($role,['admin','petugas'],true) && in_array($aksi,['setujui','tolak'],true)) {
            $id=(int)($_POST['id_peminjaman']??0); if($id<1) throw new RuntimeException('ID peminjaman tidak valid.');
            if($aksi==='setujui') {
                [$rows]=call_procedure('CALL sp_setujui_peminjaman(?,?)',[$id,$uid]);
                $pesan=''; foreach($rows as $r) if(isset($r['pesan'])) $pesan=$r['pesan'];
                if(stripos($pesan,'GAGAL')===0) throw new RuntimeException($pesan);
                if($pesan==='') throw new RuntimeException('Stored Procedure tidak mengembalikan status persetujuan.');
                log_activity($uid,'Setujui Peminjaman','Peminjaman ID '.$id.' disetujui');
                flash('success',$pesan);
            } else {
                $catatan=trim($_POST['catatan']??''); if($catatan==='') $catatan='Ditolak oleh petugas.';
                [$rows]=call_procedure('CALL sp_tolak_peminjaman(?,?,?)',[$id,$uid,$catatan]);
                $pesan=''; foreach($rows as $r) if(isset($r['pesan'])) $pesan=$r['pesan'];
                if(stripos($pesan,'GAGAL')===0) throw new RuntimeException($pesan);
                if($pesan==='') throw new RuntimeException('Stored Procedure tidak mengembalikan status penolakan.');
                log_activity($uid,'Tolak Peminjaman','Peminjaman ID '.$id.' ditolak');
                flash('success',$pesan);
            }
        } else throw new RuntimeException('Aksi tidak diizinkan.');
    } catch(Throwable $e) {
        $msg=$e->getMessage();
        if($e instanceof PDOException && isset($e->errorInfo[0]) && $e->errorInfo[0]==='45000') $msg=$e->errorInfo[2]??'Maksimal 3 peminjaman aktif.';
        flash('error',$msg);
    }
    header('Location: '.url('peminjaman.php')); exit;
}
if($role==='peminjam') {
    $s=$koneksi->prepare('SELECT p.*,a.nama_alat,a.kode_alat FROM peminjaman p JOIN alat a ON a.id_alat=p.id_alat WHERE p.id_user=? ORDER BY p.tgl_pengajuan DESC');$s->execute([$uid]);$data=$s->fetchAll();
    $alat=$koneksi->query('SELECT id_alat,kode_alat,nama_alat,stok FROM alat WHERE stok>0 ORDER BY nama_alat')->fetchAll();
} else {
    $data=$koneksi->query('SELECT p.*,u.nama_lengkap,a.nama_alat,a.kode_alat FROM peminjaman p JOIN users u ON u.id_user=p.id_user JOIN alat a ON a.id_alat=p.id_alat ORDER BY (p.status="menunggu") DESC,p.tgl_pengajuan DESC')->fetchAll();
}
$pageTitle='Data Peminjaman';require __DIR__.'/includes/header.php';
?>
<div class="page-head"><div><h1><?= $role==='peminjam'?'Peminjaman Saya':'Data Peminjaman' ?></h1><p><?= $role==='peminjam'?'Ajukan peminjaman dan pantau status pengajuan.':'Tinjau pengajuan, setujui, atau tolak sesuai kondisi stok.' ?></p></div></div>
<?php if($role==='peminjam'): ?>
<section class="card"><h2>Form Pengajuan Peminjaman</h2><form method="post"><input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>"><input type="hidden" name="aksi" value="ajukan"><div class="form-grid"><div class="field"><label>Alat</label><select name="id_alat" required><option value="">Pilih alat</option><?php foreach($alat as $a): ?><option value="<?= (int)$a['id_alat'] ?>"><?= e($a['kode_alat']) ?> · <?= e($a['nama_alat']) ?> (stok <?= (int)$a['stok'] ?>)</option><?php endforeach; ?></select></div><div class="field"><label>Jumlah</label><input class="input" type="number" min="1" name="jumlah" required></div><div class="field"><label>Tanggal Pinjam</label><input class="input" type="date" name="tgl_pinjam" min="<?= date('Y-m-d') ?>" value="<?= date('Y-m-d') ?>" required></div><div class="field"><label>Rencana Kembali</label><input class="input" type="date" name="tgl_kembali" min="<?= date('Y-m-d') ?>" value="<?= date('Y-m-d',strtotime('+1 day')) ?>" required></div></div><button class="btn">Kirim Pengajuan</button><p class="muted" style="margin-top:10px">Batas maksimal 3 peminjaman aktif diperiksa oleh Stored Procedure database.</p></form></section>
<?php endif; ?>
<section class="card"><h2><?= $role==='peminjam'?'Riwayat Saya':'Daftar Pengajuan' ?></h2><div class="table-wrap"><table><thead><tr><?php if($role!=='peminjam'): ?><th>Peminjam</th><?php endif; ?><th>Alat</th><th>Jumlah</th><th>Tanggal Pinjam</th><th>Rencana Kembali</th><th>Status</th><th>Catatan</th><?php if($role!=='peminjam'): ?><th>Aksi</th><?php endif; ?></tr></thead><tbody>
<?php foreach($data as $p): ?><tr><?php if($role!=='peminjam'): ?><td><?= e($p['nama_lengkap']) ?></td><?php endif; ?><td><b><?= e($p['nama_alat']) ?></b><br><small><?= e($p['kode_alat']) ?></small></td><td><?= (int)$p['jumlah'] ?></td><td><?= e($p['tgl_pinjam']) ?></td><td><?= e($p['tgl_kembali_rencana']) ?></td><td><span class="badge badge-<?= e($p['status']) ?>"><?= e(ucfirst($p['status'])) ?></span></td><td><?= e($p['catatan']??'-') ?></td><?php if($role!=='peminjam'): ?><td><?php if($p['status']==='menunggu'): ?><div class="actions"><form method="post"><input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>"><input type="hidden" name="id_peminjaman" value="<?= (int)$p['id_peminjaman'] ?>"><button class="btn btn-sm" name="aksi" value="setujui" onclick="return confirm('Setujui pengajuan ini?')">Setujui</button></form><form method="post"><input type="hidden" name="_csrf" value="<?= e(csrf_token()) ?>"><input type="hidden" name="id_peminjaman" value="<?= (int)$p['id_peminjaman'] ?>"><input type="hidden" name="aksi" value="tolak"><input class="input" name="catatan" placeholder="Alasan penolakan" style="min-width:150px;margin-bottom:5px"><button class="btn btn-danger btn-sm" onclick="return confirm('Tolak pengajuan ini?')">Tolak</button></form></div><?php else: ?>—<?php endif; ?></td><?php endif; ?></tr><?php endforeach; ?>
<?php if(!$data): ?><tr><td class="empty" colspan="<?= $role==='peminjam'?6:8 ?>">Belum ada data peminjaman.</td></tr><?php endif; ?></tbody></table></div></section>
<?php require __DIR__.'/includes/footer.php'; ?>
