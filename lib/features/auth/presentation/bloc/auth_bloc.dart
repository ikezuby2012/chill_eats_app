import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SendOtpEvent extends AuthEvent {
  final String phone;
  SendOtpEvent(this.phone);
  @override
  List<Object?> get props => [phone];
}

class VerifyOtpEvent extends AuthEvent {
  final String otp;
  VerifyOtpEvent(this.otp);
  @override
  List<Object?> get props => [otp];
}

class ResendOtpEvent extends AuthEvent {}

class LogoutEvent extends AuthEvent {}

class SocialLoginEvent extends AuthEvent {
  final String provider; // 'apple', 'google', 'email'
  SocialLoginEvent(this.provider);
  @override
  List<Object?> get props => [provider];
}

// State
enum AuthStatus {
  unauthenticated,
  sendingOtp,
  otpSent,
  verifyingOtp,
  authenticated,
  failure
}

class AuthState extends Equatable {
  final AuthStatus status;
  final String? phone;
  final String? error;
  final bool canResend;
  final int resendCountdown;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.phone,
    this.error,
    this.canResend = false,
    this.resendCountdown = 30,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? phone,
    String? error,
    bool? canResend,
    int? resendCountdown,
  }) =>
      AuthState(
        status: status ?? this.status,
        phone: phone ?? this.phone,
        error: error,
        canResend: canResend ?? this.canResend,
        resendCountdown: resendCountdown ?? this.resendCountdown,
      );

  @override
  List<Object?> get props =>
      [status, phone, error, canResend, resendCountdown];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState()) {
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResendOtpEvent>(_onResendOtp);
    on<LogoutEvent>((_, emit) => emit(const AuthState()));
    on<SocialLoginEvent>(_onSocialLogin);
  }

  Future<void> _onSendOtp(
      SendOtpEvent event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.sendingOtp));
    await Future.delayed(const Duration(seconds: 1));
    emit(state.copyWith(
      status: AuthStatus.otpSent,
      phone: event.phone,
      canResend: false,
      resendCountdown: 30,
    ));
  }

  Future<void> _onVerifyOtp(
      VerifyOtpEvent event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.verifyingOtp));
    await Future.delayed(const Duration(seconds: 1));
    // Mock: any 4-digit code works
    if (event.otp.length == 4) {
      emit(state.copyWith(status: AuthStatus.authenticated));
    } else {
      emit(state.copyWith(
        status: AuthStatus.otpSent,
        error: 'Invalid OTP. Please try again.',
      ));
    }
  }

  Future<void> _onResendOtp(
      ResendOtpEvent event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.sendingOtp));
    await Future.delayed(const Duration(seconds: 1));
    emit(state.copyWith(
      status: AuthStatus.otpSent,
      canResend: false,
      resendCountdown: 30,
    ));
  }

  Future<void> _onSocialLogin(
      SocialLoginEvent event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.sendingOtp));
    await Future.delayed(const Duration(seconds: 1));
    emit(state.copyWith(status: AuthStatus.authenticated));
  }
}
