/// Model data untuk kategori produk (misal: Elektronik, Pakaian, Makanan).
class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String imageUrl;
  final String createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.imageUrl,
    required this.createdAt,
  });

  /// Membuat instance [CategoryModel] dari data JSON (Map).
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  /// Mengonversi instance [CategoryModel] ke dalam format Map JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'image_url': imageUrl,
      'created_at': createdAt,
    };
  }
}
