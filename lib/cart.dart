import 'package:flutter/material.dart';
import 'done.dart';
import 'cart_manager.dart';

class CartPage extends StatefulWidget {
  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, dynamic>> get cartItems => CartManager().cartItems;

  void updateQuantity(int index, int change) {
    setState(() {
      cartItems[index]['quantity'] = (cartItems[index]['quantity'] ?? 1) + change;
      if (cartItems[index]['quantity'] <= 0) {
        cartItems.removeAt(index);
      }
    });
  }

  void showGlobalOrderConfirmationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Column(
            children: [
              Text(
                "Your order is confirmed!",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green[700]),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                "Do you want to cancel it?",
                style: TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                setState(() {
                  for (var item in cartItems) {
                    item['confirmed'] = false;
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Your order has been cancelled."),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              child: Text("CANCEL ORDER", style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();

                // Copy the cart items as placed order
                List<Map<String, dynamic>> placedOrder = List.from(cartItems);

                // Clear the cart
                CartManager().clearCart();

                // Navigate to DonePage with placed order
                Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                builder: (context) => DonePage(orderDetails: placedOrder),
                ),
                );
                },
                child: Text("KEEP ORDER", style: TextStyle(color: Colors.white)),
              ),
          ],
        );
      },
    );
  }

  double getTotalPrice() {
    return cartItems.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CART', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              padding: EdgeInsets.all(8),
              child: Icon(Icons.arrow_back, color: Colors.black),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 140),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    cartItems.isEmpty
                        ? Center(
                      child: Text(
                        'Your cart is empty.',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                        : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: DataTable(
                          columnSpacing: 20.0,
                          headingRowColor: MaterialStateColor.resolveWith((states) => Colors.brown),
                          columns: [
                            DataColumn(label: Text('IMAGE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('DETAILS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('PRICE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('QUANTITY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('TOTAL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('REMOVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                          ],
                          rows: cartItems.map((item) {
                            int index = cartItems.indexOf(item);
                            return DataRow(cells: [
                              DataCell(item['image'] != null ? Image.network(item['image'], width: 50, height: 50) : SizedBox()),
                              DataCell(
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: 70),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['name'] ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.bold)),
                                      Text(item['description'] ?? '', style: TextStyle(color: Colors.grey)),
                                      Text('ID: ${item['id'] ?? 'N/A'}', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ),

                              DataCell(Text('${item['price'] ?? 0} RS')),
                              DataCell(Row(
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.remove, color: Colors.black),
                                    onPressed: () => updateQuantity(index, -1),
                                  ),
                                  Text('${item['quantity'] ?? 0}'),
                                  IconButton(
                                    icon: Icon(Icons.add, color: Colors.black),
                                    onPressed: () => updateQuantity(index, 1),
                                  ),
                                ],
                              )),
                              DataCell(Text('${(item['price'] ?? 0) * (item['quantity'] ?? 0)} RS')),
                              DataCell(
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      cartItems.removeAt(index);
                                    });
                                  },
                                ),
                              ),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 5)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total', style: TextStyle(fontSize: 16, color: Colors.grey)),
                      Row(
                        children: [
                          Text('${getTotalPrice().toStringAsFixed(2)} ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          Text('\$', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Preparation Time', style: TextStyle(fontSize: 14, color: Colors.black)),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 18, color: Colors.green),
                          SizedBox(width: 5),
                          Text('45 Mins', style: TextStyle(fontSize: 16, color: Colors.grey)),
                        ],
                      ),
                      SizedBox(height: 5),
                      ElevatedButton(
                        onPressed: showGlobalOrderConfirmationDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text('Place Order', style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
