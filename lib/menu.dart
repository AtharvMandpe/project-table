import 'package:flutter/material.dart';
import 'cart.dart';
import 'detailMenu.dart';
import 'cart_manager.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class MenuPage extends StatefulWidget {
  @override
  _MenuPageState createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String selectedCategory = "Salad";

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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFAF3E0),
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
                    _buildCategorySelector(),
                    SizedBox(height: 10),
                    _buildOptions(),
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
          onPressed: () async {
            try {
              final response = await http.post(
                Uri.parse('https://cafe-backend-45vn.onrender.com/api/waiter/request'),
                headers: {
                  'Content-Type': 'application/json',
                },
                body: jsonEncode({
                  'tableId': '5', // Default table ID
                }),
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
            }
          },
          icon: Icon(Icons.room_service, color: Colors.white),
          label: Text(
            'Call Waiter',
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
                  Text('\$${dish['price']}', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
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
