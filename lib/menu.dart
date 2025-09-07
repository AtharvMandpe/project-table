import 'package:flutter/material.dart';
import 'cart.dart';
import 'detailMenu.dart';
import 'cart_manager.dart';
import 'order_history_manager.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class MenuPage extends StatefulWidget {
  @override
  _MenuPageState createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String selectedCategory = "Salad";
  bool isCallingWaiter = false;
  List<Map<String, dynamic>> orderedFood = [];
  bool isLoadingOrderHistory = true;

  List<Map<String, dynamic>> categories = [
    {'name': 'Salad', 'icon': Icons.local_dining},
    {'name': 'Pizza', 'icon': Icons.local_pizza},
    {'name': 'Steak', 'icon': Icons.restaurant},
    {'name': 'Drinks', 'icon': Icons.local_drink},
  ];

  List<Map<String, dynamic>> options = [
    {'name': 'Appetizers', 'image': 'assets/dish1.jpg'},
    {'name': 'Creamy Pasta', 'image': 'assets/dish1.jpg'},
    {'name': 'Soulmate Sandwich', 'image': 'assets/dish1.jpg'},
    {'name': 'Fries', 'image': 'assets/dish1.jpg'},
    {'name': 'Spicy', 'image': 'assets/dish1.jpg'},
  ];

  List<Map<String, dynamic>> popularDishes = [
    {'name': 'Manchurian', 'image': 'assets/dish1.jpg', 'price': 10.99},
    {'name': 'Sushi', 'image': 'assets/sushi.jpg', 'price': 8.99},
    {'name': 'Cheese Burger', 'image': 'assets/cheese_burger.jpg', 'price': 12.99},
    {'name': 'Capsicum Pizza', 'image': 'assets/capsicum_pizza.jpg', 'price': 9.99},
    {'name': 'Chicken Bowl', 'image': 'assets/chicken_bowl.jpg', 'price': 15.99},
    {'name': 'Paneer Tikka', 'image': 'assets/paneer_tikka.jpg', 'price': 9.99},
    {'name': 'Cheese Sandwich', 'image': 'assets/cheese_sandwich.jpg', 'price': 9.99},
  ];
  List<Map<String, dynamic>> mainCourseDishes = [
    {'name': 'Paneer Butter Masala', 'image': 'assets/paneer_tikka_masala.jpg', 'price': 14.99},
    {'name': 'Rice Bowl', 'image': 'assets/rice-bowl.jpg', 'price': 18.99},
    {'name': 'Dosa', 'image': 'assets/dosa.jpg', 'price': 16.99},
    {'name': 'Dal Makhani', 'image': 'assets/dal_makhani.jpg', 'price': 19.99},
    {'name': 'Chicken Tikka Masala', 'image': 'assets/chicken_tikka_masala.jpg', 'price': 22.99},
    {'name': 'Jeera Rice', 'image': 'assets/jeera_rice.jpg', 'price': 18.99},
    {'name': 'Egg Curry', 'image': 'assets/egg_curry.jpg', 'price': 16.99},
  ];

  List<Map<String, dynamic>> appetizers = [
    {'name': 'Hara Bhara Kabab', 'image': 'assets/hara_bhara.jpg', 'price': 7.99},
    {'name': 'Garlic Bread', 'image': 'assets/garlic_bread.jpg', 'price': 5.99},
    {'name': 'Paneer Chili(Dry)', 'image': 'assets/chili_paneer.jpg', 'price': 8.99},
    {'name': 'Mozzarella Sticks', 'image': 'assets/mozzarella_sticks.jpg', 'price': 6.99},
    {'name': 'Spring Rolls', 'image': 'assets/spring_rolls.jpg', 'price': 9.99},
    {'name': 'Mini Samosas ', 'image': 'assets/samosa.jpg', 'price': 8.99},
    {'name': 'Corn Chaat', 'image': 'assets/corn_chaat.jpg', 'price': 6.99},
  ];

  // Today's Special Items
  List<Map<String, dynamic>> todaysSpecial = [
    {
      'name': 'Chef\'s Special Pasta',
      'image': 'assets/dish1.jpg',
      'price': 16.99,
      'originalPrice': 22.99,
      'discount': '25% OFF',
      'description': 'Handcrafted pasta with secret sauce'
    },
    {
      'name': 'Truffle Pizza',
      'image': 'assets/capsicum_pizza.jpg',
      'price': 19.99,
      'originalPrice': 24.99,
      'discount': '20% OFF',
      'description': 'Premium truffle oil and wild mushrooms'
    },
    {
      'name': 'Lobster Roll',
      'image': 'assets/cheese_sandwich.jpg',
      'price': 28.99,
      'originalPrice': 35.99,
      'discount': '19% OFF',
      'description': 'Fresh Maine lobster with butter sauce'
    },
    {
      'name': 'Wagyu Burger',
      'image': 'assets/cheese_burger.jpg',
      'price': 32.99,
      'originalPrice': 39.99,
      'discount': '17% OFF',
      'description': 'Premium Japanese Wagyu beef patty'
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadOrderHistory();
  }

  Future<void> _loadOrderHistory() async {
    try {
      final history = await OrderHistoryManager().getOrderHistory();
      setState(() {
        orderedFood = _convertHistoryToOrderedFood(history);
        isLoadingOrderHistory = false;
      });
    } catch (e) {
      print('Error loading order history: $e');
      setState(() {
        isLoadingOrderHistory = false;
      });
    }
  }

  List<Map<String, dynamic>> _convertHistoryToOrderedFood(List<Map<String, dynamic>> history) {
    List<Map<String, dynamic>> result = [];
    
    for (var order in history) {
      final items = order['items'] as List<dynamic>? ?? [];
      for (var item in items) {
        result.add({
          'name': item['name'] ?? 'Unknown Item',
          'image': item['image'] ?? 'assets/dish1.jpg',
          'price': item['price'] ?? 0.0,
          'orderDate': order['orderDate'] ?? '',
          'orderTime': order['orderTime'] ?? '',
          'status': order['status'] ?? 'Delivered',
          'quantity': item['quantity'] ?? 1,
        });
      }
    }
    
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFAF3E0),
      appBar: AppBar(
        backgroundColor: Colors.brown,
        title: Text(
          'Menu',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage()));
            },
            child: Container(
              margin: EdgeInsets.only(right: 16),
              child: Stack(
                children: [
                  Icon(Icons.shopping_cart, color: Colors.white, size: 28),
                  if (CartManager().cartItems.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${CartManager().cartItems.length}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(context),
                    SizedBox(height: 10),
                    _buildHeader(),
                    SizedBox(height: 10),
                    _buildOrderedFood(),
                    SizedBox(height: 20),
                    _buildCategorySelector(),
                    SizedBox(height: 10),
                    _buildOptions(),
                    SizedBox(height: 20),
                    _buildTodaysSpecial(),
                    SizedBox(height: 20),
                    _buildSection('Popular Dishes', _buildPopularDishes(), true, 'Creamy Pasta'),
                    _buildSection('Main Courses', _buildMainCourseDishes(), true, 'Soulmate Sandwich'),
                    _buildSection('Appetizers', _buildAppetizers(), true,  'Fries'),
                  ],
                ),
              ),
            ),
          ),
          // Expanded(
          //   flex: 1,
          //   child: _buildCartSection(),
          // ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content, bool showSeeMore, String category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailMenuPage(category: category),
                  ),
                );
              },
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown, // Add color to make it look like a button
                  decoration: TextDecoration.underline, // Optional: to make it look like a link
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        content,
        SizedBox(height: 20),
      ],
    );
  }


  Widget _buildSearchBar(BuildContext context) {
    return Row(
      children: [
        // Search Field
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search, color: Colors.brown),
              hintText: 'Search',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 10),
        // Call Waiter Button
        ElevatedButton.icon(
          onPressed: isCallingWaiter ? null : () async {
            setState(() {
              isCallingWaiter = true;
            });
            try {
              final response = await http.post(
                Uri.parse('https://cafe-backend-45vn.onrender.com/api/waiter/request'),
                headers: {
                  'Content-Type': 'application/json',
                },
                body: jsonEncode({
                  'tableId': '5', // Default table ID
                }),
              ).timeout(
                Duration(seconds: 10), // 10 second timeout
                onTimeout: () {
                  throw Exception('Request timeout - server is taking too long to respond');
                },
              );

              if (response.statusCode == 200) {
                final jsonResponse = jsonDecode(response.body);
                if (jsonResponse['success'] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(jsonResponse['message'] ?? 'Waiter called!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Server responded with failure.')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to call waiter. Code: ${response.statusCode}')),
                );
              }
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: $e')),
              );
            } finally {
              setState(() {
                isCallingWaiter = false;
              });
            }
          },
          icon: isCallingWaiter 
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(Icons.room_service, color: Colors.white),
          label: Text(
            isCallingWaiter ? 'Calling...' : 'Call Waiter',
            style: TextStyle(color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.brown,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
            padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
            textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }





  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.brown,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Craving something tasty? Let’s find your flavor!',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              _buildInfoTile('24', 'Total Items'),
              _buildInfoTile('09', 'Category'),
              _buildInfoTile('04', 'Outlets'),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildAppetizers() {
    return _buildDishList(appetizers);
  }

  Widget _buildPopularDishes() {
    return _buildDishList(popularDishes);
  }

  Widget _buildMainCourseDishes() {
    return _buildDishList(mainCourseDishes);
  }

  Widget _buildDishList(List<Map<String, dynamic>> dishes) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: dishes.map((dish) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Container(
              width: 180,
              padding: EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 5,
                    spreadRadius: 2,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Image.asset(dish['image'], width: 120, height: 120),
                  SizedBox(height: 10),
                  Text(dish['name'], style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Text('\Rs ${dish['price']}', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Widget _buildCartSection() {
  //   final cartItems = CartManager().cartItems;
  //
  //   return Container(
  //     padding: EdgeInsets.all(16.0),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.only(topLeft: Radius.circular(16.0)),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text('My Cart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  //         SizedBox(height: 10),
  //         if (cartItems.isEmpty)
  //           Center(child: Text("Your cart is empty"))
  //         else
  //           ...cartItems.map((item) => _buildCartItem(item['name'], item['quantity'], item['price'])).toList(),
  //         Spacer(),
  //         _buildTotal(),
  //         SizedBox(height: 10),
  //         Center(
  //           child: ElevatedButton(
  //             onPressed: () {
  //               Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage()));
  //             },
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: Colors.green,
  //               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
  //             ),
  //             child: Padding(
  //               padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
  //               child: Text('Checkout', style: TextStyle(fontSize: 16)),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildTotal() {
  //   double total = CartManager().totalPrice;

  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  //       Text('₹${total.toStringAsFixed(2)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  //     ],
  //   );
  // }


  //
  // Widget _buildCartItem(String name, int quantity, double price) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(vertical: 4.0),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Text('$quantity x $name'),
  //         Text('\$${(quantity * price).toStringAsFixed(2)}'),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildOptions() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((option) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailMenuPage(category: option['name']),
                ),
              );
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          blurRadius: 5,
                          spreadRadius: 2,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Image.asset(option['image'], width: 50, height: 50),
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(option['name'], style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

    Widget _buildOrderedFood() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with ordered food styling
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade400, Colors.indigo.shade400],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 2,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.history,
                color: Colors.white,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                "📋 Your Order History",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${orderedFood.length} Orders",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  setState(() {
                    isLoadingOrderHistory = true;
                  });
                  _loadOrderHistory();
                },
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        
        // Loading state
        if (isLoadingOrderHistory)
          Center(
            child: Column(
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                SizedBox(height: 8),
                Text(
                  'Loading your order history...',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        // Empty state
        else if (orderedFood.isEmpty)
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.history,
                  size: 64,
                  color: Colors.grey[400],
                ),
                SizedBox(height: 16),
                Text(
                  'No orders yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Your order history will appear here',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        // Ordered food items
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: orderedFood.map((item) {
              return Container(
                width: 260,
                margin: EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image with status badge
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          child: Image.asset(
                            item['image'],
                            width: double.infinity,
                            height: 140,
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Status badge
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item['status'],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        // Reorder button
                        Positioned(
                          bottom: 12,
                          left: 12,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // Reorder functionality
                              CartManager().addToCart({
                                'id': 'reorder_${item['name'].toLowerCase().replaceAll(' ', '_')}',
                                'image': item['image'],
                                'name': item['name'],
                                'description': 'Previously ordered item',
                                'price': item['price'],
                                'quantity': item['quantity'],
                                'confirmed': false,
                              });
                              
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("${item['name']} added to cart for reorder!"),
                                  backgroundColor: Colors.blue,
                                ),
                              );
                            },
                            icon: Icon(Icons.replay, size: 16, color: Colors.white),
                            label: Text(
                              "Reorder",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Content
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.brown.shade800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                              SizedBox(width: 4),
                              Text(
                                "${item['orderDate']} at ${item['orderTime']}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.shopping_basket, size: 14, color: Colors.grey[600]),
                              SizedBox(width: 4),
                              Text(
                                "Qty: ${item['quantity']}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Spacer(),
                              Text(
                                "₹${(item['price'] * item['quantity']).toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTodaysSpecial() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with special styling
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade400, Colors.red.shade400],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 2,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                "🔥 Today's Special",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Limited Time!",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        // Special items grid
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: todaysSpecial.map((item) {
              return Container(
                width: 280,
                margin: EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image with discount badge
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          child: Image.asset(
                            item['image'],
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Discount badge
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item['discount'],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Content
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.brown.shade800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            item['description'],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                "₹${item['price']}",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                "₹${item['originalPrice']}",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[500],
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                                                      SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  // Add to cart functionality
                                  CartManager().addToCart({
                                    'id': 'special_${item['name'].toLowerCase().replaceAll(' ', '_')}',
                                    'image': item['image'],
                                    'name': item['name'],
                                    'description': item['description'],
                                    'price': item['price'],
                                    'quantity': 1,
                                    'confirmed': false,
                                  });
                                  
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text("${item['name']} added to cart!"),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange.shade600,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: Text(
                                  "Add to Cart",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }


  Widget _buildInfoTile(String number, String label) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        children: [
          Text(number, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          bool isSelected = category['name'] == selectedCategory;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category['name'];
              });
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.amber : Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Text(
                  category['name'],
                  style: TextStyle(color: isSelected ? Colors.white : Colors.brown, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

// Widget _buildMainCourseDishes() {
//   return SingleChildScrollView(
//     scrollDirection: Axis.horizontal,
//     child: Row(
//       children: mainCourseDishes.map((dish) {
//         return Padding(
//           padding: EdgeInsets.symmetric(horizontal: 8.0),
//           child: Container(
//             width: 180,
//             padding: EdgeInsets.all(12.0),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(20.0),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.3),
//                   blurRadius: 5,
//                   spreadRadius: 2,
//                   offset: Offset(0, 3),
//                 ),
//               ],
//             ),
//             child: Column(
//               children: [
//                 Image.asset(dish['image'], width: 120, height: 120),
//                 SizedBox(height: 10),
//                 Text(dish['name'], style: TextStyle(fontWeight: FontWeight.bold)),
//                 SizedBox(height: 5),
//                 Text('\$${dish['price']}', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
//               ],
//             ),
//           ),
//         );
//       }).toList(),
//     ),
//   );
// }

// Widget _buildPopularDishes() {
//   return SingleChildScrollView(
//     scrollDirection: Axis.horizontal,
//     child: Row(
//       children: popularDishes.map((dish) {
//         return Padding(
//           padding: EdgeInsets.symmetric(horizontal: 8.0),
//           child: Container(
//             width: 180,
//             padding: EdgeInsets.all(12.0),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(20.0),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.3),
//                   blurRadius: 5,
//                   spreadRadius: 2,
//                   offset: Offset(0, 3),
//                 ),
//               ],
//             ),
//             child: Column(
//               children: [
//                 Image.asset(dish['image'], width: 120, height: 120),
//                 SizedBox(height: 10),
//                 Text(dish['name'], style: TextStyle(fontWeight: FontWeight.bold)),
//                 SizedBox(height: 5),
//                 Text('\$${dish['price']}', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
//               ],
//             ),
//           ),
//         );
//       }).toList(),
//     ),
//   );
// }
}