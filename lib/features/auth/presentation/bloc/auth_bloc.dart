import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/models/app_user.dart';
import 'package:uber_eats/core/models/user_role.dart';
import 'package:uber_eats/core/notifications/notification_repository.dart';
import 'package:uber_eats/core/service/notification_service.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/checkout/data/datasource/payment_hub_datasource.dart';
import 'package:uber_eats/features/user/orders/data/datasource/order_hub_datasource.dart';
import 'package:uber_eats/features/user/orders/data/datasource/tracking_hub_data_source.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email, password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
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

class TokenRefreshFailed extends AuthEvent {}

class OtpLoginRequested extends AuthEvent {
  final String phone, otp;

  const OtpLoginRequested({required this.phone, required this.otp});

  @override
  List<Object> get props => [phone, otp];
}

class RegisterUserRequested extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phone;

  const RegisterUserRequested({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phone,
  });

  @override
  List<Object?> get props => [email, password, firstName, lastName, phone];
}

// State
enum AuthStatus {
  unauthenticated,
  sendingOtp,
  otpSent,
  verifyingOtp,
  authenticated,
  failure,
  UnverifiedUser,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final String? phone;
  final String? error;
  final bool canResend;
  final int resendCountdown;
  final AppUser? user;
  final String? message;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.phone,
    this.error,
    this.canResend = false,
    this.resendCountdown = 30,
    this.user,
    this.message,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? phone,
    String? error,
    bool? canResend,
    int? resendCountdown,
    AppUser? user,
    String? message,
  }) => AuthState(
    status: status ?? this.status,
    phone: phone ?? this.phone,
    error: error,
    canResend: canResend ?? this.canResend,
    resendCountdown: resendCountdown ?? this.resendCountdown,
    user: user ?? this.user,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [status, phone, error, canResend, resendCountdown];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final AppUser user;
  final String? message;

  const Authenticated(this.user, {this.message});

  UserRole get role => user.role;

  @override
  List<Object> get props => [user.id];
}

class Unauthenticated extends AuthState {
  final String? message;

  const Unauthenticated({this.message});

  @override
  List<Object?> get props => [message];
}

class UnverifiedUser extends AuthState {
  final String userId, contact, errorMsg;

  const UnverifiedUser({
    required this.userId,
    required this.contact,
    this.errorMsg = "",
  });

  @override
  List<Object?> get props => [userId, contact];
}

class LoginFailure extends AuthState {
  final String message;
  final Map<String, String> fieldErrors; // email, password, etc.

  const LoginFailure({required this.message, this.fieldErrors = const {}});

  @override
  List<Object> get props => [message, fieldErrors];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiClient _api;
  final FlutterSecureStorage _storage;
  final NotificationRepository _notificationRepository;
  final PaymentHubDataSource _hub;
  final OrderHubDataSource _orderHub;

  static const _tokenKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  AuthBloc({
    required ApiClient api,
    FlutterSecureStorage? storage,
    required NotificationRepository notificationRepository,
    required PaymentHubDataSource hub,
    required OrderHubDataSource orderHub,
    required TrackingHubDatasource trackingHub,
  }) : _api = api,
       _storage = storage ?? const FlutterSecureStorage(),
       _notificationRepository = notificationRepository,
       _hub = hub,
       _orderHub = orderHub,
       super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLogin);
    on<OtpLoginRequested>(_onOtpLogin);
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResendOtpEvent>(_onResendOtp);
    // on<LogoutEvent>((_, emit) => emit(const AuthState()));
    on<LogoutEvent>(_onLogout);
    on<SocialLoginEvent>(_onSocialLogin);
    on<RegisterUserRequested>(_onRegisterUser);
  }

  Future<void> _onAppStarted(AppStarted _, Emitter<AuthState> emit) async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || JwtDecoder.isExpired(token)) {
      final refresh = await _storage.read(key: _refreshKey);
      if (refresh == null) {
        emit(const Unauthenticated());
        return;
      }
      try {
        final resp = await _api.dio.post(
          '/auth/refresh',
          data: {'refreshToken': refresh},
        );

        final d = resp.data['data'];
        await _persist(d['accessToken'], d['refreshToken']);

        final String accessToken = d['accessToken'];
        await _hub.connect(AppConstants.actualUrl, accessToken);
        await _orderHub.connect(AppConstants.actualUrl, accessToken);


        emit(Authenticated(_buildUser(d)));
      } catch (_) {
        await _storage.deleteAll();
        emit(const Unauthenticated());
      }
    } else {
      final payload = JwtDecoder.decode(token);
      try {
        final resp = await _api.dio.get('/users/me');
        final d = resp.data['data'];
        final refreshToken = await _storage.read(key: _refreshKey) ?? '';

        await _hub.connect(AppConstants.actualUrl, token);
        await _orderHub.connect(AppConstants.actualUrl, token);
        // await _trackingHub.connect(baseUrl: AppConstants.actualUrl, token: token);

        emit(
          Authenticated(
            AppUser.fromTokenPayload(
              payload,
              accessToken: token,
              refreshToken: refreshToken,
              // fullName: d['fullName'],
              // profileImageUrl: d['profileImageUrl'],
            ),
          ),
        );
      } catch (_) {
        emit(
          Authenticated(
            AppUser.fromTokenPayload(
              payload,
              accessToken: token,
              refreshToken: await _storage.read(key: _refreshKey) ?? '',
            ),
          ),
        );
      }
    }
  }

  Future<void> _onLogin(LoginRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final resp = await _api.dio.post(
        '/auth/login',
        data: {'email': e.email, 'password': e.password},
      );

      if (resp.statusCode != 200 && resp.statusCode != 201) {
        final errMessage =
            resp.data["detail"] ??
            resp.data["message"] ??
            "something went wrong";
        emit(
          state.copyWith(status: AuthStatus.unauthenticated, error: errMessage),
        );
      }

      final status = resp.data['status'] as String;
      if (status.toLowerCase() == "success") {
        final message = resp.data['message'];
        final data = resp.data['data']?['user'];
        final accessToken = resp.data['data']?['token'];
        final refreshToken = resp.data['data']?['refreshToken'];

        await _persist(accessToken, refreshToken);

        final user = _buildUser(data);

        registerDeviceToken();
        await _hub.connect(AppConstants.actualUrl, accessToken);
        await _orderHub.connect(AppConstants.actualUrl, accessToken);
        // await _trackingHub.connect(baseUrl: AppConstants.actualUrl, token: accessToken);

        // authenticated
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            message: message,
          ),
        );
      }
    } on DioException catch (ex) {
      print(ex);
      final msg =
          ex.response?.data['detail'] ??
          ex.response?.data['message'] ??
          'OTP verification failed';
      emit(Unauthenticated(message: msg));
    }
  }

  Future<void> _onOtpLogin(OtpLoginRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final resp = await _api.dio.post(
        '/auth/verify-otp',
        data: {'phoneNumber': e.phone, 'otp': e.otp},
      );
      final d = resp.data['data'];
      await _persist(d['accessToken'], d['refreshToken']);
      emit(Authenticated(_buildUser(d)));
    } on DioException catch (ex) {
      final msg = ex.response?.data['message'] ?? 'OTP verification failed';
      emit(Unauthenticated(message: msg));
    }
  }

  Future<void> _onSendOtp(SendOtpEvent event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.sendingOtp));
    await Future.delayed(const Duration(seconds: 1));
    emit(
      state.copyWith(
        status: AuthStatus.otpSent,
        phone: event.phone,
        canResend: false,
        resendCountdown: 30,
      ),
    );
  }

  Future<void> _onLogout(LogoutEvent _, Emitter<AuthState> emit) async {
    try {
      // Tell server to invalidate the refresh token
      await _api.dio.post('/auth/logout');
    } catch (_) {
      /* fire-and-forget */
    }
    await _storage.deleteAll();
    unregisterDeviceToken();
    emit(const Unauthenticated());
  }

  Future<void> _onRefreshFailed(
    TokenRefreshFailed _,
    Emitter<AuthState> emit,
  ) async {
    await _storage.deleteAll();
    emit(
      const Unauthenticated(
        message: 'Your session expired. Please log in again.',
      ),
    );
  }

  Future<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    print("it hits verify otp");
    final currentState = state as UnverifiedUser;
    try {
      emit(state.copyWith(status: AuthStatus.verifyingOtp));

      final resp = await _api.dio.post(
        '/auth/verify-user',
        data: {'email': currentState.contact, 'otp': event.otp},
      );

      final status = resp.data['status'] as String;
      if (status.toLowerCase() == "success") {
        final message = resp.data['message'];
        final data = resp.data['data']?['user'];
        final accessToken = resp.data['data']?['token'];
        final refreshToken = resp.data['data']?['refreshToken'];

        await _persist(accessToken, refreshToken);

        final user = _buildUser(
          data,
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        // authenticated
        emit(Authenticated(user, message: message));
      }
    } on DioException catch (ex) {
      print(ex);
      final msg =
          ex.response?.data['detail'] ??
          ex.response?.data['message'] ??
          'OTP verification failed';
      emit(
        UnverifiedUser(
          userId: currentState.userId,
          contact: currentState.contact,
          errorMsg: msg,
        ),
      );
    }
  }

  Future<void> _onResendOtp(
    ResendOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.sendingOtp));
    await Future.delayed(const Duration(seconds: 1));
    emit(
      state.copyWith(
        status: AuthStatus.otpSent,
        canResend: false,
        resendCountdown: 30,
      ),
    );
  }

  Future<void> _onSocialLogin(
    SocialLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.sendingOtp));
    await Future.delayed(const Duration(seconds: 1));
    emit(state.copyWith(status: AuthStatus.authenticated));
  }

  Future<void> _persist(String access, String refresh) async {
    await _storage.write(key: _tokenKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  Future<void> _onRegisterUser(
    RegisterUserRequested e,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // print("it hits here");
      final resp = await _api.dio.post(
        '/auth/register',
        data: {
          'email': e.email,
          'firstName': e.firstName,
          'lastName': e.lastName,
          'Phone': e.phone,
          'password': e.password,
        },
      );

      // print(json.encode(resp.data));

      final status = resp.data['status'] as String;
      if (status.toLowerCase() == "success") {
        final d = resp.data['message'];
        final userObj = resp.data['data'];
        emit(
          UnverifiedUser(
            userId: userObj['id'],
            contact: userObj['email'] ?? userObj['phone'],
          ),
        );
      }
    } on DioException catch (ex) {
      print(ex);
      final msg = ex.response?.data['message'] ?? 'Registration failed';
      emit(Unauthenticated(message: msg));
    }
  }

  AppUser _buildUser(
    Map<String, dynamic> d, {
    String? accessToken,
    String? refreshToken,
  }) {
    return AppUser.fromTokenPayload(
      d,
      accessToken: accessToken ?? "",
      refreshToken: refreshToken ?? "",
      // fullName:        d['user']?['fullName'],
      // profileImageUrl: d['user']?['profileImageUrl'],
    );
  }

  Map<String, String> _extractFieldErrors(Failure failure) {
    if (failure is ValidationFailure && failure.detail != null) {
      try {
        return Map.fromEntries(
          failure.detail!.split('|').map((part) {
            final kv = part.split(':');
            return MapEntry(kv[0].trim(), kv.skip(1).join(':').trim());
          }),
        );
      } catch (_) {}
    }
    return {};
  }

  // Call this immediately after successful login
  Future<void> registerDeviceToken() async {
    final token = await NotificationService.instance.getToken();
    if (token == null) return;

    await _notificationRepository.registerDeviceToken(
      token: token,
      platform: Platform.isAndroid ? 'android' : 'ios',
    );

    // Re-register when FCM rotates the token
    NotificationService.instance.onTokenRefresh((newToken) {
      _notificationRepository.registerDeviceToken(
        token: newToken,
        platform: Platform.isAndroid ? 'android' : 'ios',
      );
    });
  }

  // Call this before clearing the session
  Future<void> unregisterDeviceToken() async {
    final token = await NotificationService.instance.getToken();
    if (token == null) return;
    await _notificationRepository.unregisterDeviceToken(token: token);
  }
}
