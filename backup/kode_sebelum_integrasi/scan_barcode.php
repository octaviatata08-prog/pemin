<?php
require_once __DIR__ . '/config/auth.php';
require_roles(['admin','petugas']);
$kode = trim((string)($_GET['kode'] ?? ''));
$hasil = null; $pesan = '';
if ($kode !== '') {
    try {
        $q = $koneksi->prepare("SELECT u.*, a.nama_alat FROM alat_unit u LEFT JOIN alat a ON a.id_alat=u.id_alat WHERE u.kode_aset=? AND u.deleted_at IS NULL LIMIT 1");
        $q->execute([$kode]); $hasil = $q->fetch();
        if (!$hasil) $pesan = 'Kode barcode tidak ditemukan pada data unit alat.';
    } catch (Throwable $e) { $pesan = 'Tabel alat_unit belum tersedia atau struktur database berbeda. Gunakan diagnostik database untuk memeriksa.'; }
}
$pageTitle='Scan Barcode'; require __DIR__.'/includes/header.php';
?>
<div class="page-head"><div><h1>Scan Barcode Alat</h1><p>Arahkan kamera ke barcode CODE128 atau masukkan kode aset secara manual.</p></div></div>
<section class="card" style="max-width:760px">
 <div style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin-bottom:14px"><button class="btn" type="button" id="startScan">Mulai Kamera</button><button class="btn btn-light" type="button" id="stopScan">Matikan Kamera</button></div>
 <video id="preview" playsinline muted style="width:100%;max-height:340px;background:#111;border-radius:12px;display:none"></video>
 <p id="scanStatus" class="muted">Kamera memerlukan izin browser dan berjalan melalui localhost atau HTTPS.</p>
 <form method="get" style="display:flex;gap:8px;flex-wrap:wrap;margin-top:16px"><input name="kode" value="<?= e($kode) ?>" placeholder="Contoh: LAP-0001" required style="flex:1;min-width:220px;padding:12px;border:1px solid #ccd5d2;border-radius:9px"><button class="btn" type="submit">Cari Kode</button></form>
 <?php if($pesan): ?><div class="alert alert-error" style="margin-top:16px"><?= e($pesan) ?></div><?php endif; ?>
 <?php if($hasil): ?><div class="card" style="margin-top:16px"><h2>Data Unit Ditemukan</h2><p><b>Kode aset:</b> <?= e($hasil['kode_aset']) ?></p><p><b>Nama alat:</b> <?= e($hasil['nama_alat'] ?? '-') ?></p><p><b>Lokasi:</b> <?= e($hasil['lokasi'] ?? '-') ?></p><p><b>Kondisi:</b> <?= e($hasil['kondisi'] ?? '-') ?></p><p><b>Status:</b> <?= e($hasil['status'] ?? '-') ?></p></div><?php endif; ?>
</section>
<script>
(()=>{const video=document.getElementById('preview'),status=document.getElementById('scanStatus');let stream=null,active=false,detector=null;
async function stop(){active=false;if(stream){stream.getTracks().forEach(t=>t.stop());stream=null}video.srcObject=null;video.style.display='none';status.textContent='Kamera dimatikan.'}
document.getElementById('stopScan').addEventListener('click',stop);
document.getElementById('startScan').addEventListener('click',async()=>{if(!('BarcodeDetector' in window)){status.textContent='Browser ini belum mendukung pemindai barcode otomatis. Masukkan kode aset pada kolom pencarian.';return}try{detector=new BarcodeDetector({formats:['code_128','code_39','ean_13','ean_8','qr_code']});stream=await navigator.mediaDevices.getUserMedia({video:{facingMode:{ideal:'environment'}},audio:false});video.srcObject=stream;video.style.display='block';await video.play();active=true;status.textContent='Kamera aktif. Arahkan ke barcode.';scan()}catch(e){status.textContent='Kamera tidak dapat dibuka. Izinkan akses kamera atau gunakan input kode manual.';await stop()}});
async function scan(){if(!active)return;try{const codes=await detector.detect(video);if(codes.length&&codes[0].rawValue){const value=codes[0].rawValue;await stop();location.href='scan_barcode.php?kode='+encodeURIComponent(value);return}}catch(e){}requestAnimationFrame(scan)}
})();
</script>
<?php require __DIR__.'/includes/footer.php'; ?>
