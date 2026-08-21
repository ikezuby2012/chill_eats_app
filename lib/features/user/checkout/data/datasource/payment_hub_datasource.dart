import 'package:signalr_netcore/signalr_client.dart';

class PaymentHubDataSource {
  HubConnection? _connection;

  Future<void> connect(String baseUrl, String token) async {
    _connection = HubConnectionBuilder()
        .withUrl(
          '$baseUrl/hubs/payment',
          options: HttpConnectionOptions(accessTokenFactory: () async => token),
        )
        .withAutomaticReconnect()
        .build();

    await _connection!.start();
  }

  Future<void> subscribeToPayment(String paymentId) async {
    await _connection?.invoke('SubscribeToPayment', args: [paymentId]);
  }

  Future<void> unsubscribeFromPayment(String paymentId) async {
    await _connection?.invoke('UnsubscribeFromPayment', args: [paymentId]);
  }

  void onPaymentSucceeded(void Function(Map<String, dynamic>) handler) {
    _connection?.on('PaymentSucceeded', (args) {
      if (args != null && args.isNotEmpty) {
        handler(Map<String, dynamic>.from(args.first as Map));
      }
    });
  }

  void onPaymentFailed(void Function(Map<String, dynamic>) handler) {
    _connection?.on('PaymentFailed', (args) {
      if (args != null && args.isNotEmpty) {
        handler(Map<String, dynamic>.from(args.first as Map));
      }
    });
  }

  Future<void> disconnect() async => await _connection?.stop();
}
