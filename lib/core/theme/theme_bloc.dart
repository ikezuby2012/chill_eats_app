import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Events
abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object?> get props => [];
}

class ThemeLoaded extends ThemeEvent {}
class ToggleThemeEvent extends ThemeEvent {}
class ThemeToggled extends ThemeEvent {}

// class SetThemeEvent extends ThemeEvent {
//   final ThemeMode mode;
//
//   SetThemeEvent(this.mode);
//
//   @override
//   List<Object?> get props => [mode];
// }

class ThemeModeSet extends ThemeEvent {
  final ThemeMode mode;
  const ThemeModeSet(this.mode);
  @override List<Object> get props => [mode];
}

// State
class ThemeState extends Equatable {
  final ThemeMode mode;

  const ThemeState({this.mode = ThemeMode.dark});

  bool get isDark => mode == ThemeMode.dark ||
      (mode == ThemeMode.system &&
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark);

  ThemeState copyWith({ThemeMode? themeMode}) =>
      ThemeState(mode: themeMode ?? this.mode);

  @override
  List<Object?> get props => [mode];
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final FlutterSecureStorage _storage;

  static const _storageKey = 'theme_mode'; // 'dark' | 'light' | 'system'

  ThemeBloc({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        super(const ThemeState()) {
    on<ThemeLoaded>   (_onLoaded);
    on<ThemeToggled>  (_onToggled);
    on<ThemeModeSet>  (_onSet);
  }

  // ── ThemeLoaded ─────────────────────────────────────────────────────────────
  // Read stored preference on cold start. Default to dark if never set.
  Future<void> _onLoaded(ThemeLoaded _, Emitter<ThemeState> emit) async {
    final stored = await _storage.read(key: _storageKey);
    emit(ThemeState(mode: _parse(stored)));
  }

  // ── ThemeToggled ────────────────────────────────────────────────────────────
  // Flip between dark ↔ light. If on system, treat current brightness as
  // the baseline so the toggle always feels correct to the user.
  Future<void> _onToggled(ThemeToggled _, Emitter<ThemeState> emit) async {
    final next = state.isDark ? ThemeMode.light : ThemeMode.dark;
    await _storage.write(key: _storageKey, value: _serialise(next));
    emit(ThemeState(mode: next));
  }

  // ── ThemeModeSet ────────────────────────────────────────────────────────────
  Future<void> _onSet(ThemeModeSet event, Emitter<ThemeState> emit) async {
    await _storage.write(key: _storageKey, value: _serialise(event.mode));
    emit(ThemeState(mode: event.mode));
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────
  static ThemeMode _parse(String? value) => switch (value) {
    'light'  => ThemeMode.light,
    'system' => ThemeMode.system,
    _        => ThemeMode.dark, // default and 'dark'
  };

  static String _serialise(ThemeMode mode) => switch (mode) {
    ThemeMode.light  => 'light',
    ThemeMode.system => 'system',
    _                => 'dark',
  };
}

