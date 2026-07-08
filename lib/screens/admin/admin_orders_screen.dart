import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/status_badge.dart';

/// Layar untuk mengelola transaksi pesanan oleh Admin.
/// Admin dapat menyaring pesanan berdasarkan status dan mengubah status transaksi.
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final ScrollController _scrollController = ScrollController();

  // Daftar status penyaringan pesanan beserta labelnya
  final List<Map<String, String?>> _statusFilters = [
    {'label': 'Semua', 'value': null},
    {'label': 'Pending', 'value': 'pending'},
    {'label': 'Diproses', 'value': 'processing'},
    {'label': 'Dikirim', 'value': 'shipped'},
    {'label': 'Selesai', 'value': 'delivered'},
    {'label': 'Dibatalkan', 'value': 'cancelled'},
  ];

  @override
  void initState() {
    super.initState();
    // Menambahkan listener scroll untuk deteksi infinite scroll (load more)
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mengambil daftar pesanan admin pertama kali
      Provider.of<AdminProvider>(context, listen: false).fetchAdminOrders(reset: true);
    });
  }

  /// Memproses aksi scroll untuk load more pesanan jika pengguna mendekati akhir daftar.
  void _onScroll() {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      adminProvider.fetchAdminOrders();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Menampilkan dialog pilihan transisi status baru untuk pesanan tertentu.
  /// Membatasi opsi transisi status berdasarkan logika bisnis alur transaksi.
  void _showChangeStatusDialog(String orderId, String currentStatus) {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    
    if (currentStatus == 'delivered' || currentStatus == 'cancelled') {
      AppHelpers.showSnackBar(context, 'Pesanan dengan status "$currentStatus" tidak dapat diubah lagi.', isError: true);
      return;
    }

    List<String> targets = [];
    if (currentStatus == 'pending') {
      targets = ['processing', 'cancelled'];
    } else if (currentStatus == 'processing') {
      targets = ['shipped', 'cancelled'];
    } else if (currentStatus == 'shipped') {
      targets = ['delivered'];
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Update Status Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status saat ini: ${currentStatus.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
            const SizedBox(height: 16),
            const Text('Pilih transisi status selanjutnya:'),
            const SizedBox(height: 14),
            ...targets.map((status) {
              String label = status;
              Color color = Colors.grey;
              if (status == 'processing') {
                label = 'Proses (Processing)';
                color = Colors.blue;
              } else if (status == 'shipped') {
                label = 'Kirim (Shipped)';
                color = Colors.purple;
              } else if (status == 'delivered') {
                label = 'Selesai (Delivered)';
                color = Colors.green;
              } else if (status == 'cancelled') {
                label = 'Batalkan (Cancelled)';
                color = Colors.red;
              }
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      try {
                        await adminProvider.updateOrderStatus(orderId, currentStatus, status);
                        if (context.mounted) AppHelpers.showSnackBar(context, 'Status pesanan berhasil diperbarui!');
                      } catch (e) {
                        if (context.mounted) AppHelpers.showSnackBar(context, e.toString(), isError: true);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AdminProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Horizontal filters container
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _statusFilters.length,
                  itemBuilder: (context, index) {
                    final filter = _statusFilters[index];
                    final isSelected = provider.selectedStatusFilter == filter['value'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(filter['label']!),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            provider.selectStatusFilter(filter['value']);
                          }
                        },
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Orders List
              Expanded(
                child: provider.isLoadingOrders
                    ? const Center(child: CircularProgressIndicator())
                    : provider.adminOrders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  'Tidak ada transaksi pesanan',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => provider.fetchAdminOrders(reset: true),
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              itemCount: provider.adminOrders.length + (provider.hasMoreOrders ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == provider.adminOrders.length) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(vertical: 16.0),
                                      child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                                    ),
                                  );
                                }

                                final order = provider.adminOrders[index];
                                final isFinished = order.status == 'delivered' || order.status == 'cancelled';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.01),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      )
                                    ],
                                    border: Border.all(
                                      color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'ORDER: #${order.shortId}',
                                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
                                            ),
                                            StatusBadge(status: order.status),
                                          ],
                                        ),
                                        const Divider(height: 24),
                                        
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey),
                                            const SizedBox(width: 6),
                                            Text(
                                              AppHelpers.formatDate(order.createdAt),
                                              style: const TextStyle(fontSize: 12.5),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                order.shippingAddress,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(color: Colors.grey[600], fontSize: 12.5),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (order.notes.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            'Notes: ${order.notes}',
                                            style: TextStyle(color: Colors.grey[500], fontSize: 11.5, fontStyle: FontStyle.italic),
                                          ),
                                        ],
                                        const Divider(height: 24),

                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'Total Belanja',
                                                  style: TextStyle(fontSize: 11, color: Colors.grey),
                                                ),
                                                Text(
                                                  AppHelpers.formatRupiah(order.totalPrice),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 15,
                                                    color: Theme.of(context).primaryColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            ElevatedButton.icon(
                                              onPressed: isFinished
                                                  ? null
                                                  : () => _showChangeStatusDialog(order.id, order.status),
                                              icon: const Icon(Icons.edit_note, size: 20),
                                              label: const Text('Update Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                                              style: ElevatedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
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
}
