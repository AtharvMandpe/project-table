// class CartManager {
//   static final CartManager _instance = CartManager._internal();
//   factory CartManager() => _instance;
//   CartManager._internal();
//
//   final List<Map<String, dynamic>> _cartItems = [];
//
//   List<Map<String, dynamic>> get cartItems => _cartItems;
//
//   void addToCart(Map<String, dynamic> newItem) {
//     final existingIndex = _cartItems.indexWhere((item) =>
//     item['name'] == newItem['name'] &&
//         item['description'] == newItem['description'] &&
//         item['price'] == newItem['price']
//     );
//
//     if (existingIndex != -1) {
//       _cartItems[existingIndex]['quantity'] += newItem['quantity'];
//     } else {
//       _cartItems.add(newItem);
//     }
//   }
//
//
//   void removeFromCart(Map<String, dynamic> item) {
//     _cartItems.remove(item);
//   }
//
//   void clearCart() {
//     _cartItems.clear();
//   }
//
//   // ✅ Add this getter
//   double get totalPrice {
//     return _cartItems.fold(0.0, (sum, item) {
//       return sum + (item['price'] * item['quantity']);
//     });
//   }
// }



class CartManager {
  // Singleton pattern: ensures one shared instance across the app
  static final CartManager _instance = CartManager._internal();

  factory CartManager() => _instance;

  CartManager._internal();

  // Internal list to hold cart items
  final List<Map<String, dynamic>> _cartItems = [];

  // Get current cart items
  List<Map<String, dynamic>> get cartItems => _cartItems;

  // Add item to cart
  void addToCart(Map<String, dynamic> newItem) {
    final existingIndex =
    _cartItems.indexWhere((item) => item['id'] == newItem['id']);

    if (existingIndex != -1) {
      // Item already exists: update quantity
      _cartItems[existingIndex]['quantity'] += newItem['quantity'];
    } else {
      // New item: add to cart
      _cartItems.add(newItem);
    }
  }

  // Remove a specific item from cart
  void removeFromCart(Map<String, dynamic> item) {
    _cartItems.remove(item);
  }

  // Clear all items from cart
  void clearCart() {
    _cartItems.clear();
  }

  // Calculate total price of the cart
  double get totalPrice {
    return _cartItems.fold(0.0, (sum, item) {
      final price = item['price'] ?? 0.0;
      final quantity = item['quantity'] ?? 1;
      return sum + (price * quantity);
    });
  }
}


