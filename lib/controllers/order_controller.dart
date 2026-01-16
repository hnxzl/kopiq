import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/order_model.dart';
import '../providers/supabase_provider.dart';
import '../services/notification_service.dart';

class OrderController extends GetxController {
  final SupabaseProvider _provider = SupabaseProvider();
  final _notif = NotificationService();

  var isLoading = false.obs;
  var allOrders = <OrderModel>[].obs;
  var filteredOrders = <OrderModel>[].obs;
  var selectedStatus = Rxn<OrderStatus>();

  @override
  void onInit() {
    super.onInit();
    fetchAllOrders();
  }

  Future<void> fetchAllOrders() async {
    try {
      isLoading.value = true;
      final orders = await _provider.fetchAllOrders();
      allOrders.assignAll(orders);
      _applyFilter();
    } catch (e) {
      debugPrint('Error fetching orders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void filterByStatus(OrderStatus? status) {
    selectedStatus.value = status;
    _applyFilter();
  }

  void _applyFilter() {
    if (selectedStatus.value == null) {
      filteredOrders.assignAll(allOrders);
    } else {
      filteredOrders.assignAll(
        allOrders.where((o) => o.status == selectedStatus.value).toList(),
      );
    }
  }

  Future<bool> updateStatus(String orderId, OrderStatus newStatus) async {
    try {
      isLoading.value = true;
      await _provider.updateOrderStatus(orderId, newStatus);

      final index = allOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        await fetchAllOrders();
      }

      _notif.showSuccess(
        title: 'Berhasil',
        message: 'Status pesanan diperbarui.',
      );

      return true;
    } catch (e) {
      _showError('Gagal mengubah status.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  int getCountByStatus(OrderStatus status) {
    return allOrders.where((o) => o.status == status).length;
  }

  int get pendingCount => getCountByStatus(OrderStatus.pending);

  int get processingCount => getCountByStatus(OrderStatus.processing);

  double get totalRevenue {
    return allOrders
        .where((o) => o.status == OrderStatus.delivered)
        .fold(0.0, (sum, o) => sum + o.totalAmount);
  }

  void _showError(String message) {
    _notif.showError(title: 'Error', message: message);
  }
}
