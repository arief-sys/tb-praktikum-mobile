import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import 'success_screen.dart';

/// Layar Checkout untuk mengisi data pengiriman dan menyelesaikan pesanan.
/// Menampilkan ringkasan pesanan, total harga, form alamat pengiriman, dan catatan tambahan.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Memproses pembuatan pesanan baru.
  /// Melakukan konfirmasi via dialog, memanggil OrderProvider.placeOrder,
  /// mengosongkan keranjang di state, dan mengarahkan ke halaman sukses jika berhasil.
  Future<void> _submitCheckout() async {
    if (!_formKey.currentState!.validate()) return;

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    final confirm = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Konfirmasi Pesanan',
      content: 'Apakah Anda yakin semua informasi pengiriman sudah benar?',
    );

    if (!confirm) return;

    try {
      final orderId = await orderProvider.placeOrder(
        address: _addressController.text.trim(),
        notes: _notesController.text.trim(),
      );
      
      await cartProvider.fetchCart();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => SuccessScreen(orderId: orderId)),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      AppHelpers.showSnackBar(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: cartProvider.cart == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header section
                          const Text(
                            'Ringkasan Pesanan',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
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
                                children: [
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: cartProvider.items.length,
                                    itemBuilder: (context, index) {
                                      final item = cartProvider.items[index];
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${item.productName} (x${item.quantity})',
                                                style: const TextStyle(fontSize: 13.5, height: 1.3),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              AppHelpers.formatRupiah(item.subtotal),
                                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  const Divider(height: 24),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Grand Total',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      Text(
                                        AppHelpers.formatRupiah(cartProvider.grandTotal),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 18,
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Shipping Section
                          const Text(
                            'Informasi Pengiriman',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
                              ),
                            ),
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _addressController,
                                  maxLines: 3,
                                  keyboardType: TextInputType.streetAddress,
                                  decoration: InputDecoration(
                                    labelText: 'Alamat Pengiriman',
                                    hintText: 'Tulis nama jalan, nomor rumah, RT/RW, kecamatan, kota, kode pos...',
                                    alignLabelWithHint: true,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                    prefixIcon: const Padding(
                                      padding: EdgeInsets.only(bottom: 40),
                                      child: Icon(Icons.location_on_outlined),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Alamat pengiriman wajib diisi';
                                    }
                                    if (value.trim().length < 10) {
                                      return 'Alamat pengiriman minimal 10 karakter';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                TextFormField(
                                  controller: _notesController,
                                  maxLines: 2,
                                  decoration: InputDecoration(
                                    labelText: 'Catatan tambahan (Opsional)',
                                    hintText: 'Tulis instruksi khusus (contoh: titipkan tetangga...)',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                    prefixIcon: const Icon(Icons.edit_note_outlined),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom panel
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 16,
                          offset: const Offset(0, -4),
                        )
                      ],
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: CustomButton(
                      text: 'Konfirmasi & Buat Pesanan',
                      onPressed: _submitCheckout,
                      isLoading: Provider.of<OrderProvider>(context).isPlacingOrder,
                      height: 52,
                      borderRadius: 16,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
