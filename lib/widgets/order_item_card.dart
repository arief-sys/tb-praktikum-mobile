import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/order_model.dart';
import '../utils/helpers.dart';

/// Widget Kartu Baris Item Belanjaan (OrderItemCard) untuk digunakan pada daftar detail belanja pesanan.
class OrderItemCard extends StatelessWidget {
  final OrderItemModel item;                 // Data item produk belanjaan yang akan digambar

  const OrderItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.12), width: 1),
        ),
      ),
      child: Row(
        children: [
          // Gambar Thumbnail Produk dengan Caching Handal (CachedNetworkImage)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: item.productImageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[200],
                child: const Icon(Icons.image, size: 24, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama Produk Belanjaan
                Text(
                  item.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                
                // Deskripsi Produk (ditampilkan miring berwarna abu-abu jika datanya tersedia)
                if (item.productDescription.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.productDescription,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                
                // Baris detail kuantitas beli, harga satuan, dan subtotal nominal
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Teks Kuantitas x Harga Satuan (Contoh: "2 x Rp 20.000")
                    Text(
                      '${item.quantity} x ${AppHelpers.formatRupiah(item.price)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    // Teks Subtotal (Contoh: "Rp 40.000")
                    Text(
                      AppHelpers.formatRupiah(item.subtotal),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
