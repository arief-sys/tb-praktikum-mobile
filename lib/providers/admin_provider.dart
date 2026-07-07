import 'package:flutter/material.dart';
import '../models/dashboard_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class AdminProvider extends ChangeNotifier {
  DashboardStatsModel? _stats;
  List<TopProductModel> _topProducts = [];
  List<OrderModel> _adminOrders = [];
  
  bool _isLoadingStats = false;
  bool _isLoadingTopProducts = false;
  bool _isLoadingOrders = false;
  bool _isLoadingMoreOrders = false;
  bool _isUpdatingStatus = false;

  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMoreOrders = true;
  String? _selectedStatusFilter;

  DashboardStatsModel? get stats => _stats;
  List<TopProductModel> get topProducts => _topProducts;
  List<OrderModel> get adminOrders => _adminOrders;
  
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingTopProducts => _isLoadingTopProducts;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingMoreOrders => _isLoadingMoreOrders;
  bool get isUpdatingStatus => _isUpdatingStatus;
  bool get hasMoreOrders => _hasMoreOrders;
  String? get selectedStatusFilter => _selectedStatusFilter;

  Future<void> fetchStats() async {
    _isLoadingStats = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/dashboard/stats');
      _stats = DashboardStatsModel.fromJson(response['data'] ?? {});
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  Future<void> fetchTopProducts() async {
    _isLoadingTopProducts = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/dashboard/top-products', queryParams: {'limit': '10'});
      final List rawData = response['data'] ?? [];
      _topProducts = rawData.map((json) => TopProductModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingTopProducts = false;
      notifyListeners();
    }
  }

  void selectStatusFilter(String? status) {
    _selectedStatusFilter = status;
    fetchAdminOrders(reset: true);
  }

  Future<void> fetchAdminOrders({bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _adminOrders = [];
      _hasMoreOrders = true;
      _isLoadingOrders = true;
      notifyListeners();
    } else {
      if (!_hasMoreOrders || _isLoadingMoreOrders || _isLoadingOrders) return;
      _isLoadingMoreOrders = true;
      notifyListeners();
    }

    try {
      final Map<String, String> queryParams = {
        'page': _currentPage.toString(),
        'limit': '10',
      };
      
      if (_selectedStatusFilter != null) {
        queryParams['status'] = _selectedStatusFilter!;
      }

      final response = await ApiService.instance.get('/orders/admin/all', queryParams: queryParams);
      final List rawData = response['data'] ?? [];
      final List<OrderModel> fetchedOrders = rawData.map((json) => OrderModel.fromJson(json)).toList();

      final pagination = response['pagination'] ?? {};
      _totalPages = pagination['totalPages'] ?? 1;
      _currentPage = (pagination['page'] ?? _currentPage) + 1;
      
      if (fetchedOrders.isEmpty || _currentPage > _totalPages) {
        _hasMoreOrders = false;
      }
      
      _adminOrders.addAll(fetchedOrders);
    } catch (e) {
      _hasMoreOrders = false;
      rethrow;
    } finally {
      _isLoadingOrders = false;
      _isLoadingMoreOrders = false;
      notifyListeners();
    }
  }

  bool isValidTransition(String currentStatus, String targetStatus) {
    if (currentStatus == targetStatus) return true;
    if (currentStatus == 'delivered' || currentStatus == 'cancelled') return false;

    if (currentStatus == 'pending') {
      return targetStatus == 'processing' || targetStatus == 'cancelled';
    }
    if (currentStatus == 'processing') {
      return targetStatus == 'shipped' || targetStatus == 'cancelled';
    }
    if (currentStatus == 'shipped') {
      return targetStatus == 'delivered';
    }
    return false;
  }

  Future<void> updateOrderStatus(String orderId, String currentStatus, String targetStatus) async {
    if (!isValidTransition(currentStatus, targetStatus)) {
      throw 'Transisi status dari "$currentStatus" ke "$targetStatus" tidak diperbolehkan!';
    }

    _isUpdatingStatus = true;
    notifyListeners();
    try {
      final body = {'status': targetStatus};
      await ApiService.instance.put('/orders/$orderId/status', body: body);
      
      final index = _adminOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        final oldOrder = _adminOrders[index];
        _adminOrders[index] = OrderModel(
          id: oldOrder.id,
          userId: oldOrder.userId,
          status: targetStatus,
          shippingAddress: oldOrder.shippingAddress,
          notes: oldOrder.notes,
          totalPrice: oldOrder.totalPrice,
          createdAt: oldOrder.createdAt,
          updatedAt: DateTime.now().toIso8601String(),
          items: oldOrder.items,
        );
      }
      
      fetchStats();
    } catch (e) {
      rethrow;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }
}
