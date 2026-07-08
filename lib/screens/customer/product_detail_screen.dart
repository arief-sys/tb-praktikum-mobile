import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/review_card.dart';
import '../../widgets/custom_button.dart';

/// Layar Detail Produk untuk menampilkan informasi terperinci produk,
/// ulasan pelanggan, opsi tambah ulasan baru, dan tombol aksi "Masukkan ke Keranjang".
class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _commentController = TextEditingController();
  // Rating bawaan saat pengguna ingin menulis ulasan baru
  int _userRating = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mengambil data detail produk berdasarkan ID saat layar pertama kali dibuka
      Provider.of<ProductProvider>(context, listen: false).fetchProductDetail(widget.productId);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  /// Memproses pengiriman ulasan produk baru oleh pelanggan terautentikasi.
  Future<void> _submitReview() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    
    if (_commentController.text.trim().isEmpty) {
      AppHelpers.showSnackBar(context, 'Komentar ulasan tidak boleh kosong', isError: true);
      return;
    }

    try {
      await productProvider.submitReview(
        productId: widget.productId,
        rating: _userRating,
        comment: _commentController.text.trim(),
      );
      if (!mounted) return;
      _commentController.clear();
      setState(() {
        _userRating = 5;
      });
      AppHelpers.showSnackBar(context, 'Ulasan berhasil ditambahkan!');
    } catch (e) {
      if (!mounted) return;
      AppHelpers.showSnackBar(context, e.toString(), isError: true);
    }
  }

  /// Menambahkan produk yang sedang dilihat ke keranjang belanja pelanggan.
  Future<void> _addToCart() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final product = productProvider.selectedProduct;
    if (product == null) return;

    if (product.stock <= 0) {
      AppHelpers.showSnackBar(context, 'Stok produk habis!', isError: true);
      return;
    }

    try {
      await cartProvider.addToCart(product.id, quantity: 1);
      if (!mounted) return;
      AppHelpers.showSnackBar(context, 'Produk berhasil ditambahkan ke keranjang!');
    } catch (e) {
      if (!mounted) return;
      AppHelpers.showSnackBar(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.currentUser?.id;
    final isDark = authProvider.isDarkMode;
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingDetail) {
            return const Center(child: CircularProgressIndicator());
          }

          final product = provider.selectedProduct;
          if (product == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Detail Produk')),
              body: const Center(child: Text('Gagal memuat detail produk.')),
            );
          }

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // App bar image flexible background
                  SliverAppBar(
                    expandedHeight: 350,
                    pinned: true,
                    backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                    iconTheme: IconThemeData(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Hero(
                        tag: 'product-img-${product.id}',
                        child: Stack(
                          children: [
                            CachedNetworkImage(
                              imageUrl: product.imageUrl,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => Container(
                                color: isDark ? const Color(0xFF334155) : Colors.grey[200],
                                child: const Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
                              ),
                            ),
                            // Gradient shadow on top and bottom of image
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.35),
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.2),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Product Details Card
                  SliverToBoxAdapter(
                    child: Container(
                      transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 120),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : Colors.white,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category and Stock Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  product.category?.name.toUpperCase() ?? 'KATEGORI',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: primary,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: product.stock > 0 ? Colors.green.withOpacity(0.08) : Colors.red.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  product.stock > 0 ? 'Tersedia: ${product.stock} Unit' : 'Stok Habis',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: product.stock > 0 ? Colors.green : Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Product Name
                          Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Price & Ratings Summary Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppHelpers.formatRupiah(product.price),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: primary,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 24),
                                  const SizedBox(width: 4),
                                  Text(
                                    product.averageRating.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '(${product.totalReviews} Ulasan)',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 36),
                          
                          // Description
                          const Text(
                            'Deskripsi Produk',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            product.description.isEmpty ? 'Tidak ada deskripsi produk.' : product.description,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: isDark ? Colors.grey[400] : Colors.grey[700],
                            ),
                          ),
                          const Divider(height: 36),

                          // Reviews list Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Ulasan Pelanggan',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${provider.productReviews.length} Ulasan',
                                style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          if (provider.productReviews.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 24.0),
                                child: Text(
                                  'Belum ada ulasan untuk produk ini',
                                  style: TextStyle(color: Colors.grey[500], fontSize: 13, fontStyle: FontStyle.italic),
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: provider.productReviews.length,
                              itemBuilder: (context, index) {
                                final r = provider.productReviews[index];
                                final isOwnReview = currentUserId != null && r.reviewer.id == currentUserId;
                                return ReviewCard(
                                  review: r,
                                  onDelete: isOwnReview
                                      ? () async {
                                          final confirm = await AppHelpers.showConfirmationDialog(
                                            context,
                                            title: 'Hapus Ulasan',
                                            content: 'Apakah Anda yakin ingin menghapus ulasan Anda?',
                                            confirmColor: Colors.redAccent,
                                          );
                                          if (confirm) {
                                            try {
                                              await provider.deleteReview(r.id, product.id);
                                              if (context.mounted) AppHelpers.showSnackBar(context, 'Ulasan berhasil dihapus.');
                                            } catch (e) {
                                              if (context.mounted) AppHelpers.showSnackBar(context, e.toString(), isError: true);
                                            }
                                          }
                                        }
                                      : null,
                                );
                              },
                            ),
                          const Divider(height: 36),

                          // Write Review Section
                          if (authProvider.isAuthenticated) ...[
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : Colors.grey[50],
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Berikan Ulasan Anda',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  RatingBar.builder(
                                    initialRating: 5,
                                    minRating: 1,
                                    direction: Axis.horizontal,
                                    allowHalfRating: false,
                                    itemCount: 5,
                                    itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                                    itemBuilder: (context, _) => const Icon(
                                      Icons.star_rounded,
                                      color: Colors.amber,
                                    ),
                                    onRatingUpdate: (rating) {
                                      setState(() {
                                        _userRating = rating.toInt();
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: _commentController,
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      hintText: 'Tulis tanggapan atau pengalaman Anda menggunakan produk ini...',
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                      fillColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                                      filled: true,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  CustomButton(
                                    text: 'Kirim Ulasan',
                                    onPressed: _submitReview,
                                    isLoading: provider.isSubmittingReview,
                                    height: 44,
                                    borderRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                ],
              ),
              
              // Bottom Buy panel
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      )
                    ],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: product.stock > 0 ? 'Masukkan ke Keranjang' : 'Stok Kosong',
                          onPressed: product.stock > 0 ? _addToCart : () {},
                          color: product.stock > 0 ? primary : Colors.grey[400],
                          isLoading: Provider.of<CartProvider>(context).isActionLoading,
                          height: 52,
                          borderRadius: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
