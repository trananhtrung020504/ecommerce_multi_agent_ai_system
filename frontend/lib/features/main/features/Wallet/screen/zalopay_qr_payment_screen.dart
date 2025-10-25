import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/core/services/socket_service.dart';
import 'package:laptrinhdidong/core/services/socket_events.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/controller/transaction_wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/typedef/transaction_wallet_response.dart';
import 'package:laptrinhdidong/model/transaction_wallet/transaction_wallet_model.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'dart:async';

class ZaloPayQRPaymentScreen extends ConsumerStatefulWidget {
  final String orderUrl;
  final String transactionCode;
  final int amount;

  const ZaloPayQRPaymentScreen({
    super.key,
    required this.orderUrl,
    required this.transactionCode,
    required this.amount,
  });

  @override
  ConsumerState<ZaloPayQRPaymentScreen> createState() =>
      _ZaloPayQRPaymentScreenState();
}

class _ZaloPayQRPaymentScreenState
    extends ConsumerState<ZaloPayQRPaymentScreen> {
  bool _isPaid = false;
  bool _isChecking = false;
  late StreamSubscription<PaymentSuccessData> _paymentSubscription;
  Timer? _autoCheckTimer;

  @override
  void initState() {
    super.initState();
    _setupPaymentListener();
    _startAutoCheckTimer();
  }


  void _setupPaymentListener() {
    print('[ZaloPay] Setting up socket payment listener...');
    final socketService = ref.read(socketServiceProvider);
    print(' Socket connected: ${socketService.isConnected}');
    print(' Listening for transactionCode: ${widget.transactionCode}');

    _paymentSubscription = socketService.onPaymentSuccess.listen(
      (PaymentSuccessData paymentEvent) {
        print(' Payment event received: ${paymentEvent.transactionCode}');


        if (paymentEvent.transactionCode == widget.transactionCode) {
          print(' Matched transaction code! Showing success dialog...');
          _handlePaymentSuccess(paymentEvent);
        } else {
          print(' Transaction code mismatch. Expected: ${widget.transactionCode}, Got: ${paymentEvent.transactionCode}');
        }
      },
      onError: (error) {
        print(' Payment listener error: $error');
      },
    );
  }


  void _startAutoCheckTimer() {
    _autoCheckTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (_isPaid) {
        _autoCheckTimer?.cancel();
        return;
      }

      print(' Auto-checking payment status...');
      await _checkPaymentStatus(silent: true);
    });
  }

  void _handlePaymentSuccess(PaymentSuccessData paymentEvent) {
    if (_isPaid) return;

    setState(() => _isPaid = true);
    _autoCheckTimer?.cancel();


    if (paymentEvent.balanceAfter > 0) {
      ref
          .read(WalletControllerAsyncNotifierProvider.notifier)
          .updateWallet(paymentEvent.balanceAfter);
    }


    if (mounted) {
      _showSuccessDialog();
    }
  }

  Future<void> _checkPaymentStatus({bool silent = false}) async {
    if (_isChecking || _isPaid) return;

    setState(() => _isChecking = true);

    try {

      ref.invalidate(GetTransactionFutureProvider);


      final transactionResult = await ref.read(GetTransactionFutureProvider.future);


      if (transactionResult is GetTransactionWalletSuccess) {
        final transactionModel = transactionResult.transactions;


        final allTransactions = transactionModel.transactionGroups
            .expand((group) => group.transactionItems)
            .toList();


        TransactionWalletItem? paidTransaction;
        try {
          paidTransaction = allTransactions.firstWhere((t) =>
              t.type == 'DEPOSIT' &&
              t.transactionCode == widget.transactionCode);
        } catch (e) {
          paidTransaction = null;
        }

        if (paidTransaction != null) {

          _handlePaymentSuccess(
            PaymentSuccessData(
              transactionCode: paidTransaction.transactionCode ?? paidTransaction.transactionWalletId,
              amount: paidTransaction.amount,
              transactionNo: paidTransaction.transactionWalletId,
              balanceAfter: paidTransaction.balanceAfter,
              paidAt: paidTransaction.paidAt.toIso8601String(),
              type: paidTransaction.type,
            ),
          );
        } else {
          if (!silent && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Chưa phát hiện thanh toán. Vui lòng thử lại.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  void _showSuccessDialog() {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Color(0xFF10B981),
                    size: 50,
                  ),
                ),
                const SizedBox(height: 20),


                Text(
                  'Thanh toán thành công!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),


                Text(
                  'Ví của bạn đã được cập nhật. Bạn có thể tiếp tục nạp tiền hoặc quay lại.',
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),


                Row(
                  children: [

                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF21262D)
                                : const Color(0xFFF6F8FA),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isDark
                                    ? const Color(0xFF30363D)
                                    : const Color(0xFFD0D7DE),
                              ),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            context.goNamed(GoRouteNames.mainWallet);
                          },
                          child: Text(
                            'Ví',
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),


                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A84FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            context.pop();

                          },
                          child: const Text(
                            'Nạp tiếp',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _paymentSubscription.cancel();
    _autoCheckTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text('Thanh toán ZaloPay'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: widget.orderUrl,
                    version: QrVersions.auto,
                    size: 256,
                    gapless: false,
                    errorCorrectionLevel: QrErrorCorrectLevel.H,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Colors.black,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 32),


                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0D1117)
                        : const Color(0xFFF6F8FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF30363D)
                          : const Color(0xFFD0D7DE),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hướng dẫn thanh toán',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildInstruction(
                        '1.',
                        'Quét mã QR bằng ứng dụng ZaloPay',
                        colors,
                      ),
                      const SizedBox(height: 8),
                      _buildInstruction(
                        '2.',
                        'Xác nhận và hoàn tất thanh toán',
                        colors,
                      ),
                      const SizedBox(height: 8),
                      _buildInstruction(
                        '3.',
                        'Ví của bạn sẽ được cập nhật tự động',
                        colors,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),


                if (_isChecking)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(colors.primary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Đang kiểm tra...',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  )
                else if (_isPaid)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF10B981),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Thanh toán thành công!',
                        style: TextStyle(
                          color: const Color(0xFF10B981),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.pending,
                        color: Color(0xFFFFA500),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Chờ xác nhận thanh toán...',
                        style: TextStyle(
                          color: const Color(0xFFFFA500),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),


                if (!_isPaid)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A84FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isChecking ? null : _checkPaymentStatus,
                      child: Text(
                        _isChecking ? 'Đang kiểm tra...' : 'Tôi đã thanh toán xong',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                if (!_isPaid) const SizedBox(height: 12),


                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0xFF21262D)
                          : const Color(0xFFF6F8FA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF30363D)
                              : const Color(0xFFD0D7DE),
                        ),
                      ),
                    ),
                    onPressed: () => context.pop(),
                    child: Text(
                      'Quay lại',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstruction(String number, String text, ColorScheme colors) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
