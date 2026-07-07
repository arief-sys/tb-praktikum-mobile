import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  OrderModel? _selectedOrder;
  
  bool _isLoadingOrders = false;
  bool _isLoadingMore = false;
  bool _isLoadingDetail = false;
  bool _isPlacingOrder = false;

  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;

  // Cache maps for order items and loading state
  final Map<String, List<OrderItemModel>> _orderItemsMap = {};
  final Map<String, bool> _loadingItemsMap = {};

  List<OrderModel> get orders => _orders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isPlacingOrder => _isPlacingOrder;
  bool get hasMore => _hasMore;

  List<OrderItemModel>? getOrderItems(String orderId) => _orderItemsMap[orderId];
  bool isOrderItemsLoading(String orderId) => _loadingItemsMap[orderId] ?? false;

  Future<void> fetchOrders({bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _orders = [];
      _hasMore = true;
      _isLoadingOrders = true;
      notifyListeners();
    } else {
      if (!_hasMore || _isLoadingMore || _isLoadingOrders) return;
      _isLoadingMore = true;
      notifyListeners();
    }

    try {
      final queryParams = {
        'page': _currentPage.toString(),
        'limit': '10',
      };

      final response = await ApiService.instance.get('/orders', queryParams: queryParams);
      final List rawData = response['data'] ?? [];
      final List<OrderModel> fetchedOrders = rawData.map((json) => OrderModel.fromJson(json)).toList();
      
      final pagination = response['pagination'] ?? {};
      _totalPages = pagination['totalPages'] ?? 1;
      _currentPage = (pagination['page'] ?? _currentPage) + 1;
      
      if (fetchedOrders.isEmpty || _currentPage > _totalPages) {
        _hasMore = false;
      }
      
      _orders.addAll(fetchedOrders);
    } catch (e) {
      _hasMore = false;
      rethrow;
    } finally {
      _isLoadingOrders = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Lazy-load items for a specific order card
  Future<void> fetchItemsForOrder(String orderId) async {
    if (_orderItemsMap.containsKey(orderId) || (_loadingItemsMap[orderId] ?? false)) {
      return;
    }
    
    _loadingItemsMap[orderId] = true;
    notifyListeners();
    
    try {
      final response = await ApiService.instance.get('/orders/$orderId');
      final order = OrderModel.fromJson(response['data'] ?? {});
      
      final enrichedItems = <OrderItemModel>[];
      for (var item in order.items) {
        if (item.productId.isNotEmpty && item.productDescription.isEmpty) {
          try {
            final prodRes = await ApiService.instance.get('/products/${item.productId}');
            final prodData = prodRes['data'] ?? {};
            enrichedItems.add(item.copyWith(
              productImageUrl: prodData['image_url'] ?? '',
              productDescription: prodData['description'] ?? '',
            ));
          } catch (_) {
            enrichedItems.add(item);
          }
        } else {
          enrichedItems.add(item);
        }
      }
      
      _orderItemsMap[orderId] = enrichedItems;
    } catch (_) {
      _orderItemsMap[orderId] = [];
    } finally {
      _loadingItemsMap[orderId] = false;
      notifyListeners();
    }
  }

  Future<void> fetchOrderDetail(String orderId) async {
    _isLoadingDetail = true;
    _selectedOrder = null;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/orders/$orderId');
      final order = OrderModel.fromJson(response['data'] ?? {});
      
      List<OrderItemModel> items = _orderItemsMap[orderId] ?? [];
      if (items.isEmpty) {
        final enrichedItems = <OrderItemModel>[];
        for (var item in order.items) {
          if (item.productId.isNotEmpty && item.productDescription.isEmpty) {
            try {
              final prodRes = await ApiService.instance.get('/products/${item.productId}');
              final prodData = prodRes['data'] ?? {};
              enrichedItems.add(item.copyWith(
                productImageUrl: prodData['image_url'] ?? '',
                productDescription: prodData['description'] ?? '',
              ));
            } catch (_) {
              enrichedItems.add(item);
            }
          } else {
            enrichedItems.add(item);
          }
        }
        items = enrichedItems;
        _orderItemsMap[orderId] = items;
      }
      
      _selectedOrder = OrderModel(
        id: order.id,
        userId: order.userId,
        status: order.status,
        shippingAddress: order.shippingAddress,
        notes: order.notes,
        totalPrice: order.totalPrice,
        createdAt: order.createdAt,
        updatedAt: order.updatedAt,
        items: items,
      );
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<String> placeOrder({required String address, String? notes}) async {
    _isPlacingOrder = true;
    notifyListeners();
    try {
      final body = {
        'shipping_address': address,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      final response = await ApiService.instance.post('/orders', body: body);
      final orderData = response['data'] ?? {};
      final order = orderData['order'] ?? orderData;
      final orderId = order['id'] ?? '';
      
      fetchOrders(reset: true);
      
      return orderId;
    } catch (e) {
      rethrow;
    } finally {
      _isPlacingOrder = false;
      notifyListeners();
    }
  }
}
