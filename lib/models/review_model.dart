/// Model data untuk penilai/reviewer (pengguna yang memberikan ulasan).
/// Menyimpan informasi profil ringkas berupa id, nama lengkap, dan url avatar.
class ReviewerModel {
  final String id;
  final String fullName;
  final String avatarUrl;

  ReviewerModel({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
  });

  /// Membuat instance [ReviewerModel] dari data JSON.
  factory ReviewerModel.fromJson(Map<String, dynamic> json) {
    return ReviewerModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? 'Pengguna',
      avatarUrl: json['avatar_url'] ?? '',
    );
  }
}

/// Model data utama untuk ulasan/review produk.
/// Menyimpan id ulasan, nilai rating, teks komentar, data penilai [ReviewerModel], dan waktu pembuatan.
class ReviewModel {
  final String id;
  final int rating;
  final String comment;
  final ReviewerModel reviewer;
  final String createdAt;
  final String updatedAt;

  ReviewModel({
    required this.id,
    required this.rating,
    required this.comment,
    required this.reviewer,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Membuat instance [ReviewModel] dari data JSON.
  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final reviewerJson = json['reviewer'] ?? {};
    
    return ReviewModel(
      id: json['id'] ?? '',
      rating: json['rating'] ?? 5,
      comment: json['comment'] ?? '',
      reviewer: ReviewerModel.fromJson(reviewerJson),
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}
