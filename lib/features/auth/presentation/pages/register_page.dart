import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/widgets/app_button.dart';
import 'package:uber_eats/features/auth/presentation/bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final firstName = _firstNameCtrl.text.trim();
    final lastName = _lastNameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    if (!_formKey.currentState!.validate()) return;

    /// PHONE VALIDATION
    if (phone.isEmpty) {
      _showError('Phone number is required');
      return;
    }
    final normalizedPhone = phone.startsWith('0') ? phone.substring(1) : phone;

    final phoneRegex = RegExp(r'^\d{10}$');

    if (!phoneRegex.hasMatch(normalizedPhone)) {
      _showError('Enter a valid phone number');
      return;
    }

    final strongPasswordRegex = RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).+$');

    if (!strongPasswordRegex.hasMatch(password)) {
      _showError('Password must contain uppercase, lowercase and number');
      return;
    }

    print(
      json.encode({
        "email": email,
        "password": password,
        "firstName": firstName,
        "lastName": lastName,
        "phone": normalizedPhone,
      }),
    );

    context.read<AuthBloc>().add(
      RegisterUserRequested(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: normalizedPhone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated)
          context.go(AppConstants.homeRoute);

        if (state is UnverifiedUser)
          context.push(AppConstants.otpRoute);

        if (state is LoginFailure) {
          if (state.fieldErrors.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:         Text(state.message),
              backgroundColor: Colors.red.shade700,
              behavior:        SnackBarBehavior.floating,
            ));
          }
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  final fieldErrors = state is LoginFailure
                      ? state.fieldErrors
                      : <String, String>{};

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 32),

                      // ── Logo ─────────────────────────────────────────────
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Chill ',
                              style: TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: 'Eats',
                              style: TextStyle(
                                color: Colors.black,
                                background: Paint()..color = AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),
                      Text(
                        'Create Account',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Register to continue using Chill Eats.',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                      const SizedBox(height: 24),

                      // ── First name ────────────────────────────────────────
                      _FieldLabel('First Name'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _firstNameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDeco(
                          hint: 'John',
                          icon: Icons.person_outline,
                          isDark: isDark,
                          serverError: fieldErrors['firstName'],
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),

                      // ── Last name ─────────────────────────────────────────
                      _FieldLabel('Last Name'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _lastNameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDeco(
                          hint: 'Doe',
                          icon: Icons.person_outline,
                          isDark: isDark,
                          serverError: fieldErrors['lastName'],
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),

                      // ── Email ─────────────────────────────────────────────
                      _FieldLabel('Email'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: _inputDeco(
                          hint: 'your@email.com',
                          icon: Icons.alternate_email_sharp,
                          isDark: isDark,
                          serverError: fieldErrors['email'],
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!v.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // ── Phone number ──────────────────────────────────────
                      _FieldLabel('Phone Number'),
                      const SizedBox(height: 6),
                      _PhoneField(
                        ctrl: _phoneCtrl,
                        isDark: isDark,
                        serverError: fieldErrors['phoneNumber'],
                      ),
                      const SizedBox(height: 16),

                      // ── Password ──────────────────────────────────────────
                      _FieldLabel('Password'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: _inputDeco(
                          hint: 'Enter password',
                          icon: Icons.lock_outline,
                          isDark: isDark,
                          serverError: fieldErrors['password'],
                          suffix: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textGrey,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Password is required';
                          }
                          if (v.length < 8) {
                            return 'Must be at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),

                      // ── Submit ────────────────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: AppButton(
                          text: 'Register',
                          isLoading: isLoading,
                          onPressed: isLoading ? null : _submit,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Login link ────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account?',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => context.pop(),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco({
    required String hint,
    required IconData icon,
    required bool isDark,
    String? serverError,
    Widget? suffix,
  }) => InputDecoration(
    hintText: hint,
    errorText: serverError,
    prefixIcon: Icon(icon, color: AppColors.textGrey, size: 20),
    suffixIcon: suffix,
    filled: true,
    fillColor: isDark ? AppColors.darkCard : const Color(0xFFF5F5F5),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: isDark ? AppColors.darkBorder : const Color(0xFFE0E0E0),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
  );

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    ),
  );
}

// ── Phone field with flag + dial code ────────────────────────────────────────
class _PhoneField extends StatelessWidget {
  final TextEditingController ctrl;
  final bool isDark;
  final String? serverError;
  const _PhoneField({
    required this.ctrl,
    required this.isDark,
    this.serverError,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding:    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: serverError != null
                ? Colors.red
                : isDark
                ? AppColors.darkBorder
                : const Color(0xFFE0E0E0),
          ),
        ),
        child: Row(children: [
          // Flag + dial code — tap opens country picker
          GestureDetector(
            onTap: () {
              // context.push(AppConstants.countryPickerRoute);
            },
            child: const Row(children: [
              Text('🇳🇬', style: TextStyle(fontSize: 20)),
              SizedBox(width: 8),
              Text('+234',
                  style: TextStyle(
                      color:      AppColors.textGrey,
                      fontWeight: FontWeight.w600)),
              SizedBox(width: 4),
              Icon(Icons.arrow_drop_down, color: AppColors.textGrey),
              SizedBox(width: 8),
            ]),
          ),
          // Vertical divider
          Container(width: 1, height: 24,
              color: isDark ? AppColors.darkBorder : const Color(0xFFE0E0E0)),
          const SizedBox(width: 12),
          // Number input
          Expanded(
            child: TextFormField(
              controller:   ctrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText:         'Phone number',
                border:           InputBorder.none,
                enabledBorder:    InputBorder.none,
                focusedBorder:    InputBorder.none,
                filled:           false,
                isDense:          true,
                contentPadding:   EdgeInsets.symmetric(vertical: 14),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Phone is required';
                if (v.trim().length < 7) return 'Enter a valid phone number';
                return null;
              },
            ),
          ),
        ]),
      ),
      if (serverError != null) ...[
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text(serverError!,
              style: const TextStyle(color: Colors.red, fontSize: 12)),
        ),
      ],
    ]);
  }
}
