import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

/// A reusable loading widget for Chill Eats.
///
/// Supports three usage modes:
/// 1. **Full-screen overlay** — pass [overlay: true] (or use [AppLoader.overlay]
///    constructor) and drop it on top of your [Scaffold] body via a [Stack].
/// 2. **Minimized / inline** — the default constructor renders a compact
///    spinner + optional label, sized via [size]. Ideal inside buttons,
///    cards, or anywhere you need a small inline indicator.
/// 3. **Stack child** — identical to the overlay but without the barrier,
///    useful when a parent already manages the stack layout.
///
/// Example (stack overlay):
/// ```dart
/// Stack(children: [
///   yourContent,
///   if (isLoading) const AppLoader.overlay(),
/// ]);
/// ```
///
/// Example (minimized inline):
/// ```dart
/// const AppLoader(size: 24, label: 'Sending OTP…');
/// ```
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.size = 28,
    this.strokeWidth = 3,
    this.label,
    this.color,
    this.labelStyle,
    this.background,
    this.padding = const EdgeInsets.all(16),
  }) : overlay = false,
       barrier = false,
       barrierColor = Colors.black54;

  /// Full-screen overlay with an optional dimmed barrier. Place as the last
  /// child of a [Stack] to block interaction while loading.
  const AppLoader.overlay({
    super.key,
    this.size = 36,
    this.strokeWidth = 4,
    this.label,
    this.color,
    this.labelStyle,
    this.barrier = true,
    this.barrierColor = Colors.black54,
    this.padding = const EdgeInsets.all(24),
  }) : overlay = true,
       background = null;

  /// Stack child without a barrier — lets the parent control layering while
  /// still showing a centered spinner (e.g. over a map or camera preview).
  const AppLoader.stack({
    super.key,
    this.size = 36,
    this.strokeWidth = 4,
    this.label,
    this.color,
    this.labelStyle,
    this.background,
    this.padding = const EdgeInsets.all(24),
  }) : overlay = true,
       barrier = false,
       barrierColor = Colors.black54;

  final double size;
  final double strokeWidth;
  final String? label;
  final Color? color;
  final TextStyle? labelStyle;
  final bool overlay;
  final bool barrier;
  final Color barrierColor;
  final Color? background;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indicatorColor = color ?? AppColors.primary;

    final core = _LoaderCore(
      size: size,
      strokeWidth: strokeWidth,
      color: indicatorColor,
      label: label,
      labelStyle: labelStyle,
      theme: theme,
      padding: padding,
    );

    if (!overlay) return core;

    return Positioned.fill(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          color: barrier ? barrierColor : null,
          alignment: Alignment.center,
          child: background != null
              ? Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: core,
                )
              : core,
        ),
      ),
    );
  }
}

class _LoaderCore extends StatelessWidget {
  const _LoaderCore({
    required this.size,
    required this.strokeWidth,
    required this.color,
    required this.label,
    required this.labelStyle,
    required this.theme,
    required this.padding,
  });

  final double size;
  final double strokeWidth;
  final Color color;
  final String? label;
  final TextStyle? labelStyle;
  final ThemeData theme;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 260,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            "assets/animations/Spoon_Loader.json",
            width: 130,
            height: 130,
            repeat: true,
            fit: BoxFit.contain,
            delegates: LottieDelegates(
              values: [
                ValueDelegate.color(
                  const ['Shape Layer 1', '**'],
                  value: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Text(
            label ?? "Loading...",
            textAlign: TextAlign.center,
            style: labelStyle ??
                theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),

          const SizedBox(height: 8),

          Text(
            "Please wait while we process your request.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Convenience wrapper for the common "show/hide loader over the current
/// screen" pattern. Renders nothing when [isLoading] is false, so you can
/// drop it as the last child of a [Stack] without conditional checks.
class LoaderLayer extends StatelessWidget {
  const LoaderLayer({
    super.key,
    required this.isLoading,
    this.label,
    this.barrierColor = Colors.black54,
  });

  final bool isLoading;
  final String? label;
  final Color barrierColor;

  @override
  Widget build(BuildContext context) {
    if (!isLoading) return const SizedBox.shrink();
    return AppLoader.overlay(label: label, barrierColor: barrierColor);
  }
}
