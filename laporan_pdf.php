<?php
require_once __DIR__ . '/config/auth.php';
require_roles(['admin']);

$view = null;
foreach (['v_laporan_peminjaman', 'vw_laporan_peminjaman'] as $candidate) {
    $check = $koneksi->prepare('SELECT TABLE_NAME FROM information_schema.VIEWS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?');
    $check->execute([$candidate]);
    if ($check->fetchColumn()) { $view = $candidate; break; }
}
if (!$view) { http_response_code(500); exit('VIEW laporan tidak ditemukan. Periksa v_laporan_peminjaman atau vw_laporan_peminjaman.'); }

$data = $koneksi->query("SELECT * FROM `$view`")->fetchAll(PDO::FETCH_ASSOC);
$columns = array_keys($data[0] ?? []);

function pdf_escape(string $value): string {
    $value = html_entity_decode(strip_tags($value), ENT_QUOTES, 'UTF-8');
    if (function_exists('iconv')) {
        $converted = iconv('UTF-8', 'Windows-1252//TRANSLIT//IGNORE', $value);
        if ($converted !== false) $value = $converted;
    }
    $value = preg_replace('/[^\x20-\x7E\x80-\xFF]/', ' ', $value);
    return str_replace(['\\', '(', ')'], ['\\\\', '\\(', '\\)'], $value);
}
function pdf_cmd_text(float $x, float $y, string $text, int $size = 8, string $font = 'F1'): string {
    return "BT /$font $size Tf 1 0 0 1 $x $y Tm (" . pdf_escape($text) . ") Tj ET\n";
}
function pdf_rect(float $x, float $y, float $w, float $h, string $color): string {
    return "$color rg $x $y $w $h re f\n";
}
function pdf_color(float $r, float $g, float $b): string { return "$r $g $b"; }

function build_report_pdf(array $data, array $columns, string $view): string {
    $W = 842; $H = 595; $left = 34; $right = 34; $usable = $W - $left - $right;
    $pages = []; $page = ''; $pageNo = 0; $rowNo = 0;
    $colCount = max(1, count($columns));
    $colWidth = $usable / $colCount;
    $newPage = function() use (&$pages, &$page, &$pageNo, $W, $H, $left, $usable, $data, $view) {
        if ($pageNo > 0) $pages[] = $page;
        $pageNo++;
        $page = '';
        $page .= pdf_rect(0, 0, $W, $H, pdf_color(1,1,1));
        $page .= pdf_rect(0, 0, $W, 7, pdf_color(0.12,0.48,0.43));
        $page .= pdf_cmd_text($left, 548, 'LAPORAN PEMINJAMAN ALAT', 18, 'F2');
        $page .= pdf_cmd_text($left, 530, 'Rekap data peminjaman dan pengembalian', 9);
        $page .= pdf_cmd_text($left, 510, 'Sumber: ' . $view, 8);
        $page .= pdf_cmd_text($left, 496, 'Dicetak: ' . date('d-m-Y H:i'), 8);
        $page .= pdf_cmd_text($W - 170, 548, 'TOTAL DATA', 8, 'F2');
        $page .= pdf_cmd_text($W - 170, 530, (string)count($data) . ' baris', 15, 'F2');
        $page .= pdf_rect($left, 482, $usable, 1, pdf_color(0.82,0.87,0.86));
        return 0;
    };
    $drawHeader = function() use (&$page, $columns, $left, $usable, $colCount, $colWidth) {
        $y = 444; $h = 25;
        $page .= pdf_rect($left, $y, $usable, $h, pdf_color(0.12,0.32,0.30));
        foreach ($columns as $i => $column) {
            $x = $left + $i * $colWidth + 6;
            $label = strlen((string)$column) > 18 ? substr((string)$column,0,17).'…' : (string)$column;
            $page .= pdf_cmd_text($x, $y + 9, $label, 7, 'F2');
        }
        return $y - 1;
    };
    $newPage();
    if (!$columns) $columns = ['Informasi'];
    $y = $drawHeader();
    if (!$data) {
        $page .= pdf_cmd_text($left + 8, $y - 25, 'Belum ada data laporan untuk ditampilkan.', 10);
    } else {
        foreach ($data as $row) {
            if ($y < 48) { $pages[] = $page; $newPage(); $y = $drawHeader(); }
            $rowNo++;
            $rowH = 27;
            if ($rowNo % 2 === 0) $page .= pdf_rect($left, $y - $rowH, $usable, $rowH, pdf_color(0.95,0.97,0.97));
            $page .= pdf_rect($left, $y - $rowH, $usable, 0.5, pdf_color(0.88,0.90,0.90));
            foreach ($columns as $i => $column) {
                $value = trim((string)($row[$column] ?? '-'));
                $maxChars = max(5, (int)floor(($colWidth - 12) / 4.2));
                if (strlen($value) > $maxChars) $value = substr($value,0,$maxChars - 1).'…';
                $page .= pdf_cmd_text($left + $i * $colWidth + 6, $y - 17, $value === '' ? '-' : $value, 7);
            }
            $y -= $rowH;
        }
    }
    $pages[] = $page;
    $objects = [];
    $objects[] = '<< /Type /Catalog /Pages 2 0 R >>';
    $kids = [];
    $fontRegular = 3 + count($pages) * 2;
    $fontBold = $fontRegular + 1;
    foreach ($pages as $i => $unused) $kids[] = (3 + $i * 2) . ' 0 R';
    $objects[] = '<< /Type /Pages /Kids [' . implode(' ', $kids) . '] /Count ' . count($pages) . ' >>';
    foreach ($pages as $i => $content) {
        $pageId = 3 + $i * 2; $contentId = $pageId + 1;
        $content .= pdf_cmd_text(34, 22, 'Dokumen dibuat otomatis oleh Sistem Peminjaman Alat', 7);
        $content .= pdf_cmd_text(760, 22, 'Halaman ' . ($i+1) . '/' . count($pages), 7);
        $objects[] = '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 842 595] /Resources << /Font << /F1 ' . $fontRegular . ' 0 R /F2 ' . $fontBold . ' 0 R >> >> /Contents ' . $contentId . ' 0 R >>';
        $objects[] = '<< /Length ' . strlen($content) . ">>\nstream\n" . $content . "\nendstream";
    }
    $objects[] = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>';
    $objects[] = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>';
    $pdf = "%PDF-1.4\n%\xE2\xE3\xCF\xD3\n"; $offsets = [0];
    foreach ($objects as $i => $obj) { $offsets[] = strlen($pdf); $pdf .= ($i+1) . " 0 obj\n" . $obj . "\nendobj\n"; }
    $xref = strlen($pdf); $pdf .= "xref\n0 " . (count($objects)+1) . "\n0000000000 65535 f \n";
    for ($i=1; $i<count($offsets); $i++) $pdf .= sprintf("%010d 00000 n \n", $offsets[$i]);
    $pdf .= "trailer\n<< /Size " . (count($objects)+1) . " /Root 1 0 R >>\nstartxref\n$xref\n%%EOF";
    return $pdf;
}
$pdfBytes = build_report_pdf($data, $columns, $view);
header('Content-Type: application/pdf');
header('Content-Disposition: attachment; filename="laporan_peminjaman_' . date('Ymd_His') . '.pdf"');
header('Content-Length: ' . strlen($pdfBytes));
echo $pdfBytes;
exit;
