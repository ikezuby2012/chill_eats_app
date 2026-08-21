import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/widgets/app_snackbar.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_bloc.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_event.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_state.dart';
import 'package:uber_eats/features/user/checkout/presentation/pages/order_confirmed_screen.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MonnifyWebView extends StatefulWidget {
  final String checkoutUrl;
  final String paymentReference;

  const MonnifyWebView({
    super.key,
    required this.checkoutUrl,
    required this.paymentReference,
  });

  @override
  State<MonnifyWebView> createState() => _MonnifyWebViewState();
}

class _MonnifyWebViewState extends State<MonnifyWebView> {
  late final WebViewController _controller;
  bool _pageLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _pageLoading = true),
          onPageFinished: (_) => setState(() => _pageLoading = false),

          // ── Intercept every URL navigation ──────────────────────────────
          onNavigationRequest: (req) {
            // Dispatch the URL to the BLoC — it decides if it's a callback
            context.read<PaymentBloc>().add(PaymentCallbackReceived(req.url));

            // If this is the callback URL, don't actually load it in the
            // WebView — let the BLoC handle it and pop back to the app
            if (req.url.startsWith(
              'https://b263-102-90-133-194.ngrok-free.app/payment/callback',
            )) {
              context.read<PaymentBloc>().add(
                PaymentCallbackReceived(req.url),
              );
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },

          onWebResourceError: (error) {
            context.read<PaymentBloc>().add(const PaymentCancelled());
            if (mounted) Navigator.of(context).pop();
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  Future<bool> _onWillPop() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel payment?'),
        content: const Text(
          'Are you sure you want to leave? Your payment will not be processed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      context.read<PaymentBloc>().add(PaymentCancelled());
    }
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listenWhen: (previous, current) =>
      previous.status != current.status,
      listener: (context, state) {
        if (state.status == PaymentStatus.verified) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<PaymentBloc>(),
                child: OrderConfirmedScreen(
                  orderId: state.confirmation!.orderId,
                  paymentReference: state.confirmation!.paymentReference,
                ),
              ),
            ),
          );
        }

        if (state.status == PaymentStatus.failure) {
          AppSnackBar.show(
            context,
            state.errorMessage ?? "Payment verification failed.",
            type: AppToastType.error,
          );
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: !state.isVerifying,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop || state.isVerifying) return;

            final shouldLeave = await _onWillPop();
            if (shouldLeave && context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              automaticallyImplyLeading: false,
              title: const Text(
                'Secure Payment',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              leading: IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  color: Color(0xFF1A1A1A),
                ),
                onPressed: state.isVerifying
                    ? null
                    : () async {
                  final shouldLeave = await _onWillPop();

                  if (shouldLeave && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Secure',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: Stack(
              children: [
                WebViewWidget(controller: _controller),

                if (_pageLoading)
                  const LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: Colors.transparent,
                    color: Color(0xFF1A1A1A),
                  ),

                if (state.isVerifying)
                  Container(
                    color: Colors.white.withOpacity(0.94),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 20),
                          Text(
                            'Confirming your payment...',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Please wait, do not close this screen.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
