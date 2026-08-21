import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/features/user/checkout/data/datasource/payment_hub_datasource.dart';
import 'package:uber_eats/features/user/checkout/data/repositories/payment_repository.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_event.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_state.dart';

import '../../data/entities/payment_confirmation_dto.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository _paymentRepository;
  final PaymentHubDataSource _hub;

  static const _callbackBase =
      'https://b263-102-90-133-194.ngrok-free.app/payment/callback';
  static const _cancelBase =
      'https://b263-102-90-133-194.ngrok-free.app/payment/cancel';

  static const _maxPolls = 5;
  static const _pollInterval = Duration(seconds: 2);

  PaymentBloc(this._paymentRepository, this._hub) : super(PaymentState()) {
    _hub.onPaymentSucceeded((data) {
      add(
        PaymentWebSocketSucceeded(
          orderId: data['orderId'] as String,
          paymentId: data['paymentId'] as String,
          amount: (data['amount'] as num).toDouble(),
        ),
      );
    });

    _hub.onPaymentFailed((data) {
      add(PaymentWebSocketFailed(reason: data['reason'] as String));
    });

    // Bloc event handlers
    on<PaymentCreateIntentEvent>(_onCreateIntent);
    on<PaymentConfirmEvent>(_onConfirm);
    on<PaymentGetMethodsEvent>(_onGetMethods);
    on<PaymentAttachMethodEvent>(_onAttachMethod);
    on<PaymentDetachMethodEvent>(_onDetachMethod);
    on<PaymentGetHistoryEvent>(_onGetHistory);
    on<PaymentCallbackReceived>(_onCallbackReceived);
    on<PaymentCancelled>(_onCancelled);
    on<PaymentWebSocketSucceeded>(_onWebSocketSucceeded);
    on<PaymentWebSocketFailed>(_onWebSocketFailed);
  }

  Future<void> _onCreateIntent(
    PaymentCreateIntentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading, clearError: true));

    final result = await _paymentRepository.createIntent(
      orderId: event.orderId,
      gatewayId: event.gatewayId,
    );

    await result.fold(
      (failure) async {
        if (emit.isDone) return;

        emit(
          state.copyWith(
            status: PaymentStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (intent) async {
        // Subscribe to updates for this payment only
        await _hub.subscribeToPayment(intent.paymentId);

        if (emit.isDone) return;

        emit(state.copyWith(status: PaymentStatus.success, intent: intent));
      },
    );
  }

  Future<void> _onConfirm(
    PaymentConfirmEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.confirming, clearError: true));

    final result = await _paymentRepository.confirmPayment(
      paymentId: event.paymentId,
      customerNotes: event.customerNotes,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PaymentStatus.confirmingFailure,
          errorMessage: failure.message,
        ),
      ),
      (confirmation) => emit(
        state.copyWith(
          status: PaymentStatus.confirmingSuccess,
          confirmation: confirmation,
        ),
      ),
    );
  }

  Future<void> _onGetMethods(
    PaymentGetMethodsEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading, clearError: true));

    final result = await _paymentRepository.getPaymentMethods(
      gatewayId: event.gatewayId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PaymentStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (methods) => emit(
        state.copyWith(status: PaymentStatus.success, paymentMethods: methods),
      ),
    );
  }

  Future<void> _onAttachMethod(
    PaymentAttachMethodEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading, clearError: true));

    final result = await _paymentRepository.attachPaymentMethod(
      paymentMethodToken: event.paymentMethodToken,
      gatewayId: event.gatewayId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PaymentStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (method) => emit(
        state.copyWith(status: PaymentStatus.success, attachedMethod: method),
      ),
    );
  }

  Future<void> _onDetachMethod(
    PaymentDetachMethodEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading, clearError: true));

    final result = await _paymentRepository.detachPaymentMethod(
      methodId: event.methodId,
      gatewayId: event.gatewayId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PaymentStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: PaymentStatus.success,
          detachedMethodId: event.methodId,
        ),
      ),
    );
  }

  Future<void> _onGetHistory(
    PaymentGetHistoryEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading, clearError: true));

    final result = await _paymentRepository.getPaymentHistory(
      page: event.page,
      pageSize: event.pageSize,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PaymentStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (paginated) => emit(
        state.copyWith(
          status: PaymentStatus.success,
          paymentHistory: paginated,
        ),
      ),
    );
  }

  Future<void> _onCallbackReceived(
    PaymentCallbackReceived event,
    Emitter<PaymentState> emit,
  ) async {
    final url = event.url;
    final paymentId = state.intent?.paymentId;

    // Only act on the success callback URL — ignore all other navigations
    if (!url.startsWith(_callbackBase)) return;
    if (paymentId == null) return;

    // Already verifying — ignore duplicate callbacks
    if (state.isVerifying) return;

    emit(state.copyWith(status: PaymentStatus.verifying, clearError: true));

    // Poll GET /payments/{paymentId}/status up to _maxPolls times
    for (int i = 0; i < _maxPolls; i++) {
      final result = await _paymentRepository.getPaymentStatus(Id: paymentId);

      final succeeded = result.fold((_) => false, (status) {
        if (status.status == "Succeeded") {
          emit(
            state.copyWith(
              status: PaymentStatus.verified,
              confirmation: PaymentConfirmationDto(
                paymentId: status.id,
                orderId: status.orderId,
                status: status.status,
                paymentReference: status.gatewayReference,
                amount: status.amount,
                currency: "NGN",
                paidAt: status.updatedAt ?? DateTime.now(),
              ),
            ),
          );
          return true;
        }

        if (status.status.toLowerCase() == "failed") {
          emit(
            state.copyWith(
              status: PaymentStatus.verifyFailed,
              errorMessage: 'Payment was not successful. Please try again.',
            ),
          );
          return true; // stop polling
        }

        return false; // still processing — keep polling
      });

      if (succeeded) return;

      // Wait before next poll — but bail if BLoC is closed
      await Future.delayed(_pollInterval);
    }

    // All polls exhausted without a terminal status
    emit(
      state.copyWith(
        status: PaymentStatus.verifyFailed,
        errorMessage:
            'Payment verification timed out. '
            'If you were charged, please contact support.',
      ),
    );
  }

  void _onWebSocketSucceeded(
    PaymentWebSocketSucceeded event,
    Emitter<PaymentState> emit,
  ) {
    emit(
      state.copyWith(
        status: PaymentStatus.verified,
        confirmation: PaymentConfirmationDto(
          paymentId: event.paymentId,
          orderId: event.orderId,
          status: "",
          paymentReference: event.paymentRef ?? "",
          amount: event.amount,
          currency: "NGN",
        ),
      ),
    );
  }

  void _onWebSocketFailed(
    PaymentWebSocketFailed event,
    Emitter<PaymentState> emit,
  ) {
    emit(
      state.copyWith(
        status: PaymentStatus.verifyFailed,
        errorMessage: event.reason,
      ),
    );
  }

  void _onCancelled(PaymentCancelled event, Emitter<PaymentState> emit) =>
      emit(state.copyWith(status: PaymentStatus.cancelled, clearError: true));

  @override
  Future<void> close() async {
    await _hub.disconnect();
    return super.close();
  }
}
