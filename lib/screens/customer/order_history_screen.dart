import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../utils/helpers.dart';
import '../../widgets/status_badge.dart';
import 'order_detail_screen.dart';

/// Halaman Riwayat Transaksi Pesanan Customer dengan filter kategori status dan progress stepper visual.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  // Filter status aktif saat ini ("Semua" berarti menampilkan seluruh transaksi)
  String _selectedFilter = 'Semua';

  // Daftar label kategori status untuk chip filter horizontal
  final List<String> _filters = [
    'Semua',
    'Menunggu',
    'Diproses',
    'Dikirim',
    'Selesai',
    'Batal',
  ];

  @override
  void initState() {
    super.initState();
    // Memicu pengambilan data riwayat transaksi saat layar dibuka pertama kali
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).fetchOrders(reset: true);
    });
  }

  /// Memetakan label filter lokal bahasa Indonesia ke status teknis database backend.
  String? _mapFilterToStatus(String filter) {
    switch (filter) {
      case 'Menunggu':
        return 'pending';
      case 'Diproses':
        return 'processing';
      case 'Dikirim':
        return 'shipped';
      case 'Selesai':
        return 'delivered';
      case 'Batal':
        return 'cancelled';
      default:
        return null; // 'Semua' filter mengembalikan null (tanpa filter status)
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Saya', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          // Menyaring list transaksi lokal berdasarkan filter status yang sedang dipilih
          final filteredOrders = provider.orders.where((order) {
            final targetStatus = _mapFilterToStatus(_selectedFilter);
            if (targetStatus == null) return true;
            return order.status.toLowerCase() == targetStatus;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Bar Filter Kategori Horizontal (Chips Filter)
              SizedBox(
                height: 54,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _filters.length,
                  itemBuilder: (context, index) {
                    final filterName = _filters[index];
                    final isSelected = _selectedFilter == filterName;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(
                          filterName,
                          style: TextStyle(
                            color: isSelected 
                                ? Colors.white 
                                : (isDark ? Colors.grey[300] : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedFilter = filterName;
                            });
                          }
                        },
                        selectedColor: primaryColor,
                        checkmarkColor: Colors.white,
                        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected 
                                ? primaryColor 
                                : (isDark ? Colors.white.withOpacity(0.08) : Colors.grey.withOpacity(0.12)),
                          ),
                        ),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                    );
                  },
                ),
              ),

              // 2. Daftar Transaksi Pesanan (ListView)
              Expanded(
                child: provider.isLoadingOrders
                    ? const Center(child: CircularProgressIndicator())
                    : filteredOrders.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Tidak Ada Transaksi',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _selectedFilter == 'Semua'
                                        ? 'Anda belum pernah berbelanja di BinaMart.'
                                        : 'Tidak ada transaksi dengan status "$_selectedFilter".',
                                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => provider.fetchOrders(reset: true),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              itemCount: filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = filteredOrders[index];

                                // Menghitung persentase progress stepper dan warna sesuai status pesanan saat ini
                                double progress = 0.0;
                                Color progressColor = Colors.orange;

                                switch (order.status.toLowerCase()) {
                                  case 'pending':
                                    progress = 0.25;
                                    progressColor = Colors.orange;
                                    break;
                                  case 'processing':
                                    progress = 0.50;
                                    progressColor = Colors.blue;
                                    break;
                                  case 'shipped':
                                    progress = 0.75;
                                    progressColor = Colors.purple;
                                    break;
                                  case 'delivered':
                                    progress = 1.0;
                                    progressColor = Colors.green;
                                    break;
                                  case 'cancelled':
                                    progress = 1.0;
                                    progressColor = Colors.redAccent;
                                    break;
                                }

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.02),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      )
                                    ],
                                    border: Border.all(
                                      color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () {
                                      // Navigasi ke halaman detail pesanan tunggal saat kartu diketuk
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => OrderDetailScreen(orderId: order.id),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Baris Atas: Kode Transaksi dan Lencana Status
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Pesanan #${order.shortId}',
                                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
                                              ),
                                              StatusBadge(status: order.status),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          
                                          // Baris Linear Stepper Kemajuan Transaksi
                                          if (order.status.toLowerCase() != 'cancelled') ...[
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: LinearProgressIndicator(
                                                value: progress,
                                                minHeight: 4,
                                                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                                                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                                              ),
                                            ),
                                            const SizedBox(height: 14),
                                          ] else ...[
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: LinearProgressIndicator(
                                                value: 1.0,
                                                minHeight: 4,
                                                backgroundColor: Colors.transparent,
                                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.redAccent),
                                              ),
                                            ),
                                            const SizedBox(height: 14),
                                          ],

                                          // Penayangan Preview Produk Belanjaan (Lazy Loaded secara asinkron)
                                          _buildItemsPreview(context, provider, order, isDark),

                                          // Baris Informasi Tanggal Transaksi
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Tanggal Transaksi',
                                                style: TextStyle(color: Colors.grey[500], fontSize: 12.5),
                                              ),
                                              Text(
                                                AppHelpers.formatDate(order.createdAt),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          
                                          // Baris Informasi Total Nominal Pembayaran Belanja
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Total Pembayaran',
                                                style: TextStyle(color: Colors.grey[500], fontSize: 12.5),
                                              ),
                                              Text(
                                                AppHelpers.formatRupiah(order.totalPrice),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  color: primaryColor,
                                                  fontSize: 14.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          
                                          // Baris Informasi Alamat Tujuan Pengiriman Barang
                                          Row(
                                            children: [
                                              const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  order.shippingAddress,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(color: Colors.grey[500], fontSize: 11.5),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Icon(Icons.chevron_right_rounded, color: Colors.grey[400], size: 20),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Membangun widget preview produk (nama, jumlah beli, gambar, dan deskripsi produk)
  /// yang dimuat secara malas (lazy loading) ketika kartu dirender di layar.
  Widget _buildItemsPreview(BuildContext context, OrderProvider provider, OrderModel order, bool isDark) {
    final items = provider.getOrderItems(order.id);
    final isLoading = provider.isOrderItemsLoading(order.id);

    // Memicu pencarian item produk asinkron ke API di latar belakang jika datanya belum di-cache
    if (items == null && !isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.fetchItemsForOrder(order.id);
      });
    }

    // Menampilkan indikator loading kecil jika data sedang diambil
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: Center(
          child: SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 1.5),
          ),
        ),
      );
    }

    if (items == null || items.isEmpty) {
      return const SizedBox.shrink();
    }

    final firstItem = items.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail Gambar Produk pertama
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: firstItem.productImageUrl,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  width: 40,
                  height: 40,
                  child: const Icon(Icons.image, size: 18, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama Produk pertama + Kuantitas Beli
                  Text(
                    '${firstItem.productName} (${firstItem.quantity}x)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Deskripsi Produk pertama (maksimal 1 baris miring)
                  if (firstItem.productDescription.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      firstItem.productDescription,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        // Keterangan penjelas jika ada produk tambahan lainnya di transaksi yang sama
        if (items.length > 1) ...[
          const SizedBox(height: 8),
          Text(
            '+ ${items.length - 1} produk lainnya',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const Divider(height: 20),
      ],
    );
  }

  Color themeColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }
}
