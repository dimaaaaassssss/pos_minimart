<?php
require_once 'config/config.php';
requireRole(['admin']);

$database = new Database();
$db = $database->getConnection();

$sqlFile = __DIR__ . '/database/seed_data.sql';
$success = false;
$error = '';

if (!file_exists($sqlFile)) {
    $error = 'File database/seed_data.sql tidak ditemukan.';
} else {
    try {
        $sql = file_get_contents($sqlFile);
        // Hapus baris komentar SQL
        $lines = preg_split('/\r\n|\r|\n/', $sql);
        $cleanLines = [];
        foreach ($lines as $line) {
            $trimmed = trim($line);
            if ($trimmed === '' || strpos($trimmed, '--') === 0) {
                continue;
            }
            $cleanLines[] = $line;
        }
        $cleanSql = implode("\n", $cleanLines);
        $statements = array_filter(array_map('trim', explode(';', $cleanSql)));

        $db->beginTransaction();
        foreach ($statements as $stmt) {
            if ($stmt !== '' && stripos($stmt, 'USE ') !== 0) {
                $db->exec($stmt);
            }
        }
        $db->commit();
        $success = true;
    } catch (PDOException $e) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        $error = 'Gagal mengisi data dummy: ' . $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Seed Data Dummy - <?php echo APP_NAME; ?></title>
    <link rel="stylesheet" href="assets/css/style.css">
    <link rel="stylesheet" href="assets/css/dynamic.php">
</head>
<body>
    <div class="login-page">
        <div class="login-container" style="max-width: 520px;">
            <div class="login-box">
                <div class="login-header">
                    <h1>Data Dummy POS</h1>
                    <p>Pengisian data sampel untuk barang, vendor, customer, pembelian, dan penjualan 7 hari terakhir</p>
                </div>

                <?php if ($success): ?>
                    <div class="alert alert-success" style="margin-bottom: 20px;">
                        <strong>Berhasil!</strong> Data sampel telah dimasukkan ke database (12 barang, 5 kategori, 3 vendor, 4 customer, 2 pembelian, dan 8 transaksi penjualan 7 hari terakhir).
                    </div>
                    <a href="dashboard.php" class="btn btn-primary" style="width: 100%; display: block;">Buka Dashboard Admin</a>
                <?php else: ?>
                    <div class="alert alert-danger" style="margin-bottom: 20px;">
                        <strong>Terjadi Kesalahan:</strong> <?php echo htmlspecialchars($error); ?>
                    </div>
                    <a href="dashboard.php" class="btn btn-secondary" style="width: 100%; display: block;">Kembali ke Dashboard</a>
                <?php endif; ?>
            </div>
        </div>
    </div>
</body>
</html>
