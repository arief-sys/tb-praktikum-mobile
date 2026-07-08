import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/order_item_card.dart';

/// Layar Detail Pesanan untuk menampilkan status pengiriman, alamat,
/// detail produk yang dibeli, dan total harga pesanan tertentu.
class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mengambil detail lengkap pesanan berdasarkan ID saat layar dibuka
      Provider.of<OrderProvider>(context, listen: false).fetchOrderDetail(widget.orderId);
    });
  }

  /// Membuat stepper visual penanda status alur pengiriman pesanan (Pending -> Processing -> Shipped -> Delivered).
  /// Menampilkan status pembatalan khusus jika transaksi dibatalkan.
  Widget _buildStatusStepper(String status, bool isDark) {
    final statusList = ['pending', 'processing', 'shipped', 'delivered'];
    final labels = ['Menunggu', 'Diproses', 'Dikirim', 'Selesai'];
    final icons = [Icons.receipt_long, Icons.sync_alt_outlined, Icons.local_shipping_outlined, Icons.task_alt];
    
    final currentIndex = statusList.indexOf(status.toLowerCase());
    
    // If order is cancelled, draw a special warning block instead of stepper
    if (status.toLowerCase() == 'cancelled') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withOpacity(0.2)),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pesanan Dibatalkan',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 14),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Transaksi ini telah dibatalkan dan tidak dapat diproses lebih lanjut.',
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  )
                ],
              ),
            )
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.15),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(4, (index) {
          final isCompleted = index <= currentIndex;
          final isCurrent = index == currentIndex;
          final color = isCompleted
              ? (isCurrent ? Colors.teal : Theme.of(context).primaryColor)
              : Colors.grey[300]!;
              
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    // Left connector line
                    Expanded(
                      child: Container(
                        height: 3,
                        color: index == 0
                            ? Colors.transparent
                            : (index <= currentIndex ? Theme.of(context).primaryColor : Colors.grey[200]),
                      ),
                    ),
                    // Icon Circle
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isCurrent ? color : color.withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        icons[index],
                        size: 16,
                        color: isCurrent ? Colors.white : color,
                      ),
                    ),
                    // Right connector line
                    Expanded(
                      child: Container(
                        height: 3,
                        color: index == 3
                            ? Colors.transparent
                            : (index < currentIndex ? Theme.of(context).primaryColor : Colors.grey[200]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted
                        ? (isDark ? Colors.white : Colors.black87)
                        : Colors.grey[400],
                  ),
                )
              ],
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingDetail) {
            return const Center(child: CircularProgressIndicator());
          }

          final order = provider.selectedOrder;
          if (order == null) {
            return const Center(child: Text('Gagal memuat detail pesanan.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stepper Progression Graphic
                _buildStatusStepper(order.status, isDark),
                const SizedBox(height: 24),

                // Order General Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Nomor Pesanan',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13),
                          ),
                          Text(
                            '#${order.shortId}',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Waktu Pemesanan',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13),
                          ),
                          Text(
                            AppHelpers.formatDate(order.createdAt),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status Terakhir',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13),
                          ),
                          StatusBadge(status: order.status),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Shipping Details Card
                const Text(
                  'Informasi Pengiriman',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Alamat:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.shippingAddress,
                        style: const TextStyle(fontSize: 13.5, height: 1.45),
                      ),
                      if (order.notes.isNotEmpty) ...[
                        const Divider(height: 24),
                        const Text(
                          'Catatan Tambahan:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.notes,
                          style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                        ),
                      ]
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Order Items list
                const Text(
                  'Daftar Belanja',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
                    ),
                  ),
                  child: Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: order.items.length,
                        itemBuilder: (context, index) {
                          return OrderItemCard(item: order.items[index]);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pembayaran',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            AppHelpers.formatRupiah(order.totalPrice),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
