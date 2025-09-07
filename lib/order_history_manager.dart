import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class OrderHistoryManager {
  static final OrderHistoryManager _instance = OrderHistoryManager._internal();
  factory OrderHistoryManager() => _instance;
  OrderHistoryManager._internal();

  static const String _orderHistoryKey = 'order_history';

  // Get all order history
  Future<List<Map<String, dynamic>>> getOrderHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final orderHistoryJson = prefs.getStringList(_orderHistoryKey) ?? [];
      
      return orderHistoryJson.map((orderJson) {
        return Map<String, dynamic>.from(json.decode(orderJson));
      }).toList();
    } catch (e) {
      print('Error loading order history: $e');
      return [];
    }
  }

  // Add a new order to history
  Future<void> addOrderToHistory(List<Map<String, dynamic>> orderItems, String paymentMethod) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentHistory = await getOrderHistory();
      
      // Create order entry
      final orderEntry = {
        'orderId': DateTime.now().millisecondsSinceEpoch.toString(),
        'orderDate': DateTime.now().toIso8601String().split('T')[0],
        'orderTime': '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        'status': 'Delivered',
        'paymentMethod': paymentMethod,
        'items': orderItems,
        'totalAmount': _calculateTotal(orderItems),
      };
      
      // Add to beginning of list (most recent first)
      currentHistory.insert(0, orderEntry);
      
      // Save back to storage
      final orderHistoryJson = currentHistory.map((order) => json.encode(order)).toList();
      await prefs.setStringList(_orderHistoryKey, orderHistoryJson);
      
      print('Order added to history: ${orderEntry['orderId']}');
    } catch (e) {
      print('Error saving order to history: $e');
    }
  }

  // Calculate total amount for an order
  double _calculateTotal(List<Map<String, dynamic>> items) {
    return items.fold(0.0, (sum, item) {
      final price = item['price'] ?? 0.0;
      final quantity = item['quantity'] ?? 1;
      return sum + (price * quantity);
    });
  }

  // Clear all order history
  Future<void> clearOrderHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_orderHistoryKey);
    } catch (e) {
      print('Error clearing order history: $e');
    }
  }

  // Get order history count
  Future<int> getOrderCount() async {
    final history = await getOrderHistory();
    return history.length;
  }
} 