<?php
require_once 'config/config.php';
requireLogin();

// Include models
require_once 'models/User.php';
require_once 'models/Barang.php';
require_once 'models/Penjualan.php';
require_once 'models/Pembelian.php';

$database = new Database();
$db = $database->getConnection();

// Get dashboard data based on user role
$role = $_SESSION['user_role'];
$stats = [];

if ($role === 'admin' || $role === 'kasir') {
    // Get penjualan stats
    $penjualan = new Penjualan($db);
    $total_penjualan_hari = $penjualan->getTotalPenjualanHari();
    $total_penjualan_bulan = $penjualan->getTotalPenjualanBulan();
    $total_transaksi_hari = $penjualan->getTotalTransaksiHari();
}

if ($role === 'admin' || $role === 'gudang') {
    // Get barang stats
    $barang = new Barang($db);
    $total_barang = $barang->getTotalbarang();
    $barang_expired = $barang->getbarangExpired();
    $stok_minimum = $barang->getStokMinimum();
    
    // Get pembelian stats
    $pembelian = new Pembelian($db);
    $total_pembelian_bulan = $pembelian->getTotalPembelianBulan();
}

// Get recent activities
$recent_penjualan = [];
$recent_pembelian = [];

if ($role === 'admin' || $role === 'kasir') {
    $stmt = $penjualan->readRecent(5);
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $recent_penjualan[] = $row;
    }
}

if ($role === 'admin' || $role === 'gudang') {
    $stmt = $pembelian->readRecent(5);
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $recent_pembelian[] = $row;
    }
}

// Get trending products (last 7 days) for admin
$produk_trending = [];
if ($role === 'admin') {
    $stmt_trending = $penjualan->getProdukTrending7Hari(8);
    while ($row = $stmt_trending->fetch(PDO::FETCH_ASSOC)) {
        $produk_trending[] = $row;
    }
}
?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - <?php echo APP_NAME; ?></title>
    <link rel="stylesheet" href="assets/css/style.css">
    <link rel="stylesheet" href="assets/css/dynamic.php">
</head>
<body>
    <div class="main-container">
        <!-- Sidebar -->
        <?php 
        require_once 'sidebar.php'; ?>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Top Navigation -->
            <header class="top-nav">
                <h1>Dashboard</h1>
                <div class="user-info">
                    <div class="user-avatar">
                        <?php echo strtoupper(substr($_SESSION['nama_lengkap'], 0, 1)); ?>
                    </div>
                    <div class="user-details">
                        <div class="user-name"><?php echo $_SESSION['nama_lengkap']; ?></div>
                        <div class="user-role"><?php echo ucfirst($_SESSION['user_role']); ?></div>
                    </div>
                </div>
            </header>

            <!-- Content -->
            <div class="content">
                <!-- Welcome Message -->
                <div class="alert alert-info">
                    Selamat datang, <strong><?php echo $_SESSION['nama_lengkap']; ?></strong>! 
                    Anda login sebagai <strong><?php echo ucfirst($_SESSION['user_role']); ?></strong>.
                </div>

                <!-- Dashboard Cards -->
                <div class="dashboard-grid">
                    <?php if ($role === 'admin' || $role === 'kasir'): ?>
                    <div class="dashboard-card">
                        <div class="card-header">
                            <div class="card-icon primary">
                                <i>💰</i>
                            </div>
                            <div class="card-title">Penjualan Hari Ini</div>
                        </div>
                        <div class="card-value"><?php echo formatCurrency($total_penjualan_hari ?? 0); ?></div>
                        <div class="card-subtitle">Total pendapatan hari ini</div>
                    </div>

                    <div class="dashboard-card">
                        <div class="card-header">
                            <div class="card-icon success">
                                <i>📊</i>
                            </div>
                            <div class="card-title">Transaksi Hari Ini</div>
                        </div>
                        <div class="card-value"><?php echo $total_transaksi_hari ?? 0; ?></div>
                        <div class="card-subtitle">Jumlah transaksi hari ini</div>
                    </div>
                    <?php endif; ?>

                    <?php if ($role === 'admin' || $role === 'gudang'): ?>
                    <div class="dashboard-card">
                        <div class="card-header">
                            <div class="card-icon warning">
                                <i>💊</i>
                            </div>
                            <div class="card-title">Total barang</div>
                        </div>
                        <div class="card-value"><?php echo $total_barang ?? 0; ?></div>
                        <div class="card-subtitle">Jumlah jenis barang</div>
                    </div>

                    <div class="dashboard-card">
                        <div class="card-header">
                            <div class="card-icon danger">
                                <i>⚠️</i>
                            </div>
                            <div class="card-title">Stok Minimum</div>
                        </div>
                        <div class="card-value"><?php echo $stok_minimum ?? 0; ?></div>
                        <div class="card-subtitle">barang dengan stok minimum</div>
                    </div>
                    <?php endif; ?>

                    <?php if ($role === 'admin'): ?>
                    <div class="dashboard-card">
                        <div class="card-header">
                            <div class="card-icon info">
                                <i>📈</i>
                            </div>
                            <div class="card-title">Penjualan Bulan Ini</div>
                        </div>
                        <div class="card-value"><?php echo formatCurrency($total_penjualan_bulan ?? 0); ?></div>
                        <div class="card-subtitle">Total pendapatan bulan ini</div>
                    </div>

                    <div class="dashboard-card">
                        <div class="card-header">
                            <div class="card-icon primary">
                                <i>📦</i>
                            </div>
                            <div class="card-title">Pembelian Bulan Ini</div>
                        </div>
                        <div class="card-value"><?php echo formatCurrency($total_pembelian_bulan ?? 0); ?></div>
                        <div class="card-subtitle">Total pembelian bulan ini</div>
                    </div>
                    <?php endif; ?>
                </div>

                <?php if ($role === 'admin'): ?>
                <!-- Trending Products Charts (7 Hari Terakhir) -->
                <div class="charts-grid">
                    <div class="chart-card">
                        <div class="chart-header">
                            <h3 class="chart-title">Proporsi Produk Trending</h3>
                            <span class="chart-badge">7 Hari Terakhir</span>
                        </div>
                        <div class="chart-body">
                            <?php if (empty($produk_trending)): ?>
                                <div class="chart-empty">
                                    <div>
                                        <p style="margin-bottom: 12px;">Belum ada data penjualan dalam 7 hari terakhir.</p>
                                        <?php if (file_exists(__DIR__ . '/seed_data.php')): ?>
                                            <a href="seed_data.php" class="btn btn-primary" style="padding: 8px 16px; min-width: auto;">Isi Data Dummy Sekarang</a>
                                        <?php endif; ?>
                                    </div>
                                </div>
                            <?php else: ?>
                                <canvas id="trendingPieChart"></canvas>
                            <?php endif; ?>
                        </div>
                    </div>

                    <div class="chart-card">
                        <div class="chart-header">
                            <h3 class="chart-title">Produk Paling Sering Terjual</h3>
                            <span class="chart-badge">7 Hari Terakhir</span>
                        </div>
                        <div class="chart-body">
                            <?php if (empty($produk_trending)): ?>
                                <div class="chart-empty">
                                    <div>
                                        <p style="margin-bottom: 12px;">Belum ada data penjualan dalam 7 hari terakhir.</p>
                                        <?php if (file_exists(__DIR__ . '/seed_data.php')): ?>
                                            <a href="seed_data.php" class="btn btn-primary" style="padding: 8px 16px; min-width: auto;">Isi Data Dummy Sekarang</a>
                                        <?php endif; ?>
                                    </div>
                                </div>
                            <?php else: ?>
                                <canvas id="trendingBarChart"></canvas>
                            <?php endif; ?>
                        </div>
                    </div>
                </div>
                <?php endif; ?>

                <!-- Recent Activities -->
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(400px, 1fr)); gap: 20px;">
                    <?php if ($role === 'admin' || $role === 'kasir'): ?>
                    <div class="table-container">
                        <div class="table-header">
                            <h3 class="table-title">Penjualan Terbaru</h3>
                        </div>
                        <div style="padding: 0;">
                            <?php if (empty($recent_penjualan)): ?>
                                <p style="padding: 20px; text-align: center; color: #666;">Tidak ada data penjualan</p>
                            <?php else: ?>
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>No. Transaksi</th>
                                            <th>Total</th>
                                            <th>Waktu</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($recent_penjualan as $row): ?>
                                        <tr>
                                            <td><?php echo $row['no_transaksi']; ?></td>
                                            <td><?php echo formatCurrency($row['total_harga']); ?></td>
                                            <td><?php echo date('d/m/Y H:i', strtotime($row['tanggal_penjualan'])); ?></td>
                                        </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            <?php endif; ?>
                        </div>
                    </div>
                    <?php endif; ?>

                    <?php if ($role === 'admin' || $role === 'gudang'): ?>
                    <div class="table-container">
                        <div class="table-header">
                            <h3 class="table-title">Pembelian Terbaru</h3>
                        </div>
                        <div style="padding: 0;">
                            <?php if (empty($recent_pembelian)): ?>
                                <p style="padding: 20px; text-align: center; color: #666;">Tidak ada data pembelian</p>
                            <?php else: ?>
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>No. Faktur</th>
                                            <th>Total</th>
                                            <th>Tanggal</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($recent_pembelian as $row): ?>
                                        <tr>
                                            <td><?php echo $row['no_faktur']; ?></td>
                                            <td><?php echo formatCurrency($row['total_harga']); ?></td>
                                            <td><?php echo date('d/m/Y', strtotime($row['tanggal_pembelian'])); ?></td>
                                        </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            <?php endif; ?>
                        </div>
                    </div>
                    <?php endif; ?>
                </div>
            </div>
        </main>
    </div>

    <?php if ($role === 'admin' && !empty($produk_trending)): ?>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
    <script>
        (function() {
            const trendingData = <?php echo json_encode($produk_trending, JSON_UNESCAPED_UNICODE); ?>;
            const labels = trendingData.map(item => item.nama_barang);
            const quantities = trendingData.map(item => Number(item.total_terjual));
            const transactions = trendingData.map(item => Number(item.jumlah_transaksi));
            const units = trendingData.map(item => item.satuan || 'pcs');

            const palette = [
                '#667eea',
                '#27ae60',
                '#f39c12',
                '#e74c3c',
                '#3498db',
                '#9b59b6',
                '#1abc9c',
                '#e67e22'
            ];
            const colors = labels.map((_, idx) => palette[idx % palette.length]);

            const pieCtx = document.getElementById('trendingPieChart');
            if (pieCtx && typeof Chart !== 'undefined') {
                new Chart(pieCtx, {
                    type: 'pie',
                    data: {
                        labels: labels,
                        datasets: [{
                            data: quantities,
                            backgroundColor: colors,
                            borderColor: '#ffffff',
                            borderWidth: 2
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'right',
                                labels: {
                                    boxWidth: 14,
                                    padding: 12
                                }
                            },
                            tooltip: {
                                callbacks: {
                                    label: function(context) {
                                        const idx = context.dataIndex;
                                        const total = quantities.reduce((a, b) => a + b, 0);
                                        const val = quantities[idx];
                                        const pct = total > 0 ? ((val / total) * 100).toFixed(1) : 0;
                                        return `${labels[idx]}: ${val} ${units[idx]} (${pct}%)`;
                                    }
                                }
                            }
                        }
                    }
                });
            }

            const barCtx = document.getElementById('trendingBarChart');
            if (barCtx && typeof Chart !== 'undefined') {
                new Chart(barCtx, {
                    type: 'bar',
                    data: {
                        labels: labels,
                        datasets: [{
                            label: 'Jumlah Terjual',
                            data: quantities,
                            backgroundColor: colors,
                            borderRadius: 6,
                            maxBarThickness: 42
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                display: false
                            },
                            tooltip: {
                                callbacks: {
                                    label: function(context) {
                                        const idx = context.dataIndex;
                                        return `Terjual: ${quantities[idx]} ${units[idx]} (${transactions[idx]} transaksi)`;
                                    }
                                }
                            }
                        },
                        scales: {
                            y: {
                                beginAtZero: true,
                                ticks: {
                                    precision: 0
                                },
                                title: {
                                    display: true,
                                    text: 'Jumlah Terjual'
                                }
                            },
                            x: {
                                ticks: {
                                    maxRotation: 30,
                                    minRotation: 0
                                }
                            }
                        }
                    }
                });
            }
        })();
    </script>
    <?php endif; ?>
</body>
</html>
