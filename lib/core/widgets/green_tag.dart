import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class GreenTag extends StatelessWidget {
  final String text;
  const GreenTag(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.black, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }
}