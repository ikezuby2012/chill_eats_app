import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(
    color: Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBorder
        : AppColors.lightBorder,
    thickness: 0.5,
    height: 1,
  );
}
