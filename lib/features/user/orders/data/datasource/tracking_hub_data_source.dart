import 'dart:async';

import 'package:signalr_netcore/signalr_client.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_tracking_snapshot_dto.dart';
import 'package:uber_eats/features/user/orders/data/entities/rider_location_updated_payload.dart';

class TrackingHubDatasource {
  HubConnection? _connection;

  final StreamController<RiderLocationUpdatedPayload> _locationController =
      StreamController<RiderLocationUpdatedPayload>.broadcast();

  final StreamController<OrderTrackingSnapshotDto> _snapshotController =
      StreamController<OrderTrackingSnapshotDto>.broadcast();

  String? _baseUrl;
  String? _token;

  // ─── Connection State ──────────────────────────────────────

  bool get isConnected => _connection?.state == HubConnectionState.Connected;

  // ─── Streams ───────────────────────────────────────────────

  Stream<RiderLocationUpdatedPayload> get riderLocationStream =>
      _locationController.stream;

  Stream<OrderTrackingSnapshotDto> get snapshotStream =>
      _snapshotController.stream;

  // ─── Lifecycle ─────────────────────────────────────────────

  Future<void> connect({required String baseUrl, required String token}) async {
    print('SIGNALR: Connecting to $baseUrl/hubs/tracking');

    if (isConnected) {
      print('SIGNALR: Already connected');
      return;
    }

    // Reuse existing connection if URL/token unchanged
    if (_connection != null && _baseUrl == baseUrl && _token == token) {
      try {
        await _connection!.start();
        print('SIGNALR: Reconnected. State = ${_connection!.state}');
        return;
      } catch (_) {
        // Fall through to rebuild connection
        await _connection?.stop();
        _connection = null;
      }
    }

    _baseUrl = baseUrl;
    _token = token;

    _connection = HubConnectionBuilder()
        .withUrl(
          '$baseUrl/hubs/tracking',
          options: HttpConnectionOptions(accessTokenFactory: () async => token),
        )
        .withAutomaticReconnect()
        .build();

    _registerHandlers();

    try {
      await _connection!.start();
      print('SIGNALR: Connected. State = ${_connection!.state}');
    } catch (e, stack) {
      print('SIGNALR: CONNECTION FAILED: $e');
      print(stack);
      _connection = null;
      rethrow;
    }
  }

  Future<void> ensureConnected() async {
    if (!isConnected && _baseUrl != null && _token != null) {
      await connect(baseUrl: _baseUrl!, token: _token!);
    }
  }

  void _registerHandlers() {
    _connection?.on('RiderLocationUpdated', (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      final data = arguments.first;
      if (data is Map<String, dynamic>) {
        try {
          final payload = RiderLocationUpdatedPayload.fromJson(data);
          _locationController.add(payload);
        } catch (e, stack) {
          print('SIGNALR: Failed to parse RiderLocationUpdated: $e');
          print(stack);
        }
      }
    });

    _connection?.on('TrackingSnapshot', (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      final data = arguments.first;
      if (data is Map<String, dynamic>) {
        try {
          final snapshot = OrderTrackingSnapshotDto.fromJson(data);
          _snapshotController.add(snapshot);
        } catch (e, stack) {
          print('SIGNALR: Failed to parse TrackingSnapshot: $e');
          print(stack);
        }
      }
    });
  }

  // ─── Group Subscriptions ───────────────────────────────────

  Future<void> subscribeOrder(String orderId) async {
    await ensureConnected();

    if (_connection == null) {
      throw StateError(
        'Cannot subscribe: SignalR connection is not established',
      );
    }

    try {
      await _connection!.invoke('SubscribeOrder', args: [orderId]);
      print('SIGNALR: Subscribed to order $orderId');
    } catch (e, stack) {
      print('SIGNALR: SubscribeOrder failed: $e');
      print(stack);
      rethrow;
    }
  }

  Future<void> unsubscribeOrder(String orderId) async {
    if (!isConnected) {
      print('SIGNALR: Skipping unsubscribe — not connected');
      return;
    }

    try {
      await _connection!.invoke('UnsubscribeOrder', args: [orderId]);
      print('SIGNALR: Unsubscribed from order $orderId');
    } catch (e) {
      print('SIGNALR: UnsubscribeOrder failed (non-critical): $e');
    }
  }

  // ─── Teardown ──────────────────────────────────────────────

  Future<void> disconnect() async {
    if (_connection != null) {
      await _connection!.stop();
      print('SIGNALR: Disconnected');
    }
    _connection = null;
  }

  Future<void> dispose() async {
    await disconnect();
    if (!_locationController.isClosed) await _locationController.close();
    if (!_snapshotController.isClosed) await _snapshotController.close();
  }
}
