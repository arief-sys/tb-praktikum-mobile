import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../utils/helpers.dart';
import '../../widgets/status_badge.dart';
import 'order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _selectedStatus; // null means 'Semua'

  final List<Map<String, String?>> _statusTabs = [
    {'label': 'Semua', 'value': null},
    {'label': 'Menunggu', 'value': 'pending'},
    {'label': 'Diproses', 'value': 'processing'},
    {'label': 'Dikirim', 'value': 'shipped'},
    {'label': 'Selesai', 'value': 'delivered'},
    {'label': 'Batal', 'value': 'cancelled'},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).fetchOrders(reset: true);
    });
  }

  void _onScroll() {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      orderProvider.fetchOrders();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Get progress percentage for stepper line
  double _getProgressValue(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0.25;
      case 'processing':
        return 0.50;
      case 'shipped':
        return 0.75;
      case 'delivered':
        return 1.0;
      case 'cancelled':
      default:
        return 0.0;
    }
  }

  // Get status color
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          // Filter list locally based on selected tab status
          final filteredOrders = _selectedStatus == null
              ? provider.orders
              : provider.orders.where((o) => o.status.toLowerCase() == _selectedStatus).toList();

          return Column(
            children: [
              // Tab Horizontal Filters
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _statusTabs.length,
                  itemBuilder: (context, index) {
                    final tab = _statusTabs[index];
                    final isSelected = _selectedStatus == tab['value'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(tab['label']!),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedStatus = tab['value'];
                            });
                          }
                        },
                        selectedColor: isDark ? themeColor(context) : primaryColor,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.15),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Orders List
              Expanded(
                child: provider.isLoadingOrders && provider.orders.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : filteredOrders.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(28),
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    'Tidak Ada Pesanan',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tidak ditemukan pesanan dengan kriteria status ini.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 13, color: Colors.grey[500], height: 1.45),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => provider.fetchOrders(reset: true),
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 110), // Bottom padding to prevent cover by floating nav
                              itemCount: filteredOrders.length + (provider.hasMore && _selectedStatus == null ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == filteredOrders.length) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(vertical: 16.0),
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      ),
                                    ),
                                  );
                                }
                                
                                final order = filteredOrders[index];
                                final progress = _getProgressValue(order.status);
                                final progressColor = _getStatusColor(order.status);
                                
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
                                      color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () {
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
                                          // Top row: ID and Status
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
                                          
                                          // Mini Progress Bar inside the card (very unique!)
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

                                          _buildItemsPreview(context, provider, order, isDark),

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

  Widget _buildItemsPreview(BuildContext context, OrderProvider provider, OrderModel order, bool isDark) {
    final items = provider.getOrderItems(order.id);
    final isLoading = provider.isOrderItemsLoading(order.id);

    if (items == null && !isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.fetchItemsForOrder(order.id);
      });
    }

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
                  Text(
                    '${firstItem.productName} (${firstItem.quantity}x)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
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
