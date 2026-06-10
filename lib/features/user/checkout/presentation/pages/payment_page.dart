import 'package:flutter/material.dart';

class PaymentPage extends StatelessWidget {
  final String orderId;
  const PaymentPage({super.key, required this.orderId});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('PaymentPage')),
    body: Center(child: Text('orderId: $orderId')),
  );
}
