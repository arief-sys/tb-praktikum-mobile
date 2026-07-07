class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  final int quantity;
  final double price;
  final String productName;
  final String productImageUrl;
  final String productDescription;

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

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    double itemPrice = 0.0;
    if (json['price'] != null) {
      itemPrice = double.tryParse(json['price'].toString()) ?? 0.0;
    }
    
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

  double get subtotal => price * quantity;
}

class OrderModel {
  final String id;
  final String userId;
  final String status;
  final String shippingAddress;
  final String notes;
  final double totalPrice;
  final String createdAt;
  final String updatedAt;
  final List<OrderItemModel> items;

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

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    double total = 0.0;
    final totalVal = json['total_amount'] ?? json['total_price'];
    if (totalVal != null) {
      total = double.tryParse(totalVal.toString()) ?? 0.0;
    }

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

  String get shortId {
    if (id.length >= 8) {
      return id.substring(0, 8).toUpperCase();
    }
    return id.toUpperCase();
  }
}
