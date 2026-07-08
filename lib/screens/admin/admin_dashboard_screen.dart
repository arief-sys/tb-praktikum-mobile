import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/admin_provider.dart';
import '../../providers/product_provider.dart';
import '../../models/product_model.dart';
import '../../utils/helpers.dart';

/// Halaman Dashboard Utama untuk memantau ringkasan statistik toko dan produk terlaris bagi Admin.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Memanggil API rekap statistik dan produk terlaris di latar belakang saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      adminProvider.fetchStats();
      adminProvider.fetchTopProducts();
      
      // Memuat katalog produk lokal jika masih kosong untuk lookup gambar thumbnail
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      if (productProvider.products.isEmpty) {
        productProvider.fetchProducts(reset: true);
      }
    });
  }

  /// Memperbarui seluruh data statistik di dashboard secara manual via refresh indicator.
  Future<void> _refreshData() async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    await Future.wait([
      adminProvider.fetchStats(),
      adminProvider.fetchTopProducts(),
      productProvider.fetchProducts(reset: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Utama', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: Consumer<AdminProvider>(
        builder: (context, provider, _) {
          // Menampilkan loading indikator jika data stats utama belum siap
          if (provider.isLoadingStats && provider.stats == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final stats = provider.stats;
          // Penanganan jika gagal mengambil data dari server
          if (stats == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    const Text(
                      'Gagal Memuat Data Statistik',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pastikan server backend aktif dan koneksi internet Anda stabil.',
                      style: TextStyle(color: Colors.grey[500], fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _refreshData,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Banner Selamat Datang Premium (Greeting Banner)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3B82F6).withOpacity(0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 28),
                            SizedBox(width: 8),
                            Text(
                              'Halo, Administrator!',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Pantau ringkasan penjualan, transaksi, stok barang, dan performa omset toko BinaMart secara real-time.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 2. Grid Kartu Metrik Statistik Toko (Revenue, Orders, Products, Users)
                  const Text(
                    'Statistik Toko',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _metricCard(
                        title: 'Total Pendapatan',
                        value: AppHelpers.formatRupiah(stats.totalRevenue),
                        icon: Icons.monetization_on_rounded,
                        color: Colors.green,
                        isDark: isDark,
                        isCurrency: true,
                      ),
                      _metricCard(
                        title: 'Total Pesanan',
                        value: stats.totalOrders.toString(),
                        icon: Icons.assignment_rounded,
                        color: Colors.orangeAccent,
                        isDark: isDark,
                      ),
                      _metricCard(
                        title: 'Total Produk',
                        value: stats.totalProducts.toString(),
                        icon: Icons.shopping_bag_rounded,
                        color: Colors.blueAccent,
                        isDark: isDark,
                      ),
                      _metricCard(
                        title: 'Total User',
                        value: stats.totalUsers.toString(),
                        icon: Icons.people_alt_rounded,
                        color: Colors.purple,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // 3. Rekap Transaksi berdasarkan Status Pesanan
                  const Text(
                    'Status Pesanan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.1 : 0.02),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        _statusRow('Menunggu Konfirmasi', stats.ordersByStatus.pending, Colors.orange),
                        const Divider(height: 16),
                        _statusRow('Sedang Diproses', stats.ordersByStatus.processing, Colors.blue),
                        const Divider(height: 16),
                        _statusRow('Dalam Pengiriman', stats.ordersByStatus.shipped, Colors.purple),
                        const Divider(height: 16),
                        _statusRow('Selesai (Delivered)', stats.ordersByStatus.delivered, Colors.green),
                        const Divider(height: 16),
                        _statusRow('Dibatalkan', stats.ordersByStatus.cancelled, Colors.red),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 4. Daftar 10 Produk Paling Laris (Top Sold Products)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Produk Paling Laris',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (provider.isLoadingTopProducts)
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  if (provider.topProducts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada data penjualan produk.',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13.5),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.topProducts.length,
                      itemBuilder: (context, index) {
                        final topItem = provider.topProducts[index];
                        
                        // Mencari data gambar produk secara dinamis di katalog lokal
                        final prodProv = Provider.of<ProductProvider>(context, listen: false);
                        ProductModel? matchedProduct;
                        try {
                          matchedProduct = prodProv.products.firstWhere(
                            (p) => p.id == topItem.productId,
                          );
                        } catch (_) {
                          matchedProduct = null;
                        }
                        
                        final imageUrl = topItem.imageUrl.isNotEmpty 
                            ? topItem.imageUrl 
                            : (matchedProduct?.imageUrl ?? '');

                        // Menghitung rasio progress bar untuk grafik batang penjualan relatif
                        final maxSold = provider.topProducts.first.totalSold;
                        final double progress = maxSold > 0 ? topItem.totalSold / maxSold : 0.0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.08 : 0.01),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              // Lencana Peringkat Visual Emas/Perak/Perunggu
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: index == 0
                                      ? const Color(0xFFFEF3C7) // Amber/Emas
                                      : index == 1
                                          ? const Color(0xFFF1F5F9) // Slate/Perak
                                          : index == 2
                                              ? const Color(0xFFFFEDD5) // Orange/Perunggu
                                              : Colors.grey.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: index < 3
                                    ? Icon(
                                        index == 0
                                            ? Icons.workspace_premium_rounded
                                            : Icons.emoji_events_rounded,
                                        color: index == 0
                                            ? Colors.amber[800]
                                            : index == 1
                                                ? Colors.green[600]
                                                : Colors.orange[800],
                                        size: 18,
                                      )
                                    : Text(
                                        (index + 1).toString(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.grey[400] : Colors.grey[700],
                                          fontSize: 12,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Gambar Thumbnail Produk Terlaris
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) => Container(
                                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                                    width: 44,
                                    height: 44,
                                    child: const Icon(Icons.image, size: 20, color: Colors.grey),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Detail Produk, Nama, & Progress Bar Chart Penjualan Relatif
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      topItem.productName,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    
                                    // Grafik progress perbandingan volume penjualan
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 5,
                                        backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          index == 0 
                                              ? Colors.amber 
                                              : index == 1 
                                                  ? Colors.green 
                                                  : index == 2 
                                                      ? Colors.orangeAccent 
                                                      : primaryColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    
                                    Text(
                                      'Omset: ${AppHelpers.formatRupiah(topItem.totalRevenue)}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Badge Total Unit Terjual
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${topItem.totalSold} Pcs',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Widget pembantu untuk menggambar kartu metrik di dashboard admin.
  Widget _metricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
    bool isCurrency = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.08 : 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 10.5, 
                    color: Colors.grey[500], 
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isCurrency ? 12 : 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Widget pembantu untuk menggambar status baris pesanan beserta jumlah transaksi.
  Widget _statusRow(String title, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              '$count Transaksi',
              style: TextStyle(
                fontWeight: FontWeight.w900, 
                color: color, 
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
