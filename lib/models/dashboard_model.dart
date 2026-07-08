/// Model data untuk menampung jumlah transaksi pesanan berdasarkan statusnya masing-masing.
class OrdersByStatus {
  final int pending;
  final int processing;
  final int shipped;
  final int delivered;
  final int cancelled;

  OrdersByStatus({
    required this.pending,
    required this.processing,
    required this.shipped,
    required this.delivered,
    required this.cancelled,
  });

  /// Membuat instance [OrdersByStatus] dari data JSON.
  factory OrdersByStatus.fromJson(Map<String, dynamic> json) {
    return OrdersByStatus(
      pending: json['pending'] ?? 0,
      processing: json['processing'] ?? 0,
      shipped: json['shipped'] ?? 0,
      delivered: json['delivered'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
    );
  }
}

/// Model data utama untuk ringkasan statistik pada dashboard (khusus admin).
/// Menampilkan statistik total produk, pesanan, pengguna, pendapatan kotor,
/// dan pembagian status pesanan saat ini.
class DashboardStatsModel {
  final int totalProducts;
  final int totalOrders;
  final int totalUsers;
  final double totalRevenue;
  final OrdersByStatus ordersByStatus;

  DashboardStatsModel({
    required this.totalProducts,
    required this.totalOrders,
    required this.totalUsers,
    required this.totalRevenue,
    required this.ordersByStatus,
  });

  /// Membuat instance [DashboardStatsModel] dari data JSON.
  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    double rev = 0.0;
    if (json['total_revenue'] != null) {
      rev = double.tryParse(json['total_revenue'].toString()) ?? 0.0;
    }
    
    return DashboardStatsModel(
      totalProducts: json['total_products'] ?? 0,
      totalOrders: json['total_orders'] ?? 0,
      totalUsers: json['total_users'] ?? 0,
      totalRevenue: rev,
      ordersByStatus: OrdersByStatus.fromJson(json['orders_by_status'] ?? {}),
    );
  }
}

/// Model data untuk menampilkan produk terlaris (paling banyak diminati).
/// Menyimpan informasi jumlah produk terjual dan total pendapatan dari produk tersebut.
class TopProductModel {
  final String productId;
  final String productName;
  final String imageUrl;
  final int totalSold;
  final double totalRevenue;

  TopProductModel({
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.totalSold,
    required this.totalRevenue,
  });

  /// Membuat instance [TopProductModel] dari data JSON.
  factory TopProductModel.fromJson(Map<String, dynamic> json) {
    double rev = 0.0;
    if (json['total_revenue'] != null) {
      rev = double.tryParse(json['total_revenue'].toString()) ?? 0.0;
    }

    return TopProductModel(
      productId: json['product_id'] ?? '',
      productName: json['product_name'] ?? '',
      imageUrl: json['image_url'] ?? '',
      totalSold: json['total_sold'] ?? 0,
      totalRevenue: rev,
    );
  }
}
