# Laporan Perbaikan Bug — Sistem POS Minimart

**Nama Proyek:** Sistem POS Minimart
**Direktori:** `C:\laragon\www\pos_minimart`
**Tanggal Perbaikan:** 3 Desember 2026
**Teknologi:** PHP 8.3, MySQL, PDO, HTML/CSS/JavaScript

---

## 1. Ringkasan

Pada proyek ini telah diperbaiki **7 bug** yang mencakup masalah keamanan transaksi, integritas stok, konsistensi data, dan keamanan form.

| No | Bug | Tingkat | Status |
|----|-----|---------|--------|
| 1 | Harga, total, dan jumlah transaksi penjualan tidak divalidasi di server | Kritis | Selesai |
| 2 | Stok barang bisa menjadi negatif | Kritis | Selesai |
| 3 | Pembelian bisa diselesaikan (complete) dua kali | Kritis | Selesai |
| 4 | Tanggal expired kosong menyebabkan error database | Kritis | Selesai |
| 5 | Halaman `unauthorized.php` rusak (konstanta `APP_NAME` tidak terdefinisi) | Kritis | Selesai |
| 6 | Data pembelian tidak divalidasi di server | Tinggi | Selesai |
| 7 | Form tidak memiliki proteksi CSRF | Tinggi | Selesai |

---

## 2. Detail Perbaikan

### Bug 1 — Validasi Harga, Total, dan Jumlah Transaksi Penjualan Tidak Ada di Server

**File:** `penjualan.php`

**Masalah:**
Server menerima data item dari browser apa adanya, termasuk `price`, `subtotal`, `diskon`, `ppn`, `total_harga`, `total_bayar`, dan `kembalian`. Nilai-nilai tersebut disimpan langsung ke database tanpa dicek ulang. Akibatnya, harga atau total transaksi bisa dipalsukan melalui request POST, dan jumlah barang negatif dapat menambah stok.

**Perbaikan:**
- Data item JSON wajib valid dan tidak kosong.
- `barang_id` harus ada di database.
- `quantity` harus bilangan bulat lebih dari 0.
- **Harga satuan selalu diambil dari database** (`barang.harga_jual`), bukan dari browser.
- Diskon item dan diskon global di-clamp agar tidak negatif dan tidak melebihi subtotal.
- PPN, total harga, dan kembalian dihitung ulang sepenuhnya di server.
- Jumlah bayar harus mencukupi total transaksi.
- Stok dicek sebelum transaksi dan dikurangi secara atomik.

**Hasil Pengujian:**
- Transaksi dengan `quantity = -5` ditolak: `Error: Data item tidak valid`, tidak ada transaksi, stok tidak berubah.
- Transaksi melebihi stok ditolak: `Stok barang "..." tidak mencukupi (tersedia: 10)`.
- Transaksi dengan harga/total dipalsukan tetap tersimpan sesuai harga database (harga 2.000, total 4.400, kembalian 5.600).
- Perhitungan diskon item + diskon global + PPN terverifikasi benar.

---

### Bug 2 — Stok Barang Bisa Menjadi Negatif

**File:** `models/Barang.php`, `penjualan.php`, `stok.php`

**Masalah:**
Pengurangan stok menggunakan `UPDATE stok = stok - jumlah` tanpa syarat, sehingga stok bisa menjadi negatif. Penyesuaian stok manual juga tidak dicek dan bisa mengurangi stok melebihi jumlah yang tersedia.

**Perbaikan:**
- Menambahkan method `reduceStok($barang_id, $jumlah)` yang hanya berhasil jika `stok >= jumlah` (kondisi atomik di query `UPDATE`).
- Menambahkan method `adjustStok($barang_id, $adjustment)` yang hanya berhasil jika hasil akhir `stok + adjustment >= 0`.
- `penjualan.php` menggunakan `reduceStok()` dan membatalkan transaksi jika stok tidak mencukupi.
- `stok.php` menolak penyesuaian yang tidak valid, bernilai 0, atau berujung negatif.

**Hasil Pengujian:**
- Penjualan melebihi stok ditolak dan stok tetap.
- Penyesuaian stok `-100` saat stok 13 ditolak: `Gagal menyesuaikan stok! Pastikan stok tidak menjadi negatif.`

---

### Bug 3 — Pembelian Bisa Diselesaikan (Complete) Dua Kali

**File:** `pembelian.php`, `models/Pembelian.php`

**Masalah:**
Aksi `complete` langsung mengubah status menjadi `completed` lalu menambah stok, tanpa memastikan status sebelumnya masih `pending`. Jika request dikirim dua kali (double click / replay), stok bertambah dua kali.

**Perbaikan:**
- Menambahkan method `complete($id)` di model yang hanya mengubah status jika `status = 'pending'` (kondisional atomik).
- `pembelian.php` memanggil `complete()` di dalam transaksi dan membatalkan seluruh proses jika pembelian tidak ditemukan atau sudah diproses.

**Hasil Pengujian:**
- Complete pertama berhasil, status menjadi `completed`, stok bertambah sekali.
- Complete kedua ditolak: `Pembelian tidak ditemukan atau sudah diproses sebelumnya`, stok tidak berubah.

---

### Bug 4 — Tanggal Expired Kosong Menyebabkan Error Database

**File:** `models/Barang.php`

**Masalah:**
Kolom `tanggal_expired` bertipe `DATE`. Ketika form dikirim dengan tanggal kosong, nilai string kosong disimpan ke kolom DATE sehingga MySQL memunculkan error `Incorrect date value`.

**Perbaikan:**
- Nilai `tanggal_expired` yang kosong dikonversi menjadi `NULL` sebelum disimpan.
- Perbaikan berlaku untuk proses **create** dan **update** barang.

**Hasil Pengujian:**
- Tambah barang tanpa tanggal expired berhasil, kolom tersimpan `NULL`.
- Update barang dengan tanggal expired kosong juga berhasil, nilai tetap `NULL`.

---

### Bug 5 — Halaman `unauthorized.php` Rusak

**File:** `unauthorized.php`

**Masalah:**
Halaman tidak memuat `config/config.php`, sehingga konstanta `APP_NAME` tidak terdefinisi. Ketika pengguna tanpa hak akses diarahkan ke halaman ini, muncul error.

**Perbaikan:**
- Menambahkan `require_once 'config/config.php';` di bagian atas file.

**Hasil Pengujian:**
- User kasir membuka `users.php` → diarahkan ke `unauthorized.php`.
- Halaman tampil normal (HTTP 200) dengan judul `Akses Ditolak - Sistem POS Minimart`.

---

### Bug 6 — Data Pembelian Tidak Divalidasi di Server

**File:** `pembelian.php`

**Masalah:**
Sama seperti transaksi penjualan, data pembelian (vendor, tanggal, item, jumlah, harga, total) diterima dari browser tanpa validasi. Total harga bisa dipalsukan dan jumlah item negatif dapat merusak data.

**Perbaikan:**
- Item pembelian wajib valid dan tidak kosong.
- `vendor_id` wajib dipilih dan valid.
- Format `tanggal_pembelian` divalidasi sebagai `Y-m-d`.
- `barang_id` harus ada, `quantity > 0`, dan `price >= 0`.
- Total pembelian dihitung ulang dari `quantity × price` di server, bukan dari `total_harga` kiriman form.

**Hasil Pengujian:**
- Pembelian dengan quantity negatif ditolak: `Error: Data item pembelian tidak valid`.
- Total harga palsu diabaikan; yang tersimpan adalah hasil hitung server (5.000, bukan nilai kiriman).

---

### Bug 7 — Form Tidak Memiliki Proteksi CSRF

**File:** `config/config.php` dan seluruh halaman yang memiliki form POST:
`barang.php`, `customer.php`, `kategori.php`, `vendor.php`, `users.php`, `pembelian.php`, `penjualan.php`, `pengaturan.php`, `stok.php`, `login.php`.

**Masalah:**
Semua form POST dapat dikirim dari situs lain (Cross-Site Request Forgery), sehingga pengguna yang sedang login bisa tanpa sadar melakukan aksi seperti menghapus data atau mengubah pengaturan.

**Perbaikan:**
- Menambahkan helper di `config/config.php`:
  - `generateCsrfToken()` — membuat token acak per session.
  - `csrfField()` — menghasilkan hidden input `csrf_token`.
  - `verifyCsrfToken()` — memverifikasi token dengan `hash_equals()`.
  - `requireCsrf()` — menolak request POST tanpa token valid (HTTP 403).
- `requireCsrf()` dipanggil di awal seluruh halaman pemroses POST.
- Token ditambahkan ke semua form statis maupun form yang dibuat secara dinamis melalui JavaScript (hapus data dan proses transaksi).

**Hasil Pengujian:**
- `GET login.php` menampilkan token (64 karakter).
- `POST login.php` tanpa token → HTTP 403.
- `POST login.php` dengan token → HTTP 302 ke dashboard.
- `POST stok.php` tanpa token → HTTP 403.
- `POST stok.php` dengan token → diproses normal.
- Seluruh halaman (barang, customer, kategori, vendor, users, pembelian, pengaturan, stok, penjualan) menampilkan token tanpa error.

---

## 3. Daftar File yang Diubah

| File | Perubahan |
|------|-----------|
| `config/config.php` | Helper CSRF: `generateCsrfToken`, `csrfField`, `verifyCsrfToken`, `requireCsrf` |
| `penjualan.php` | Validasi transaksi server-side, harga dari DB, pemotongan stok atomik, token CSRF |
| `pembelian.php` | Validasi pembelian, total dihitung server, complete atomik, token CSRF |
| `models/Barang.php` | `reduceStok()`, `adjustStok()`, penanganan tanggal expired `NULL` |
| `models/Pembelian.php` | Method `complete()` atomik (hanya status `pending`) |
| `stok.php` | Validasi penyesuaian stok dan pencegahan stok negatif, token CSRF |
| `unauthorized.php` | Memuat `config/config.php` |
| `barang.php` | Token CSRF pada form create, update, dan hapus |
| `customer.php` | Token CSRF pada form create, update, dan hapus |
| `kategori.php` | Token CSRF pada form create, update, dan hapus |
| `vendor.php` | Token CSRF pada form create, update, dan hapus |
| `users.php` | Token CSRF pada form create, update, ubah password, dan hapus |
| `pengaturan.php` | Token CSRF pada form pengaturan |
| `login.php` | Token CSRF pada form login dan validasi POST |

---

## 4. Pengujian

Seluruh file yang diubah telah diperiksa sintaksnya dengan `php -l` dan dinyatakan **tidak ada syntax error**.

Pengujian fungsional dilakukan langsung terhadap aplikasi dan database MySQL, meliputi:

1. Pembuatan dan update barang tanpa tanggal expired.
2. Hak akses role kasir dan halaman `unauthorized.php`.
3. Penolakan quantity negatif dan transaksi melebihi stok.
4. Transaksi dengan harga/total yang dipalsukan.
5. Perhitungan diskon item, diskon global, PPN, dan kembalian.
6. Penolakan quantity pembelian negatif dan total pembelian palsu.
7. Pencegahan complete pembelian dua kali.
8. Penolakan penyesuaian stok yang berujung negatif.
9. Validasi CSRF: request tanpa token ditolak (403), dengan token diproses normal.

**Pembersihan:** Seluruh data uji (penjualan, detail penjualan, pembelian, detail pembelian, dan barang uji) telah dihapus. Jumlah baris pada tabel-tabel tersebut kembali 0.

---

## 5. Catatan Bug yang Belum Diperbaiki

Bug berikut ditemukan saat audit namun **belum** termasuk dalam perbaikan ini:

1. Session fixation — session ID belum di-regenerate saat login.
2. Race condition pada pembuatan nomor transaksi/faktur.
3. Nama kasir pada struk menggunakan user yang sedang login, bukan user pemilik transaksi.
4. Laporan pembelian masih menghitung pembelian berstatus `pending`.
5. Tombol "Detail" pada `pembelian.php` masih placeholder.
6. Path include `assets/css/dynamic.php` salah (`dirname(__DIR__)` mengarah ke `assets/config/config.php`).
7. Duplikat email / unique key memunculkan fatal error, bukan pesan yang ramah.
8. Double-encoding pada `sanitizeInput` yang digabung dengan escaping di model.
9. File `database/pos_minimart.sql` sudah usang dan belum memuat kolom `barang.diskon`, `detail_penjualan.diskon`, serta tabel `pengaturan`.

---

*Laporan ini dibuat berdasarkan perbaikan yang telah diterapkan dan diuji pada tanggal 3 Desember 2026.*
