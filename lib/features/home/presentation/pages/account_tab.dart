import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/theme_bloc.dart';
import 'package:uber_eats/core/widgets/app_button.dart';

import '../../../../core/theme/app_theme.dart';

class AccountTab extends StatelessWidget {
  const AccountTab();

  @override
  Widget build(BuildContext context) => const _ProfilePage();
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'J',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'John Doe',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'johndoe@gmail.com',
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, color: AppColors.primary),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final item in [
            ('Orders', Icons.receipt_long_outlined),
            ('Saved Addresses', Icons.location_on_outlined),
            ('Payment Methods', Icons.credit_card_outlined),
            ('Notifications', Icons.notifications_outlined),
            ('Help & Support', Icons.help_outline),
          ]) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: Icon(item.$2, color: AppColors.primary),
                title: Text(item.$1),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: AppColors.textGrey,
                ),
                onTap: () {},
              ),
            ),
          ],
          const SizedBox(height: 8),
          // Theme toggle
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(14),
            ),
            child: BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, s) => ListTile(
                leading: Icon(
                  s.isDark ? Icons.light_mode : Icons.dark_mode,
                  color: AppColors.primary,
                ),
                title: Text(s.isDark ? 'Light Mode' : 'Dark Mode'),
                trailing: Switch(
                  value: s.isDark,
                  onChanged: (_) =>
                      context.read<ThemeBloc>().add(ToggleThemeEvent()),
                  activeColor: AppColors.primary,
                ),
              ),
            ),
          ),
          AppButton(
            text: 'Log Out',
            backgroundColor: AppColors.error,
            textColor: Colors.white,
            onPressed: () => context.go(AppConstants.loginRoute),
          ),
        ],
      ),
    );
  }
}