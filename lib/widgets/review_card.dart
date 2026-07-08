import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/review_model.dart';
import '../utils/helpers.dart';

/// Widget untuk menampilkan ulasan/ulasan produk dari pengguna.
/// Menampilkan informasi penilai (nama dan avatar), tanggal ulasan dibuat,
/// rating bintang, teks ulasan, serta tombol hapus ulasan opsional.
class ReviewCard extends StatelessWidget {
  /// Data ulasan yang akan ditampilkan.
  final ReviewModel review;

  /// Callback opsional yang dipanggil ketika tombol hapus ditekan.
  /// Jika bernilai null, tombol hapus ulasan tidak akan ditampilkan.
  final VoidCallback? onDelete;

  const ReviewCard({
    super.key,
    required this.review,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.withOpacity(0.15), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar Penilai (Menggunakan gambar dari URL atau inisial nama jika URL kosong)
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  backgroundImage: review.reviewer.avatarUrl.isNotEmpty
                      ? NetworkImage(review.reviewer.avatarUrl)
                      : null,
                  child: review.reviewer.avatarUrl.isEmpty
                      ? Text(
                          review.reviewer.fullName.isNotEmpty
                              ? review.reviewer.fullName[0].toUpperCase()
                              : 'U',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                // Informasi Penilai (Nama dan Tanggal Ulasan)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.reviewer.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        AppHelpers.formatDate(review.createdAt),
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                // Indikator Rating Bintang
                RatingBarIndicator(
                  rating: review.rating.toDouble(),
                  itemBuilder: (context, index) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  itemCount: 5,
                  itemSize: 14.0,
                  direction: Axis.horizontal,
                ),
                // Tombol Hapus Ulasan (Hanya muncul jika onDelete tidak null)
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                    onPressed: onDelete,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            // Teks Komentar/Ulasan (Hanya muncul jika komentar tidak kosong)
            if (review.comment.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                review.comment,
                style: const TextStyle(fontSize: 12.5, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
