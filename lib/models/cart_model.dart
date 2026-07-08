/// Model data untuk item produk yang dimasukkan ke dalam keranjang belanja.
class CartItemModel {
  final String id;
  final String cartId;
  final String productId;
  final int quantity;
  final String createdAt;
  
  // Informasi detail produk yang digabungkan dari tabel produk
  final String productName;
  final double productPrice;
  final String productImageUrl;
  final int productStock;

  CartItemModel({
    required this.id,
    required this.cartId,
    required this.productId,
    required this.quantity,
    required this.createdAt,
    required this.productName,
    required this.productPrice,
    required this.productImageUrl,
    required this.productStock,
  });

  /// Membuat instance [CartItemModel] dari data JSON (Map).
  /// Mengatasi perbedaan struktur database API (seperti key `product` atau `products`).
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final productsJson = json['product'] ?? json['products'] ?? {};
    double price = 0.0;
    if (productsJson['price'] != null) {
      price = double.tryParse(productsJson['price'].toString()) ?? 0.0;
    }
    
    return CartItemModel(
      id: json['id'] ?? '',
      cartId: json['cart_id'] ?? '',
      productId: json['product_id'] ?? productsJson['id'] ?? '',
      quantity: json['quantity'] ?? 0,
      createdAt: json['created_at'] ?? '',
      productName: productsJson['name'] ?? '',
      productPrice: price,
      productImageUrl: productsJson['image_url'] ?? '',
      productStock: productsJson['stock'] ?? 0,
    );
  }

  /// Menghitung total harga belanjaan untuk item ini (harga produk dikalikan kuantitas).
  double get subtotal => productPrice * quantity;
}

/// Model data utama untuk menampung seluruh keranjang belanja pengguna.
class CartModel {
  final String cartId;
  final List<CartItemModel> items;
  final int totalItems;
  final double grandTotal;

  CartModel({
    required this.cartId,
    required this.items,
    required this.totalItems,
    required this.grandTotal,
  });

  /// Membuat instance [CartModel] dari data JSON.
  /// Memetakan daftar item JSON menjadi list objek [CartItemModel].
  factory CartModel.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List?)
            ?.map((item) => CartItemModel.fromJson(item))
            .toList() ??
        [];
    
    double total = 0.0;
    if (json['grand_total'] != null) {
      total = double.tryParse(json['grand_total'].toString()) ?? 0.0;
    }

    return CartModel(
      cartId: json['cart_id'] ?? '',
      items: itemsList,
      totalItems: json['total_items'] ?? 0,
      grandTotal: total,
    );
  }
}
