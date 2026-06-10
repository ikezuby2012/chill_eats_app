import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:uber_eats/features/userprofile/presentation/bloc/user_profile_bloc.dart";

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: BlocBuilder<UserProfileBloc, UserProfileState>(
          builder: (context, state) {
            if (state.status == UserProfileStatus.loading) {
              return const Center(child: CircularProgressIndicator(color: Colors.black));
            }

            final profileName = state.profile?.firstName ?? 'John Doe';

            return ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                // User Info Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: isDark ? Colors.grey[800] : const Color(0xFFE0E0E0),
                        child: Icon(Icons.person, size: 35, color: isDark ? Colors.white54 : Colors.grey[600]),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        profileName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                // Menu Interactive Elements Group
                _buildMenuTile(Icons.assignment_rounded, 'Orders', () => Navigator.pushNamed(context, '/orders'), isDark),
                _buildMenuTile(Icons.favorite, 'Your favourites', () {}, isDark),
                _buildMenuTile(Icons.stars_rounded, 'Restaurant Rewards', () {}, isDark),
                _buildMenuTile(Icons.wallet_rounded, 'Wallet', () {}, isDark),
                _buildMenuTile(Icons.card_giftcard_rounded, 'Send a gift', () {}, isDark),
                _buildMenuTile(
                  Icons.business_center_rounded,
                  'Business preferences',
                      () {},
                  isDark,
                  subtitle: 'Make work meals quicker and easier',
                  subtitleColor: const Color(0xFF00A36C),
                ),
                _buildMenuTile(Icons.help, 'Help', () {}, isDark),
                _buildMenuTile(Icons.label_rounded, 'Promotions', () => Navigator.pushNamed(context, '/promotions'), isDark),
                _buildMenuTile(
                  Icons.verified_user_rounded,
                  'Company Pass',
                      () {},
                  isDark,
                  subtitle: 'Join free for 1 month',
                  subtitleColor: const Color(0xFF00A36C),
                ),
                _buildMenuTile(Icons.motorcycle_rounded, 'Deliver with Chill eats', () {}, isDark),
                _buildMenuTile(Icons.settings, 'Settings', () => Navigator.pushNamed(context, '/settings'), isDark),

                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Text('About', style: TextStyle(color: Colors.grey, fontSize: 13)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap, bool isDark, {String? subtitle, Color? subtitleColor}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isDark ? Colors.white : const Color(0xFF222222), size: 22),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: subtitle != null ? Text(subtitle, style: TextStyle(color: subtitleColor ?? Colors.grey, fontSize: 12)) : null,
    );
  }
}
