import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/widgets/app_button.dart';
import 'package:uber_eats/core/widgets/app_divider.dart';
import 'package:uber_eats/features/cart/presentation/bloc/cart_bloc.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});
  @override State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _cardCtrl = TextEditingController(text: '4321655478999900');
  final _expiryCtrl = TextEditingController(text: '10/30');
  final _cvvCtrl = TextEditingController(text: '180');
  bool _remember = true;
  bool _processing = false;

  @override void dispose() { _cardCtrl.dispose(); _expiryCtrl.dispose(); _cvvCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: isDark ? AppColors.darkCard : AppColors.lightBorder, shape: BoxShape.circle),
            child: const Icon(Icons.arrow_back_ios_new, size: 14),
          ),
        ),
        title: const Text('Payment'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            width: 36, height: 36,
            decoration: BoxDecoration(color: isDark ? AppColors.darkCard : AppColors.lightCard, shape: BoxShape.circle),
            child: const Icon(Icons.notifications_outlined, size: 18),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Card Number', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: _cardCtrl,
            keyboardType: TextInputType.number,
            style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 14, letterSpacing: 1.5),
            decoration: InputDecoration(
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  width: 32, height: 22,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.red, Colors.orange]),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Center(child: Text('MC', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Expiration Date', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(controller: _expiryCtrl,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  decoration: const InputDecoration(hintText: 'MM/YY')),
            ])),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('CVV', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(controller: _cvvCtrl, obscureText: true,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  decoration: const InputDecoration(hintText: '•••')),
            ])),
          ]),
          const SizedBox(height: 16),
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
              const Text('Remember me', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 32),
          // Order summary card
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) => Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(children: [
                for (final item in state.items) Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Text('${item.quantity}× ${item.foodItem.name}',
                        style: const TextStyle(fontSize: 13)),
                    const Spacer(),
                    Text('\$${item.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                ),
                const AppDivider(),
                const SizedBox(height: 8),
                Row(children: [
                  const Text('Delivery', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                  const Spacer(),
                  Text(state.deliveryFee == 0 ? 'Free' : '\$${state.deliveryFee.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const Spacer(),
                  Text('\$${state.total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.primary)),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 32),
          AppButton(
            text: _processing ? 'Processing...' : 'Save',
            isLoading: _processing,
            onPressed: () async {
              setState(() => _processing = true);
              await Future.delayed(const Duration(seconds: 2));
              if (mounted) {
                setState(() => _processing = false);
                context.read<CartBloc>().add(ClearCartEvent());
                context.push(AppConstants.trackingRoute);
              }
            },
          ),
        ]),
      ),
    );
  }
}
