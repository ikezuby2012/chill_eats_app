import 'package:flutter/material.dart';
enum AppToastType { success, error, warning, info }

/// A readable, theme-aware replacement for the default red [SnackBar].
///
/// Improvements over the stock snackbar:
/// - Larger body text (15sp) that's easy to read.
/// - A leading icon so the message type is instantly recognizable.
/// - A rounded card with a colored left accent bar per severity.
/// - Severity-driven colors instead of a flat red background.
/// - Optional inline action button.
///
/// Usage:
/// ```dart
/// AppSnackBar.of(context).show(
///   cartState.errorMessage ?? 'An error occurred',
///   type: AppToastType.error,
/// );
/// ```
class AppSnackBar {
  AppSnackBar._();

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
      BuildContext context,
      String message, {
        AppToastType type = AppToastType.info,
        String? actionLabel,
        VoidCallback? onAction,
        Duration duration = const Duration(seconds: 3),
      }) {
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: _AppSnackBarContent(
          message: message,
          type: type,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: duration,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }
}

class _AppSnackBarContent extends StatelessWidget {
  const _AppSnackBarContent({
    required this.message,
    required this.type,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final AppToastType type;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final palette = _Palette.of(type);

    final cardColor = isDark ? const Color(0xFF2A2A2E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subTextColor = isDark ? Colors.white70 : const Color(0xFF555555);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Colored accent bar
            Container(width: 4, decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            )),
            // Icon
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 14, bottom: 14),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(palette.icon, color: palette.accent, size: 18),
              ),
            ),
            // Message + optional action
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 10, top: 12, bottom: 12, right: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      palette.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (actionLabel != null && onAction != null) ...[
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: onAction,
                        child: Text(
                          actionLabel!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Dismiss handle
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton(
                icon: Icon(Icons.close, size: 16, color: subTextColor),
                onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
                visualDensity: VisualDensity.compact,
                splashRadius: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Palette {
  final Color accent;
  final IconData icon;
  final String label;
  const _Palette(this.accent, this.icon, this.label);

  static _Palette of(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return const _Palette(Color(0xFF16A34A), Icons.check_circle_rounded, 'Success');
      case AppToastType.error:
        return const _Palette(Color(0xFFDC2626), Icons.error_outline_rounded, 'Error');
      case AppToastType.warning:
        return const _Palette(Color(0xFFD97706), Icons.warning_amber_rounded, 'Warning');
      case AppToastType.info:
        return const _Palette(Color(0xFF2563EB), Icons.info_outline_rounded, 'Info');
    }
  }
}
