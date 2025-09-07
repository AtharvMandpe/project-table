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
  bool hasError = false;
  bool isCallingWaiter = false;
  bool isUsingOfflineData = false;
  
  // Fallback data for when backend is unavailable
  Map<String, List<MenuItem>> fallbackData = {
    'Appetizers': [
      MenuItem(
        id: '1',
        name: 'Hara Bhara Kabab',
        description: 'Delicious vegetarian kabab',
        price: 7.99,
        imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=300',
        category: 'Appetizers',
      ),
      MenuItem(
        id: '2',
        name: 'Garlic Bread',
        description: 'Crispy garlic bread',
        price: 5.99,
        imageUrl: 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=300',
        category: 'Appetizers',
      ),
      MenuItem(
        id: '3',
        name: 'Spring Rolls',
        description: 'Fresh vegetable spring rolls',
        price: 9.99,
        imageUrl: 'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300',
        category: 'Appetizers',
      ),
    ],
    'Creamy Pasta': [
      MenuItem(
        id: '4',
        name: 'Alfredo Pasta',
        description: 'Creamy alfredo sauce with pasta',
        price: 12.99,
        imageUrl: 'https://images.unsplash.com/photo-1621996346565-e3dbc353d2e5?w=300',
        category: 'Creamy Pasta',
      ),
      MenuItem(
        id: '5',
        name: 'Carbonara',
        description: 'Classic carbonara with eggs and cheese',
        price: 14.99,
        imageUrl: 'https://images.unsplash.com/photo-1551183053-bf91a1d81141?w=300',
        category: 'Creamy Pasta',
      ),
    ],
         'Soulmate Sandwich': [
       MenuItem(
         id: '6',
         name: 'Club Sandwich',
         description: 'Triple-decker club sandwich',
         price: 11.99,
         imageUrl: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=300',
         category: 'Soulmate Sandwich',
       ),
       MenuItem(
         id: '7',
         name: 'Grilled Cheese Sandwich',
         description: 'Classic grilled cheese sandwich',
         price: 8.99,
         imageUrl: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=300',
         category: 'Soulmate Sandwich',
       ),
       MenuItem(
         id: '8',
         name: 'New York Sandwich',
         description: 'Delicious New York style sandwich',
         price: 12.99,
         imageUrl: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=300',
         category: 'Soulmate Sandwich',
       ),
       MenuItem(
         id: '9',
         name: 'Veg Grilled Sandwich',
         description: 'Healthy vegetarian grilled sandwich',
         price: 10.99,
         imageUrl: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=300',
         category: 'Soulmate Sandwich',
       ),
     ],
         'Pizza On Fire': [
       MenuItem(
         id: '10',
         name: 'Margherita Pizza',
         description: 'Classic margherita with tomato and mozzarella',
         price: 16.99,
         imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=300',
         category: 'Pizza On Fire',
       ),
       MenuItem(
         id: '11',
         name: 'Pepperoni Pizza',
         description: 'Spicy pepperoni pizza',
         price: 18.99,
         imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=300',
         category: 'Pizza On Fire',
       ),
     ],
         'Fries': [
       MenuItem(
         id: '12',
         name: 'French Fries',
         description: 'Crispy golden french fries',
         price: 6.99,
         imageUrl: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=300',
         category: 'Fries',
       ),
       MenuItem(
         id: '13',
         name: 'Sweet Potato Fries',
         description: 'Healthy sweet potato fries',
         price: 7.99,
         imageUrl: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=300',
         category: 'Fries',
       ),
     ],
  };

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
      // Add timeout to prevent hanging
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        Duration(seconds: 15), // Increased timeout for free tier
        onTimeout: () {
          throw Exception('Server is taking too long to respond. This might be due to the free tier instance being asleep.');
        },
      );
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> items = data['data'] ?? [];
          final List<MenuItem> loadedItems = items.map((item) => MenuItem.fromJson(item)).toList();
          setState(() {
            allItems = loadedItems;
            isLoading = false;
            hasError = false;
            isUsingOfflineData = false;
          });
        } else {
          throw Exception('Server responded with failure: ${data['message'] ?? 'Unknown error'}');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: Failed to load menu items');
      }
    } catch (e) {
      print("Error fetching items: $e");
      
      // Try to use fallback data if available
      if (fallbackData.containsKey(category)) {
        setState(() {
          allItems = fallbackData[category]!;
          isLoading = false;
          hasError = false;
          isUsingOfflineData = true;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Using offline data - Backend server is currently unavailable'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        setState(() {
          isLoading = false;
          hasError = true;
        });
        
        // Show error message to user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load menu items: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  List<MenuItem> get filteredItems {
    if (searchQuery.isEmpty) {
      return allItems;
    }
    
    final query = searchQuery.toLowerCase().trim();
    print('Searching for: "$query"');
    print('Available items: ${allItems.map((item) => item.name).toList()}');
    
    final filtered = allItems.where((item) {
      final nameMatch = item.name.toLowerCase().contains(query);
      final descMatch = item.description.toLowerCase().contains(query);
      final categoryMatch = item.category.toLowerCase().contains(query);
      
      if (nameMatch || descMatch || categoryMatch) {
        print('Match found: ${item.name} (name: $nameMatch, desc: $descMatch, category: $categoryMatch)');
      }
      
      return nameMatch || descMatch || categoryMatch;
    }).toList();
    
    print('Filtered results: ${filtered.map((item) => item.name).toList()}');
    return filtered;
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[300],
          ),
          SizedBox(height: 16),
          Text(
            'Failed to load menu items',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Please check your internet connection and try again',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                isLoading = true;
                hasError = false;
                isUsingOfflineData = false;
              });
              fetchMenuItems(categories[selectedCategoryIndex]);
            },
            icon: Icon(Icons.refresh),
            label: Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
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
                    hintText: "Search menu items...",
                    hintStyle: TextStyle(color: Colors.black54, fontSize: 14),
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.black54, size: 18),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Colors.black54, size: 18),
                            onPressed: () {
                              setState(() {
                                searchQuery = "";
                              });
                            },
                          )
                        : null,
                    contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  ),
                  style: TextStyle(color: Colors.black, fontSize: 14),
                                     onChanged: (value) {
                     setState(() {
                       searchQuery = value.toLowerCase().trim();
                     });
                   },
                  textInputAction: TextInputAction.search,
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
                      'tableId': '6', // Default table ID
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
        ),
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.brown),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading ${categories[selectedCategoryIndex]}...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.brown,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please wait while we fetch the menu items',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : hasError || allItems.isEmpty
              ? _buildErrorState()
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
                      isUsingOfflineData = false;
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
