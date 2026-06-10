import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  final String id;
  final String menuItemId;
  final String name;         // snapshot at add-time
  final String? imageUrl;
  final double unitPrice;    // snapshot at add-time — may differ from live menu
  final int quantity;        // 1–20 enforced by server and client
  final String? notes;

  const CartItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    this.notes,
  });

  double get lineTotal => unitPrice * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    // Safely extract the nested MenuItem relation data
    final menuItemJson = json['menuItem'] as Map<String, dynamic>?;

    return CartItem(
      id: json['id'] as String? ?? '',
      menuItemId: json['menuItemId'] as String? ?? '',

      // Pull name directly or fallback to nested relation if server flattened it
      name: json['name'] as String? ?? menuItemJson?['name'] as String? ?? 'Unknown Item',

      // Pull the image URL safely out of the nested MenuItem object
      imageUrl: json['imageUrl'] as String? ?? menuItemJson?['imageUrl'] as String?,

      // Convert incoming C# decimal numbers safely into a Dart double
      unitPrice: (json['unitPrice'] as num? ?? menuItemJson?['price'] as num? ?? 0.0).toDouble(),

      quantity: json['quantity'] as int? ?? 1,
      notes: json['notes'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, menuItemId, quantity, notes];
}
