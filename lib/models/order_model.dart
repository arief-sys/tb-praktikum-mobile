/// Model data untuk item produk individu di dalam suatu pesanan (order).
class OrderItemModel {
  final String id;                  // ID unik item order
  final String orderId;             // ID pesanan yang terasosiasi
  final String productId;           // ID produk
  final int quantity;               // Jumlah produk yang dipesan
  final double price;               // Harga satuan produk pada saat dipesan
  final String productName;         // Nama produk
  final String productImageUrl;     // URL gambar produk
  final String productDescription;  // Deskripsi produk

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.price,
    required this.productName,
    required this.productImageUrl,
    this.productDescription = '',
  });

  /// Mengonversi format JSON dari API menjadi objek OrderItemModel.
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    double itemPrice = 0.0;
    if (json['price'] != null) {
      itemPrice = double.tryParse(json['price'].toString()) ?? 0.0;
    }
    
    // Mendukung pembacaan detail produk baik dari 'product' atau 'products' bersarang
    final productsJson = json['product'] ?? json['products'] ?? {};
    
    return OrderItemModel(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      productId: json['product_id'] ?? productsJson['id'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: itemPrice,
      productName: json['product_name'] ?? productsJson['name'] ?? '',
      productImageUrl: json['product_image_url'] ?? productsJson['image_url'] ?? '',
      productDescription: json['product_description'] ?? productsJson['description'] ?? '',
    );
  }

  /// Membuat salinan objek baru dengan perubahan beberapa nilai atribut (untuk lazy load deskripsi produk).
  OrderItemModel copyWith({
    String? productImageUrl,
    String? productDescription,
  }) {
    return OrderItemModel(
      id: id,
      orderId: orderId,
      productId: productId,
      quantity: quantity,
      price: price,
      productName: productName,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      productDescription: productDescription ?? this.productDescription,
    );
  }

  /// Menghitung subtotal harga untuk item pesanan ini (harga * kuantitas).
  double get subtotal => price * quantity;
}

/// Model data utama untuk menampung satu transaksi pesanan (order).
class OrderModel {
  final String id;                  // ID unik pesanan (UUID)
  final String userId;              // ID pengguna yang melakukan pemesanan
  final String status;              // Status pesanan saat ini (pending, processing, shipped, delivered, cancelled)
  final String shippingAddress;     // Alamat pengiriman barang
  final String notes;               // Catatan tambahan dari pembeli
  final double totalPrice;          // Total harga pembayaran seluruh barang
  final String createdAt;           // Tanggal transaksi dibuat
  final String updatedAt;           // Tanggal transaksi diperbarui terakhir kali
  final List<OrderItemModel> items; // Daftar item produk yang dibeli dalam pesanan ini

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.shippingAddress,
    required this.notes,
    required this.totalPrice,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });

  /// Mengonversi format JSON dari API menjadi objek OrderModel.
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    double total = 0.0;
    // Mendukung pemetaan total belanja baik dari field 'total_amount' atau 'total_price'
    final totalVal = json['total_amount'] ?? json['total_price'];
    if (totalVal != null) {
      total = double.tryParse(totalVal.toString()) ?? 0.0;
    }

    // Mendukung parsing list item belanja baik dari key 'order_items' maupun 'items'
    final itemsList = ((json['order_items'] ?? json['items']) as List?)
            ?.map((item) => OrderItemModel.fromJson(item))
            .toList() ??
        [];

    return OrderModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      status: json['status'] ?? 'pending',
      shippingAddress: json['shipping_address'] ?? '',
      notes: json['notes'] ?? '',
      totalPrice: total,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      items: itemsList,
    );
  }

  /// Menghasilkan 8 karakter pertama dari ID transaksi untuk tampilan yang lebih bersih di layar.
  String get shortId {
    if (id.length >= 8) {
      return id.substring(0, 8).toUpperCase();
    }
    return id.toUpperCase();
  }
}
