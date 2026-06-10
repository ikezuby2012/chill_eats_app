import 'package:flutter/material.dart';

class ReviewPage extends StatelessWidget {
  final String orderId;
  const ReviewPage({super.key, required this.orderId});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('ReviewPage')),
    body: Center(child: Text('orderId: $orderId')),
  );
}
