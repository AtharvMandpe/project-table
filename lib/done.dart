// import 'package:flutter/material.dart';
// import 'placeOrder.dart';
//
// class DonePage extends StatelessWidget {
//   final List<Map<String, dynamic>> orderDetails;
//
//   DonePage({required this.orderDetails});
//
//   double getTotalPrice() {
//     return orderDetails.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Order Summary'),
//         backgroundColor: Colors.green,
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("Your Order is Being Prepared!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
//             SizedBox(height: 20),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: orderDetails.length,
//                 itemBuilder: (context, index) {
//                   final item = orderDetails[index];
//                   return ListTile(
//                     leading: item['image'] != null
//                         ? Image.asset(item['image'], width: 50, height: 50)
//                         : Icon(Icons.fastfood, color: Colors.brown),
//                     title: Text(item['name'] ?? 'Item'),
//                     subtitle: Text('Qty: ${item['quantity']} | ${item['price']} RS each'),
//                     trailing: Text('${(item['price'] * item['quantity']).toStringAsFixed(2)} RS'),
//                   );
//                 },
//               ),
//             ),
//             Divider(thickness: 1),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 Text('${getTotalPrice().toStringAsFixed(2)} RS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               ],
//             ),
//             SizedBox(height: 30),
//             Text("How do you want to make payment?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             SizedBox(height: 10),
//             Wrap(
//               spacing: 12,
//               runSpacing: 12,
//               children: [
//                 paymentButton("UPI", Icons.account_balance_wallet, context),
//                 paymentButton("Card", Icons.credit_card, context),
//                 paymentButton("GPay", Icons.phone_android, context),
//                 paymentButton("Cash", Icons.attach_money, context),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget paymentButton(String method, IconData icon, BuildContext context) {
//     return ElevatedButton.icon(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.orange,
//         padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//       icon: Icon(icon, color: Colors.white),
//       onPressed: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => PlaceOrderPage(
//               orderDetails: orderDetails,
//               paymentMethod: method,
//             ),
//           ),
//         );
//       },
//       label: Text(method, style: TextStyle(color: Colors.white)),
//     );
//   }
//
// }


import 'package:flutter/material.dart';
import 'placeOrder.dart';
import 'cart_manager.dart';

class DonePage extends StatelessWidget {
  final List<Map<String, dynamic>> orderDetails;

  DonePage({required this.orderDetails});

  double getTotalPrice() {
    return orderDetails.fold(0,
            (sum, item) => sum + (item['price'] * item['quantity']));
  }

  void _showPaymentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose Payment Method',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _paymentTile("UPI", Icons.account_balance_wallet, context),
              _paymentTile("Card", Icons.credit_card, context),
              _paymentTile("GPay", Icons.phone_android, context),
              _paymentTile("Cash", Icons.attach_money, context),
            ],
          ),
        );
      },
    );
  }

  Widget _paymentTile(String method, IconData icon, BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange),
      title: Text(method),
      onTap: () {
        Navigator.pop(context); // close the bottom sheet
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlaceOrderPage(
              orderDetails: orderDetails,
              paymentMethod: method,
              onClearCart: () {
                // You should call your cart-clearing logic here
                CartManager().clearCart();
                print("Cart cleared!");
              },
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order Summary'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Your Order is Being Prepared!",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: orderDetails.length,
                itemBuilder: (context, index) {
                  final item = orderDetails[index];
                  return ListTile(
                    leading: item['image'] != null
                        ? Image.asset(item['image'], width: 50, height: 50)
                        : Icon(Icons.fastfood, color: Colors.brown),
                    title: Text(item['name'] ?? 'Item'),
                    subtitle:
                    Text('Qty: ${item['quantity']} | ${item['price']} RS each'),
                    trailing: Text(
                        '${(item['price'] * item['quantity']).toStringAsFixed(2)} RS'),
                  );
                },
              ),
            ),
            Divider(thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total:',
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${getTotalPrice().toStringAsFixed(2)} RS',
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _showPaymentOptions(context),
                icon: Icon(Icons.payment),
                label: Text("Make Payment"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding:
                  EdgeInsets.symmetric(horizontal: 30.0, vertical: 14.0),
                  textStyle: TextStyle(fontSize: 16),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
