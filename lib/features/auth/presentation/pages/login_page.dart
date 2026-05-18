import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/widgets/app_button.dart';
import 'package:uber_eats/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uber_eats/features/auth/presentation/widgets/social_btn.dart';
import 'package:uber_eats/features/auth/presentation/widgets/tab_btn.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController(text: 'johndoe@gmail.com');
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _remember = false;
  bool _emailMode = true; // email vs phone

  @override void dispose() { _emailCtrl.dispose(); _passwordCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) context.go(AppConstants.homeRoute);
        if (state.status == AuthStatus.otpSent) context.go(AppConstants.otpRoute);
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                // Logo
                Row(children: [
                  RichText(text: TextSpan(
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    children: [
                      TextSpan(text: 'Uber ', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'Eats', style: TextStyle(
                        color: Colors.black,
                        background: Paint()..color = AppColors.primary,
                        fontWeight: FontWeight.w800,
                      )),
                    ],
                  )),
                ]),
                const SizedBox(height: 28),
                Text('Get Started now', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text('Sign up for a new account or log in to your existing one to seamlessly browse, explore, and order your favorite meals with Uber Eats.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5)),
                const SizedBox(height: 24),
                // Email / Phone toggle
                Row(children: [
                  TabBtn(label: 'Email', selected: _emailMode, onTap: () => setState(() => _emailMode = true)),
                  const SizedBox(width: 12),
                  TabBtn(label: 'Phone Number', selected: !_emailMode, onTap: () => setState(() => _emailMode = false)),
                ]),
                const SizedBox(height: 20),
                if (_emailMode) ...[
                  Text('Email', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person_outline, color: AppColors.textGrey, size: 20),
                      hintText: 'your@email.com',
                    ),
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  ),
                  const SizedBox(height: 16),
                  Text('Password', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textGrey, size: 20),
                      hintText: 'Enter your password',
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: AppColors.textGrey, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    GestureDetector(
                      onTap: () => setState(() => _remember = !_remember),
                      child: Row(children: [
                        Container(
                          width: 18, height: 18,
                          decoration: BoxDecoration(
                            color: _remember ? AppColors.primary : Colors.transparent,
                            border: Border.all(color: _remember ? AppColors.primary : AppColors.textGrey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: _remember ? const Icon(Icons.check, size: 12, color: Colors.black) : null,
                        ),
                        const SizedBox(width: 8),
                        Text('Remember me', style: Theme.of(context).textTheme.bodyMedium),
                      ]),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Forget Password?',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                  ]),
                ] else ...[
                  // Phone mode
                  GestureDetector(
                    onTap: () => context.push(AppConstants.countryPickerRoute),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkInput : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      child: const Row(children: [
                        Text('🇳🇬', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 8),
                        Text('+234', style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w600)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_drop_down, color: AppColors.textGrey),
                        SizedBox(width: 12),
                        Expanded(child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Phone number', border: InputBorder.none,
                            enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                            filled: false, isDense: true, contentPadding: EdgeInsets.zero,
                          ),
                        )),
                      ]),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => AppButton(
                    text: 'Login',
                    isLoading: state.status == AuthStatus.sendingOtp,
                    onPressed: () => context.read<AuthBloc>().add(
                      _emailMode
                          ? SocialLoginEvent('email')
                          : SendOtpEvent('phone'),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  const Expanded(child: Divider(color: AppColors.darkBorder)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Or Sign In With', style: Theme.of(context).textTheme.bodyMedium),
                  ),
                  const Expanded(child: Divider(color: AppColors.darkBorder)),
                ]),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: SocialBtn(
                    icon: Icons.apple, label: 'Apple',
                    onTap: () => context.read<AuthBloc>().add(SocialLoginEvent('apple')),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: SocialBtn(
                    icon: Icons.g_mobiledata_rounded, label: 'Google',
                    iconColor: Colors.blue,
                    onTap: () => context.read<AuthBloc>().add(SocialLoginEvent('google')),
                  )),
                ]),
                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text("Don't have an account? ", style: Theme.of(context).textTheme.bodyMedium),
                  GestureDetector(
                    onTap: () {},
                    child: const Text('Sign up',
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}