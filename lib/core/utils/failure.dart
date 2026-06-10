import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
  @override List<Object?> get props => [message];
}

class ServerFailure    extends Failure { const ServerFailure(super.message); }
class NetworkFailure   extends Failure { const NetworkFailure(super.message); }
class AuthFailure      extends Failure { const AuthFailure(super.message); }

class ValidationFailure extends Failure {
  final String? detail;
  const ValidationFailure(super.message, {this.detail});
  @override List<Object?> get props => [message, detail];
}

/// Returned when POST /cart/items gets a 409 cross-restaurant conflict
class CartConflictFailure extends Failure {
  final String existingRestaurantName;
  final String incomingMenuItemId;
  final String incomingRestaurantId;

  const CartConflictFailure({
    required String message,
    required this.existingRestaurantName,
    required this.incomingMenuItemId,
    required this.incomingRestaurantId,
  }) : super(message);

  @override
  List<Object> get props => [message, existingRestaurantName, incomingMenuItemId, incomingRestaurantId];
}

class NotFoundFailure  extends Failure { const NotFoundFailure(super.message); }
class UnknownFailure   extends Failure { const UnknownFailure(super.message); }
