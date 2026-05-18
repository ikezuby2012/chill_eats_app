import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class SummaryRow extends StatelessWidget {
  final String label, value;
  final bool bold;

  const SummaryRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
          fontSize: bold ? 15 : 13,
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: bold ? 16 : 13,
          color: bold ? AppColors.primary : null,
        ),
      ),
    ],
  );
}
