import 'package:intl/intl.dart';

extension NullableStringExtension on String? {
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;

  bool get isNotNullOrEmpty => !isNullOrEmpty;
}

extension DateTimeExtensions on DateTime {
  /// 18 Aug, 2026
  String get readableDate => DateFormat('dd MMM, yyyy').format(this);

  /// 18 Aug, 2026 2:35 PM
  String get readableDateTime => DateFormat('dd MMM, yyyy h:mm a').format(this);

  /// Aug 18, 2026
  String get shortDate => DateFormat('MMM dd, yyyy').format(this);

  /// Tuesday, 18 Aug 2026
  String get fullDate => DateFormat('EEEE, dd MMM yyyy').format(this);
}

extension NullableDateTimeExtensions on DateTime? {
  /// Returns '' when null.
  String get readableDate =>
      this == null ? '' : DateFormat('dd MMM, yyyy').format(this!);

  /// Returns '' when null.
  String get readableDateTime =>
      this == null ? '' : DateFormat('dd MMM, yyyy h:mm a').format(this!);
}
