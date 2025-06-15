import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'cart.dart';
import 'cart_manager.dart';

class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? '',
    );
  }
}

class DetailMenuPage extends StatefulWidget {
  final String category;

  DetailMenuPage({required this.category});

  @override
  _DetailMenuPageState createState() => _DetailMenuPageState();
}

class _DetailMenuPageState extends State<DetailMenuPage> {
  List<String> categories = [];
  int selectedCategoryIndex = 0;
  String searchQuery = "";
  List<MenuItem> allItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    categories = [
      "Creamy Pasta",
      "Soulmate Sandwich",
      "Pizza On Fire",
      "Appetizers",
      "Fries",
    ];

    selectedCategoryIndex = categories.indexOf(widget.category);
    fetchMenuItems(categories[selectedCategoryIndex]);
  }

  Future<void> fetchMenuItems(String category) async {
    final encodedCategory = Uri.encodeComponent(category);
    final url = 'https://cafe-backend-45vn.onrender.com/api/menu/category/$encodedCategory';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> items = data['data'] ?? [];
          final List<MenuItem> loadedItems = items.map((item) => MenuItem.fromJson(item)).toList();
          setState(() {
            allItems = loadedItems;
            isLoading = false;
          });
        } else {
          throw Exception('Failed to load menu items');
        }
      } else {
        throw Exception('Failed to load menu items');
      }
    } catch (e) {
      print("Error fetching items: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  List<MenuItem> get filteredItems {
    return allItems
        .where((item) => item.name.toLowerCase().contains(searchQuery))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5DC),
      appBar: AppBar(
        backgroundColor: Colors.brown,
        title: Row(
          children: [
            Expanded(
              child: Container(
                height: 35,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search...",
                    hintStyle: TextStyle(color: Colors.black54),
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.black54, size: 18),
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  style: TextStyle(color: Colors.black),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),
            ),
            SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage()));
              },
              child: Icon(Icons.shopping_cart, color: Colors.white),
            ),
            SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  final response = await http.post(
                    Uri.parse('https://cafe-backend-45vn.onrender.com/api/waiter/request'),
                    headers: {
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode({
                      'tableId': '6', // Default table ID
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
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Row(
        children: [
          // Left Sidebar (Categories)
          Container(
            width: 250,
            color: Colors.white,
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategoryIndex = index;
                      isLoading = true;
                    });
                    fetchMenuItems(categories[index]);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    color: selectedCategoryIndex == index ? Colors.brown : Colors.white,
                    child: Text(
                      categories[index],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: selectedCategoryIndex == index ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Right Side (Grid)
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  final item = filteredItems[index];
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    color: Colors.white,
                    elevation: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                          child: Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                            height: 150,
                            width: double.infinity,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              Text(
                                item.name,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.brown.shade800),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 4),
                              Text(
                                "₹${item.price.toStringAsFixed(2)}",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.brown.shade600),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            CartManager().addToCart({
                              'id': item.id,
                              'image': item.imageUrl,
                              'name': item.name,
                              'description': item.description.isNotEmpty ? item.description : "Regular",
                              'price': item.price,
                              'quantity': 1,
                              'confirmed': false,
                            });
                            print(item.id);


                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("${item.name} added to cart")),
                            );
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                          child: Text("Add to cart", style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
