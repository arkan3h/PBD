-- 1
-- Total Penjualan per Pelanggan 
-- Tujuan: Menampilkan total nominal transaksi tiap pelanggan. 

SELECT p.PgNama, COALESCE(( 
   SELECT SUM(dp.Jumlah * pr.HargaJual) 
   FROM Detail_Penjualan dp 
   JOIN Produk pr ON dp.ProdukID = pr.ProdukID 
   JOIN Transaksi_Penjualan tp2 ON dp.PenjualanID = tp2.PenjualanID 
   WHERE tp2.PelangganID = p.PelangganID 
), 0) AS total_belanja 
FROM Pelanggan p; 

-- 2
-- Total Penjualan yang Dilayani Setiap Kasir 
-- Tujuan: Mengetahui omset per kasir. 

SELECT k.KsrNama, COALESCE(( 
   SELECT SUM(dp.Jumlah * pr.HargaJual) 
   FROM Detail_Penjualan dp 
   JOIN Produk pr ON dp.ProdukID = pr.ProdukID 
   JOIN Transaksi_Penjualan tp ON dp.PenjualanID = tp.PenjualanID 
   WHERE tp.KasirID = k.KasirID 
), 0) AS total_omset 
FROM Kasir k; 
 
-- 3
-- Produk dengan Penjualan Tertinggi 
-- Tujuan: Menemukan produk paling laris. 

SELECT p.PNama, COALESCE(( 
   SELECT SUM(dp.Jumlah) 
   FROM Detail_Penjualan dp 
   WHERE dp.ProdukID = p.ProdukID 
), 0) AS total_terjual 
FROM Produk p 
ORDER BY total_terjual DESC 
LIMIT 5; 

-- 4
-- Supplier dengan Total Pembelian Terbesar 
-- Tujuan: Mengetahui supplier paling sering digunakan. 

SELECT s.SNama, COALESCE(( 
   SELECT SUM(dp.HargaBeli * dp.JumlahBeli) 
   FROM Detail_Pembelian dp 
   JOIN Transaksi_Pembelian tp ON dp.PembelianID = tp.PembelianID 
   WHERE tp.SupplierID = s.SupplierID 
), 0) AS total_pembelian 
FROM Supplier s 
ORDER BY total_pembelian DESC
LIMIT 5; 

-- 5
-- Pelanggan yang Paling Sering Berbelanja 
-- Tujuan: Menemukan pelanggan loyal. 

SELECT p.PgNama, ( 
    SELECT COUNT(*) 
    FROM Transaksi_Penjualan t 
    WHERE t.PelangganID = p.PelangganID 
) AS jumlah_transaksi 
FROM Pelanggan p 
ORDER BY jumlah_transaksi DESC 
LIMIT 5; 

-- 6
-- Daftar Produk yang Pernah Dibeli oleh Pelanggan Tertentu 
-- Tujuan: Mengetahui riwayat pembelian pelanggan. 

SELECT pr.Pnama 
FROM Produk pr 
WHERE pr.ProdukID IN ( 
    SELECT dp.ProdukID 
    FROM Detail_Penjualan dp 
    JOIN Transaksi_Penjualan tp ON dp.PenjualanID = tp.PenjualanID 
    WHERE tp.PelangganID = 2 
); 

-- 7
-- Total Stok Akhir Tiap Produk 
-- Tujuan: Mengetahui stok tersedia berdasarkan pembelian dan penjualan. 

SELECT pr.PNama, 
    (SELECT COALESCE(SUM(dp.JumlahBeli),0)  
    FROM Detail_Pembelian dp  
    WHERE dp.ProdukID = pr.ProdukID) 
    -
    (SELECT COALESCE(SUM(dj.Jumlah),0)  
    FROM Detail_Penjualan dj  
    WHERE dj.ProdukID = pr.ProdukID) 
AS stok_akhir 
FROM Produk pr; 

-- 8
-- Produk dengan Margin Keuntungan Tertinggi 
-- Tujuan: Menganalisis laba per produk. 

SELECT pr.PNama, 
    COALESCE((pr.HargaJual - ( 
        SELECT AVG(dp.HargaBeli)
        FROM Detail_Pembelian dp 
        WHERE dp.ProdukID = pr.ProdukID 
    )), 0) AS rata_margin 
FROM Produk pr 
ORDER BY rata_margin DESC
LIMIT 5;

-- 9
-- Total Nilai Transaksi Penjualan per Hari 
-- Tujuan: Memonitor omset harian. 

SELECT 
    tp.Tanggal,
    SUM(dp.Jumlah * pr.HargaJual) AS total_harian
FROM Transaksi_Penjualan tp
JOIN Detail_Penjualan dp ON tp.PenjualanID = dp.PenjualanID
JOIN Produk pr ON dp.ProdukID = pr.ProdukID
GROUP BY tp.Tanggal
ORDER BY tp.Tanggal; 

-- 10
-- Produk yang Tidak Pernah Terjual 
-- Tujuan: Mengetahui barang tidak laku. 

SELECT p.PNama 
FROM Produk p 
WHERE p.ProdukID NOT IN ( 
    SELECT DISTINCT dp.ProdukID FROM Detail_Penjualan dp 
);

-- 11
-- Supplier yang Paling Banyak Jenis Produk Dikirim 
-- Tujuan: Mengevaluasi produktivitas supplier. 

SELECT s.SNama, ( 
    SELECT COUNT(DISTINCT dp.ProdukID) 
    FROM Detail_Pembelian dp 
    JOIN Transaksi_Pembelian tp ON dp.PembelianID = tp.PembelianID 
    WHERE tp.SupplierID = s.SupplierID 
) AS jumlah_produk 
FROM Supplier s 
ORDER BY jumlah_produk DESC; 

-- 12
-- Kasir dengan Jumlah Transaksi Terbanyak 
-- Tujuan: Mengetahui kasir paling aktif. 

SELECT k.KsrNama, ( 
    SELECT COUNT(*) 
    FROM Transaksi_Penjualan t 
    WHERE t.KasirID = k.KasirID 
) AS jumlah_transaksi 
FROM Kasir k 
ORDER BY jumlah_transaksi DESC; 

-- 13
-- Rata-rata Penjualan Produk per Transaksi 
-- Tujuan: Mengukur efisiensi penjualan tiap transaksi. 

SELECT t.PenjualanID, 
    (SELECT AVG(dp.Jumlah) 
     FROM Detail_Penjualan dp 
     WHERE dp.PenjualanID = t.PenjualanID) AS rata_jumlah 
FROM Transaksi_Penjualan t; 

-- 14
-- Nilai Pembelian per Supplier dalam 1 Bulan 
-- Tujuan: Melihat total pembelian tiap supplier dalam bulan berjalan. 

SELECT s.SNama, COALESCE(( 
    SELECT SUM(dp.HargaBeli * dp.JumlahBeli) 
    FROM Detail_Pembelian dp 
    JOIN Transaksi_Pembelian tp ON dp.PembelianID = tp.PembelianID 
    WHERE tp.SupplierID = s.SupplierID 
    AND DATE_PART('month', tp.Tanggal) = DATE_PART('month', CURRENT_DATE) 
    AND DATE_PART('year', tp.Tanggal) = DATE_PART('year', CURRENT_DATE)
), 0) AS total_bulan_ini 
FROM Supplier s; 

-- 15
-- Keuntungan Total Warung Madura 
-- Tujuan: Menghitung total laba bersih (penjualan - pembelian). 

SELECT 
    (SELECT SUM(dp.Jumlah * pr.HargaJual) 
    FROM Detail_Penjualan dp 
    JOIN Produk pr ON dp.ProdukID = pr.ProdukID) 
    -
    (SELECT SUM(dp2.HargaBeli * dp2.JumlahBeli) 
    FROM Detail_Pembelian dp2) 
  AS total_keuntungan;  