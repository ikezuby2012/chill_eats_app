import 'package:flutter/material.dart';

class TrackingPage extends StatelessWidget {
  final String orderId;
  const TrackingPage({super.key, required this.orderId});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('TrackingPage')),
    body: Center(child: Text('orderId: $orderId')),
  );
}
