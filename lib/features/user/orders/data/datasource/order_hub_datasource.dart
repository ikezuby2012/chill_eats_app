import 'dart:async';

import 'package:signalr_netcore/signalr_client.dart';
import 'package:uber_eats/features/user/orders/presentation/bloc/order_bloc.dart';

class OrderHubDataSource {
  HubConnection? _connection;

  final _statusController =
      StreamController<OrderStatusChangedEvent>.broadcast();

  final _assignmentController =
      StreamController<OrderAssignedEvent>.broadcast();

  final _locationController = StreamController<RiderLocationEvent>.broadcast();

  Stream<OrderStatusChangedEvent> get orderStatusStream =>
      _statusController.stream;

  Stream<OrderAssignedEvent> get assignmentStream =>
      _assignmentController.stream;

  Stream<RiderLocationEvent> get riderLocationStream =>
      _locationController.stream;

  Future<void> connect(String baseUrl, String token) async {
    print('SIGNALR: Connecting...');
    print('SIGNALR URL: $baseUrl/hubs/order');

    if (_connection != null &&
        _connection!.state == HubConnectionState.Connected) {
      print('SIGNALR: Already connected');
      return;
    }

    _connection = HubConnectionBuilder()
        .withUrl(
          "$baseUrl/hubs/order",
          options: HttpConnectionOptions(accessTokenFactory: () async => token),
        )
        .withAutomaticReconnect()
        .build();

    _registerListeners();

    try {
      await _connection!.start();

      print(
        'SIGNALR: Connected. State = ${_connection!.state}',
      );
    } catch (e, stack) {
      print('SIGNALR: CONNECTION FAILED: $e');
      print(stack);
      rethrow;
    }
  }

  void _registerListeners() {
    _connection?.on("OrderStatusChanged", (args) {
      print('================================');
      print('SIGNALR EVENT RECEIVED');
      print('Event: OrderStatusChanged');
      print('Args: $args');
      print('Args count: ${args?.length}');
      print('================================');
      if (args == null || args.isEmpty) return;

      final json = Map<String, dynamic>.from(args.first as Map);

      print('SIGNALR RAW STATUS: $json');

      _statusController.add(OrderStatusChangedEvent.fromJson(json));
    });

    _connection?.on("OrderAssigned", (args) {
      if (args == null || args.isEmpty) return;

      final json = Map<String, dynamic>.from(args.first as Map);

      _assignmentController.add(OrderAssignedEvent.fromJson(json));
    });

    _connection?.on("RiderLocationUpdated", (args) {
      if (args == null || args.isEmpty) return;

      final json = Map<String, dynamic>.from(args.first as Map);

      _locationController.add(RiderLocationEvent.fromJson(json));
    });
  }

  Future<void> subscribeToOrder(String orderId) async {
    print('SIGNALR: Order ID = $orderId');
    print('SIGNALR: Connection object = $_connection');
    print('SIGNALR: Connection state = ${_connection?.state}');

    if (_connection == null) {
      print('SIGNALR ERROR: _connection is NULL');
      throw StateError('SignalR connection has not been initialized');
    }

    print('SIGNALR: Invoking SubscribeToOrder...');

    await _connection!.invoke(
      "SubscribeToOrder",
      args: [orderId],
    );

    print('SIGNALR: SubscribeToOrder completed');
  }


  Future<void> unsubscribeFromOrder(String orderId) =>
      _connection!.invoke("UnsubscribeFromOrder", args: [orderId]);

  Future<void> disconnect() async {
    await _connection?.stop();
  }

  void dispose() {
    _statusController.close();
    _assignmentController.close();
    _locationController.close();
  }
}
