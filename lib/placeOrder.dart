// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// class PlaceOrderPage extends StatefulWidget {
//   final List<Map<String, dynamic>> orderDetails;
//   final String paymentMethod;
//
//   const PlaceOrderPage({
//     super.key,
//     required this.orderDetails,
//     required this.paymentMethod,
//   });
//
//   @override
//   State<PlaceOrderPage> createState() => _PlaceOrderPageState();
// }
//
// class _PlaceOrderPageState extends State<PlaceOrderPage> {
//   String statusMessage = 'Placing order...';
//
//   @override
//   void initState() {
//     super.initState();
//     placeOrder();
//   }
//
//   Future<void> placeOrder() async {
//     final url = Uri.parse('http://192.168.100.165:8000/api/table/order');
//
//     // Construct the items list for API format
//     final items = widget.orderDetails.map((item) {
//       return {
//         'menuItemId': item['id'].toString(), // Assuming 'id' is present in each item
//         'quantity': item['quantity'],
//         if (item.containsKey('size')) 'size': item['size'], // optional
//       };
//     }).toList();
//
//     final body = {
//       'tableId': '1',
//       'sessionId': 'randm3',
//       'items': items,
//     };
//
//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: json.encode(body),
//       );
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         setState(() {
//           statusMessage = 'Order placed successfully using ${widget.paymentMethod}!';
//         });
//       } else {
//         print(body);
//         setState(() {
//           statusMessage = 'Failed to place order. (${response.statusCode})';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         statusMessage = 'Error placing order: $e';
//       });
//     }
//
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Placing Order'),
//         backgroundColor: Colors.green,
//       ),
//       body: Center(
//         child: Text(
//           statusMessage,
//           style: TextStyle(fontSize: 20),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
// }



// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'cart_manager.dart';
//
// class PlaceOrderPage extends StatefulWidget {
//   final List<Map<String, dynamic>> orderDetails;
//   final String paymentMethod;
//   final VoidCallback onClearCart;
//
//   const PlaceOrderPage({
//     super.key,
//     required this.orderDetails,
//     required this.paymentMethod,
//     required this.onClearCart,
//   });
//
//   @override
//   State<PlaceOrderPage> createState() => _PlaceOrderPageState();
// }
//
// class _PlaceOrderPageState extends State<PlaceOrderPage> {
//   String statusMessage = 'Placing your order...';
//   bool orderPlaced = false;
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     placeOrder();
//   }
//
//   Future<void> placeOrder() async {
//     final url = Uri.parse('http://192.168.100.165:8000/api/table/order');
//
//     final items = widget.orderDetails.map((item) {
//       return {
//         'menuItemId': item['id'].toString(),
//         'quantity': item['quantity'],
//         if (item.containsKey('size')) 'size': item['size'],
//       };
//     }).toList();
//
//     final body = {
//       'tableId': '2',
//       'sessionId': 'randm4',
//       'items': items,
//       'paymentMethod': widget.paymentMethod, // <-- Add this line
//     };
//
//
//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: json.encode(body),
//       );
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         setState(() {
//           statusMessage =
//           'Order placed successfully using ${widget.paymentMethod}!';
//           orderPlaced = true;
//           isLoading = false;
//         });
//         widget.onClearCart();
//       } else {
//         setState(() {
//           statusMessage =
//           'Failed to place order. (Error: ${response.statusCode})';
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         statusMessage = 'Error placing order: $e';
//         isLoading = false;
//       });
//     }
//   }
//
//   Future<void> sendPaymentMethod(int tableNo, String paymentMethod) async {
//     final url = Uri.parse('http://192.168.100.165:5000/billMethods');
//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'table_no': tableNo,
//           'bill_payment_method': paymentMethod,
//         }),
//       );
//       if (response.statusCode == 200) {
//         print("Payment method sent successfully");
//       } else {
//         print("Failed to send payment method: ${response.body}");
//       }
//     } catch (e) {
//       print("Error sending payment method: $e");
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final themeColor = Colors.green;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text('Placing Order'),
//         backgroundColor: themeColor,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               if (isLoading) ...[
//                 const CircularProgressIndicator(),
//                 const SizedBox(height: 30),
//               ] else if (orderPlaced) ...[
//                 const Icon(Icons.check_circle,
//                     color: Colors.green, size: 80),
//                 const SizedBox(height: 20),
//               ] else ...[
//                 const Icon(Icons.error_outline,
//                     color: Colors.redAccent, size: 80),
//                 const SizedBox(height: 20),
//               ],
//
//               Text(
//                 statusMessage,
//                 style: const TextStyle(fontSize: 25),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 40),
//
//               if (orderPlaced) ...[
//                 const Text(
//                   'Do you want to have anything more?',
//                   style: TextStyle(fontSize: 22),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 30),
//                 ElevatedButton.icon(
//                   onPressed: () {
//                     Navigator.of(context)
//                         .popUntil((route) => route.isFirst);
//                   },
//                   icon: const Icon(Icons.restaurant_menu),
//                   label: const Text('Order Again'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.orange,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 30, vertical: 20),
//                     textStyle: const TextStyle(fontSize: 25),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'cart_manager.dart';
import 'order_history_manager.dart';

class PlaceOrderPage extends StatefulWidget {
  final List<Map<String, dynamic>> orderDetails;
  final String paymentMethod;
  final VoidCallback onClearCart;

  const PlaceOrderPage({
    super.key,
    required this.orderDetails,
    required this.paymentMethod,
    required this.onClearCart,
  });

  @override
  State<PlaceOrderPage> createState() => _PlaceOrderPageState();
}

class _PlaceOrderPageState extends State<PlaceOrderPage> {
  String statusMessage = 'Placing your order...';
  bool orderPlaced = false;
  bool isLoading = true;
  String? orderId;

  @override
  void initState() {
    super.initState();
    placeOrder();
  }

  Future<void> placeOrder() async {
    final url = Uri.parse('https://cafe-backend-45vn.onrender.com/api/table/order/');

    final items = widget.orderDetails.map((item) {
      return {
        'menuItemId': item['id'].toString(),
        'quantity': item['quantity'],
        if (item.containsKey('size')) 'size': item['size'],
      };
    }).toList();

    final body = {
      'tableId': '4',
      'sessionId': 'randm4',
      'items': items,
      'paymentMethod': widget.paymentMethod,
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        print(responseData);
        setState(() {
          statusMessage =
          'Order placed successfully using ${widget.paymentMethod}!';
          orderPlaced = true;
          isLoading = false;
          orderId = responseData['data']['_id']?.toString() ?? '123';
        });
        
        // Save order to history
        await OrderHistoryManager().addOrderToHistory(widget.orderDetails, widget.paymentMethod);
        
        widget.onClearCart();
      } else {
        setState(() {
          statusMessage =
          'Failed to place order. (Error: ${response.statusCode})';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        statusMessage = 'Error placing order: $e';
        isLoading = false;
      });
    }
  }

  Future<void> cancelOrder() async {
    if (orderId == null) {
      print("No order ID to cancel.");
      return;
    }
    print(orderId);

    final url = Uri.parse(
        'https://cafe-backend-45vn.onrender.com/api/table/order/cancel/$orderId');

    try {
      final response = await http.post(url);
      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          statusMessage = 'Order cancelled successfully.';
          orderPlaced = false;
          isLoading = false;
        });
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        setState(() {
          statusMessage =
          'Failed to cancel order. (Error: ${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        statusMessage = 'Error cancelling order: $e';
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Placing Order'),
        backgroundColor: themeColor,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 30),
              ] else if (orderPlaced) ...[
                const Icon(Icons.check_circle, color: Colors.green, size: 80),
                const SizedBox(height: 20),
              ] else ...[
                const Icon(Icons.error_outline,
                    color: Colors.redAccent, size: 80),
                const SizedBox(height: 20),
              ],

              Text(
                statusMessage,
                style: const TextStyle(fontSize: 25),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              if (orderPlaced) ...[
                const Text(
                  'Do you want to have anything more?',
                  style: TextStyle(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('Order Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 20),
                    textStyle: const TextStyle(fontSize: 25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                const Text(
                  'You can still cancel your order',
                  style: TextStyle(fontSize: 20, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Cancel Order"),
                        content: const Text(
                            "Are you sure you want to cancel the order?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              "No",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              cancelOrder();
                            },
                            child: const Text(
                              "Yes",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.cancel),
                  label: const Text("Cancel Order"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 20),
                    textStyle: const TextStyle(fontSize: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


