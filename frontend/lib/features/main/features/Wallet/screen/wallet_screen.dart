import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/controller/transaction_wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/typedef/transaction_wallet_response.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/widgets/transaction_wallet_history.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/widgets/wallet_icon_handle.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/widgets/wallet_list_tile.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.read(UserNotifierStateProvider).value!.user;
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final wallet = ref.watch(WalletControllerAsyncNotifierProvider);
    final transactionWallets = ref.watch(GetTransactionFutureProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: wallet.when(
        data: (state) {
          final wallet = state.wallet;
          return RefreshIndicator(
            color: const Color(0xFFFF6BCB),
            onRefresh: () async {},
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  title: const Text('Ví của bạn', style: TextStyle(fontSize: 18)),
                  centerTitle: true,
                  actions: [ThemeToggle()],
                  floating: true,
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6BCB).withValues(alpha: 0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              WalletListTile(isDark: isDark),
                              const SizedBox(height: 16),
                              Text(
                                'Số dư hiện tại',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                wallet.money.toVND(),
                                style: const TextStyle(
                                  fontSize: 28,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 24),
                              WalletIconHandle(isDark: isDark),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),


                        transactionWallets.when(
                          data: (data) {
                            if (data is GetTransactionWalletSuccess) {
                              final transactions = data.transactions;
                              return TransactionWalletHistory(
                                isDark: isDark,
                                transactions: transactions,
                              );
                            } else if (data is GetTransactionWalletFailed) {
                              final message = data.message;
                              return Center(child: Text(message));
                            }
                            return const SizedBox.shrink();
                          },
                          error: (error, _) => const SizedBox.shrink(),
                          loading: () => Center(
                            child: CircularProgressIndicator(
                              color: const Color(0xFFFF6BCB),
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          );
        },
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 48, color: colors.onSurfaceVariant),
              const SizedBox(height: 12),
              Text('Đã có lỗi xảy ra', style: TextStyle(color: colors.onSurfaceVariant)),
            ],
          ),
        ),
        loading: () => Center(
          child: CircularProgressIndicator(
            color: const Color(0xFFFF6BCB),
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }
}
