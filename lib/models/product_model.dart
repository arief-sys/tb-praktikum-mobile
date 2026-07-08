import 'category_model.dart';

/// Model data utama untuk produk e-commerce.
/// Menyimpan data lengkap produk seperti id, nama, slug, deskripsi, harga, stok,
/// kategori terkait, rating ulasan, dan informasi waktu pembuatan/pembaruan.
class ProductModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final double price;
  final int stock;
  final String categoryId;
  final String imageUrl;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final CategoryModel? category; // Model kategori opsional yang melekat pada produk
  final double averageRating; // Rata-rata rating bintang dari ulasan produk
  final int totalReviews; // Total jumlah ulasan yang diterima produk

  ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    required this.stock,
    required this.categoryId,
    required this.imageUrl,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    required this.averageRating,
    required this.totalReviews,
  });

  /// Membuat instance [ProductModel] dari data JSON (Map).
  /// Menangani parsing tipe data numerik (double/int) dari API secara aman.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    CategoryModel? cat;
    if (json['categories'] != null) {
      cat = CategoryModel.fromJson(json['categories']);
    }

    double pr = 0.0;
    if (json['price'] != null) {
      pr = double.tryParse(json['price'].toString()) ?? 0.0;
    }

    double rating = 0.0;
    if (json['average_rating'] != null) {
      rating = double.tryParse(json['average_rating'].toString()) ?? 0.0;
    }

    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      price: pr,
      stock: json['stock'] ?? 0,
      categoryId: json['category_id'] ?? '',
      imageUrl: json['image_url'] ?? '',
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      category: cat,
      averageRating: rating,
      totalReviews: json['total_reviews'] ?? 0,
    );
  }

  /// Mengonversi instance [ProductModel] ke dalam format Map JSON untuk payload API.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'price': price,
      'stock': stock,
      'category_id': categoryId,
      'image_url': imageUrl,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'categories': category?.toJson(),
      'average_rating': averageRating,
      'total_reviews': totalReviews,
    };
  }
}
