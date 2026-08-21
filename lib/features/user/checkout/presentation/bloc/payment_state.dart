import 'package:equatable/equatable.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_confirmation_dto.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_history_dto.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_intent_dto.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_method_dto.dart';

enum PaymentStatus {
  initial,
  loading,
  success,
  failure,
  confirming,
  confirmingSuccess,
  confirmingFailure,

  monnifyReady,       // checkoutUrl received — open WebView
  verifying,          // callback intercepted — polling backend
  verified,           // backend confirmed payment succeeded
  verifyFailed,       // backend says payment failed
  cancelled,          // user closed WebView
}

class PaymentState extends Equatable {
  final PaymentStatus status;
  final String? errorMessage;
  final PaymentIntentDto? intent;
  final PaymentConfirmationDto? confirmation;
  final List<PaymentMethodDto>? paymentMethods;
  final PaymentMethodDto? attachedMethod;
  final String? detachedMethodId;
  final PaginatedData<PaymentHistoryDto>? paymentHistory;

  const PaymentState({
    this.status = PaymentStatus.initial,
    this.errorMessage,
    this.intent,
    this.confirmation,
    this.paymentMethods,
    this.attachedMethod,
    this.detachedMethodId,
    this.paymentHistory,
  });

  bool get isLoading => status == PaymentStatus.loading;
  bool get isConfirming => status == PaymentStatus.confirming;
  bool get isSuccess => status == PaymentStatus.success;
  bool get isFailure => status == PaymentStatus.failure;
  bool get isConfirmingSuccess => status == PaymentStatus.confirmingSuccess;
  bool get isConfirmingFailure => status == PaymentStatus.confirmingFailure;

  bool get hasIntent => intent != null;
  bool get hasConfirmation => confirmation != null;
  bool get hasPaymentMethods => paymentMethods?.isNotEmpty ?? false;
  bool get hasAttachedMethod => attachedMethod != null;
  bool get hasDetachedMethod => detachedMethodId != null;
  bool get hasPaymentHistory => paymentHistory?.Data?.isNotEmpty ?? false;

  bool get isMonnifyReady  => status == PaymentStatus.monnifyReady;
  bool get isVerifying     => status == PaymentStatus.verifying;
  bool get isVerified      => status == PaymentStatus.verified;
  bool get isVerifyFailed  => status == PaymentStatus.verifyFailed;
  bool get isCancelled     => status == PaymentStatus.cancelled;

  PaymentState copyWith({
    PaymentStatus? status,
    String? errorMessage,
    bool clearError = false,
    PaymentIntentDto? intent,
    PaymentConfirmationDto? confirmation,
    List<PaymentMethodDto>? paymentMethods,
    PaymentMethodDto? attachedMethod,
    String? detachedMethodId,
    PaginatedData<PaymentHistoryDto>? paymentHistory,
  }) =>
      PaymentState(
        status: status ?? this.status,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
        intent: intent ?? this.intent,
        confirmation: confirmation ?? this.confirmation,
        paymentMethods: paymentMethods ?? this.paymentMethods,
        attachedMethod: attachedMethod ?? this.attachedMethod,
        detachedMethodId: detachedMethodId ?? this.detachedMethodId,
        paymentHistory: paymentHistory ?? this.paymentHistory,
      );

  @override
  List<Object?> get props => [
    status,
    errorMessage,
    intent,
    confirmation,
    paymentMethods,
    attachedMethod,
    detachedMethodId,
    paymentHistory,
  ];
}