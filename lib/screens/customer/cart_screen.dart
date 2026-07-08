import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/cart_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import 'checkout_screen.dart';
import 'main_layout.dart';

/// Layar Keranjang Belanja untuk menampilkan daftar item belanjaan pelanggan.
/// Pelanggan dapat mengubah jumlah kuantitas produk, menghapus item, mengosongkan keranjang,
/// dan melanjutkan proses ke layar Checkout.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mengambil data keranjang belanja saat layar pertama kali dibuka
      Provider.of<CartProvider>(context, listen: false).fetchCart();
    });
  }

  /// Memperbarui jumlah kuantitas item dalam keranjang belanja.
  Future<void> _updateQty(String id, int currentQty, int delta) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final targetQty = currentQty + delta;
    try {
      await cartProvider.updateQuantity(id, targetQty);
    } catch (e) {
      if (mounted) AppHelpers.showSnackBar(context, e.toString(), isError: true);
    }
  }

  /// Menghapus item tertentu dari keranjang belanja setelah konfirmasi pengguna.
  Future<void> _deleteItem(String id) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final confirm = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Hapus Item',
      content: 'Apakah Anda yakin ingin menghapus produk ini dari keranjang?',
      confirmColor: Colors.redAccent,
    );
    if (confirm) {
      try {
        await cartProvider.deleteItem(id);
        if (mounted) AppHelpers.showSnackBar(context, 'Item berhasil dihapus.');
      } catch (e) {
        if (mounted) AppHelpers.showSnackBar(context, e.toString(), isError: true);
      }
    }
  }

  /// Mengosongkan seluruh isi keranjang belanja setelah konfirmasi pengguna.
  Future<void> _clearCart() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final confirm = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Kosongkan Keranjang',
      content: 'Apakah Anda yakin ingin menghapus semua produk dari keranjang?',
      confirmColor: Colors.redAccent,
    );
    if (confirm) {
      try {
        await cartProvider.clearCart();
        if (mounted) AppHelpers.showSnackBar(context, 'Keranjang berhasil dikosongkan.');
      } catch (e) {
        if (mounted) AppHelpers.showSnackBar(context, e.toString(), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Consumer<CartProvider>(
            builder: (context, provider, _) {
              if (provider.items.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                tooltip: 'Kosongkan Keranjang',
                onPressed: _clearCart,
              );
            },
          )
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.cart == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shopping_cart_outlined,
                        size: 80,
                        color: isDark ? Colors.grey[600] : Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Keranjang Belanja Kosong',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Silakan telusuri katalog produk kami dan tambahkan barang yang Anda sukai.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[500], fontSize: 13, height: 1.45),
                    ),
                    const SizedBox(height: 32),
                    CustomButton(
                      text: 'Mulai Belanja',
                      width: 180,
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const MainLayout(initialTab: 0)),
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          return Stack(
            children: [
              ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 260),
                itemCount: provider.items.length,
                itemBuilder: (context, index) {
                  final item = provider.items[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                      border: Border.all(
                        color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: item.productImageUrl,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.image, size: 36, color: Colors.grey),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.productName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                                      onPressed: () => _deleteItem(item.id),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AppHelpers.formatRupiah(item.productPrice),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Quantity Selector controls
                                    Container(
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF0F172A) : Colors.grey[100],
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove, size: 14),
                                            onPressed: () => _updateQty(item.id, item.quantity, -1),
                                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                            padding: EdgeInsets.zero,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 10),
                                            child: Text(
                                              item.quantity.toString(),
                                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add, size: 14),
                                            onPressed: () => _updateQty(item.id, item.quantity, 1),
                                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                            padding: EdgeInsets.zero,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      AppHelpers.formatRupiah(item.subtotal),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: theme.primaryColor,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Bottom Summary details (Floating Card)
              Positioned(
                bottom: 100,
                left: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      )
                    ],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Grand Total:',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
                          ),
                          Text(
                            AppHelpers.formatRupiah(provider.grandTotal),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: theme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'Lanjut ke Pembayaran',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const CheckoutScreen()),
                          );
                        },
                        height: 52,
                        borderRadius: 16,
                      ),
                    ],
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
