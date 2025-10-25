import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/controller/transaction_wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/type_def/wallet_response.dart';
import 'package:laptrinhdidong/features/test/screen/deposit_web_view.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/screen/zalopay_qr_payment_screen.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:laptrinhdidong/web_view_test_screen.dart';

class DepositScreen extends ConsumerStatefulWidget {
  final String userId;
  const DepositScreen({super.key, required this.userId});

  @override
  ConsumerState<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends ConsumerState<DepositScreen> {
  int _currentIdx = 0;
  final TextEditingController _depositController = TextEditingController();

  Future<void> _depositHandle() async {
    final amount = int.parse(_depositController.text.trim().replaceAll('.', ''));

    if (_currentIdx == 0) {

      final createCheckoutSession = await ref
          .read(WalletControllerProvider)
          .createVNPAYPaymentSessionController(
            amount: amount,
            type: "deposit",
          );

      if (createCheckoutSession is CreateVNPAYPaymentSessionSuccess) {
        final paymentUrl = createCheckoutSession.paymentUrl;
        final initialUri = Uri.parse(paymentUrl);
        final paymentResponse = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) {
              return WebViewTestScreen(initialUri: initialUri);
            },
          ),
        );

        final success = paymentResponse['success'];
        final transactionId = paymentResponse['transactionId'];
        final balanceAfter = paymentResponse['balanceAfter'];

        if (success == 'true') {
          ref
              .read(WalletControllerAsyncNotifierProvider.notifier)
              .updateWallet(int.parse(balanceAfter));
          ref.invalidate(GetTransactionFutureProvider);
          ref.invalidate(WalletControllerAsyncNotifierProvider);

          if (!mounted) return;
          context.pop();
        } else {
          ref
              .read(WalletControllerAsyncNotifierProvider.notifier)
              .updateWallet(balanceAfter);
          if (!mounted) return;
          context.pushReplacementNamed(
            GoRouteNames.depositFailedScreen,
            pathParameters: {"transactionId": transactionId},
          );
        }
      }
    } else if (_currentIdx == 1) {

      final createCheckoutSession = await ref
          .read(WalletControllerProvider)
          .createZALOPayPaymentSessionController(
            amount: amount,
            type: "deposit",
          );

      if (createCheckoutSession is CreateZALOPayPaymentSessionSuccess) {
        final orderUrl = createCheckoutSession.orderUrl;
        final transactionCode = createCheckoutSession.transactionCode;


        if (!mounted) return;

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ZaloPayQRPaymentScreen(
              orderUrl: orderUrl,
              transactionCode: transactionCode,
              amount: amount,
            ),
          ),
        ).then((_) {

          ref.invalidate(GetTransactionFutureProvider);
          ref.invalidate(WalletControllerAsyncNotifierProvider);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text('Nạp tiền', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF161B22) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? const Color(0xFF30363D) : const Color(0xFFE8ECF0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.2)
                          : Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phương thức thanh toán',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(2, (idx) {
                        final isSelected = _currentIdx == idx;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (_currentIdx == idx) return;
                              setState(() {
                                _currentIdx = idx;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: EdgeInsets.only(right: idx == 0 ? 8 : 0),
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: isSelected
                                    ? const LinearGradient(
                                        colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                                      )
                                    : null,
                                color: isSelected
                                    ? null
                                    : isDark
                                        ? const Color(0xFF21262D)
                                        : const Color(0xFFF6F8FA),
                                border: isSelected
                                    ? null
                                    : Border.all(
                                        color: isDark ? const Color(0xFF30363D) : const Color(0xFFD0D7DE),
                                      ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.asset(
                                      idx == 0 ? 'assets/vnpaylogo.jpg' : 'assets/zalopaylogo.png',
                                      width: 24,
                                      height: 24,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    idx == 0 ? 'VNPay' : 'ZaloPay',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: isSelected
                                          ? Colors.white
                                          : colors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 24),


                    TextField(
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      controller: _depositController,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        CurrencyInputFormatter(),
                      ],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixText: 'xu',
                        suffixStyle: TextStyle(
                          color: const Color(0xFFFF6BCB),
                          fontWeight: FontWeight.w600,
                        ),
                        label: Text(
                          'Số tiền cần nạp',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        hintText: '0',
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? const Color(0xFF30363D) : const Color(0xFFD0D7DE),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? const Color(0xFF30363D) : const Color(0xFFD0D7DE),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFFF6BCB), width: 1.5),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),


                    GestureDetector(
                      onTap: () async {
                        if (_depositController.text.isEmpty) {
                          return showSnackbarCustom(
                            context: context,
                            text: 'Vui lòng nhập số tiền muốn nạp',
                          );
                        }
                        await _depositHandle();
                      },
                      child: Container(
                        height: 50,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF6BCB).withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'Nạp tiền',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/deposit_banner.jpg',
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
