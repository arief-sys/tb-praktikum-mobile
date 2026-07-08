import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../utils/helpers.dart';
import '../providers/cart_provider.dart';
import '../screens/customer/product_detail_screen.dart';

/// Widget untuk menampilkan kartu informasi produk secara ringkas.
/// Menampilkan gambar produk, label sisa stok, rating, kategori, nama, harga,
/// serta tombol cepat untuk menambahkan produk langsung ke keranjang.
class ProductCard extends StatelessWidget {
  /// Data produk yang akan ditampilkan.
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  /// Fungsi untuk menambahkan produk langsung ke keranjang belanja sebanyak 1 item.
  /// Menampilkan snackbar pemberitahuan sukses atau error.
  Future<void> _instantAddToCart(BuildContext context) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    try {
      await cartProvider.addToCart(product.id, quantity: 1);
      if (context.mounted) {
        AppHelpers.showSnackBar(context, '${product.name} ditambahkan ke keranjang!');
      }
    } catch (e) {
      if (context.mounted) {
        AppHelpers.showSnackBar(context, e.toString(), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      // Navigasi ke halaman detail produk saat kartu ditekan
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(productId: product.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.withOpacity(0.06),
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian Atas: Gambar + Label Stok/Habis + Tombol Cepat Tambah Keranjang
            Expanded(
              child: Stack(
                children: [
                  // Gambar Produk dengan cache network image dan efek shimmer saat loading
                  Hero(
                    tag: 'product-img-${product.id}',
                    child: CachedNetworkImage(
                      imageUrl: product.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                        highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
                        child: Container(color: Colors.white),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: isDark ? const Color(0xFF334155) : Colors.grey[100],
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: isDark ? Colors.grey[600] : Colors.grey[400],
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  
                  // Efek gradasi gelap tipis di bagian bawah/atas gambar untuk meningkatkan kontras teks/ikon
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.02),
                            Colors.black.withOpacity(0.15),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Label jika stok produk habis
                  if (product.stock == 0)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'HABIS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    )
                  // Label peringatan jika stok produk menipis (sisa <= 5)
                  else if (product.stock <= 5)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.amber[700],
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          'Sisa ${product.stock}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  // Tombol cepat tambahkan ke keranjang (hanya tampil jika stok masih ada)
                  if (product.stock > 0)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Material(
                          color: theme.primaryColor.withOpacity(0.9),
                          child: InkWell(
                            onTap: () => _instantAddToCart(context),
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.add_shopping_cart,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Bagian Bawah: Informasi Detail Produk (Kategori, Nama, Harga, Rating)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Label Kategori Produk
                  Text(
                    product.category?.name.toUpperCase() ?? 'UMUM',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.blue[300] : theme.primaryColor.withOpacity(0.8),
                      letterSpacing: 0.6,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  // Nama Produk
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.1,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  
                  // Harga Produk dalam format Rupiah
                  Text(
                    AppHelpers.formatRupiah(product.price),
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.blue[300] : theme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  
                  // Rata-rata Rating Bintang dan Total Ulasan
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Colors.amber,
                        size: 15,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        product.averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${product.totalReviews})',
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.grey[400] : Colors.grey[500],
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
  }
}
