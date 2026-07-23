import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/features/user/checkout/data/repositories/payment_repository.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_event.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository _paymentRepository;

  PaymentBloc(this._paymentRepository) : super(PaymentState()) {
    on<PaymentCreateIntentEvent>(_onCreateIntent);
    on<PaymentConfirmEvent>(_onConfirm);
    on<PaymentGetMethodsEvent>(_onGetMethods);
    on<PaymentAttachMethodEvent>(_onAttachMethod);
    on<PaymentDetachMethodEvent>(_onDetachMethod);
    on<PaymentGetHistoryEvent>(_onGetHistory);
  }

  Future<void> _onCreateIntent(
    PaymentCreateIntentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading, clearError: true));

    final result = await _paymentRepository.createIntent(
      cartId: event.cartId,
      orderId: event.orderId,
      gatewayId: event.gatewayId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PaymentStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (intent) =>
          emit(state.copyWith(status: PaymentStatus.success, intent: intent)),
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
}
