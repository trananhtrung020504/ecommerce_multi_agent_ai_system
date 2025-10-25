import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/controller/transaction_wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/typedef/transaction_wallet_response.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/model/transaction_wallet/transaction_wallet_model.dart';

class TransactionWalletScreen extends ConsumerStatefulWidget {
  const TransactionWalletScreen({super.key});

  @override
  ConsumerState<TransactionWalletScreen> createState() =>
      _TransactionWalletScreenState();
}

class _TransactionWalletScreenState
    extends ConsumerState<TransactionWalletScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 4, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final transactionWallets = ref.watch(GetTransactionFutureProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6BCB).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.notifications_rounded, color: Color(0xFFFF6BCB), size: 18),
                ),
                const SizedBox(width: 8),
                const Text('Thông báo', style: TextStyle(fontSize: 18)),
              ],
            ),
            centerTitle: true,
            bottom: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              labelColor: const Color(0xFFFF6BCB),
              unselectedLabelColor: colors.onSurfaceVariant,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
              indicatorColor: const Color(0xFFFF6BCB),
              indicatorWeight: 3,
              indicatorPadding: const EdgeInsets.symmetric(horizontal: 8),
              tabs: const [
                Tab(text: 'Tất cả'),
                Tab(text: 'Đơn hàng'),
                Tab(text: 'Nạp tiền'),
                Tab(text: 'Hệ thống'),
              ],
            ),
          ),
          SliverFillRemaining(
            child: transactionWallets.when(
              data: (data) {
                if (data is GetTransactionWalletSuccess) {
                  final transactionModel = data.transactions;
                  final allItems = parseTransactionGroup(transactionModel);
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildTransactionList(allItems, colors, isDark),
                      _buildTransactionList(
                        allItems.where((t) => t.type == 'order' || t.type == 'purchase').toList(),
                        colors, isDark,
                      ),
                      _buildTransactionList(
                        allItems.where((t) => t.type == 'DEPOSIT').toList(),
                        colors, isDark,
                      ),
                      _buildTransactionList(
                        allItems.where((t) => t.type != 'order' && t.type != 'purchase' && t.type != 'DEPOSIT').toList(),
                        colors, isDark,
                      ),
                    ],
                  );
                }
                return Center(child: Text('Không có thông báo', style: TextStyle(color: colors.onSurfaceVariant)));
              },
              error: (error, _) => Center(
                child: Text('Lỗi khi lấy thông báo', style: TextStyle(color: colors.onSurfaceVariant)),
              ),
              loading: () => Center(
                child: CircularProgressIndicator(
                  color: const Color(0xFFFF6BCB),
                  strokeWidth: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildTransactionList(
  List<TransactionWalletItem> transactions,
  ColorScheme colors,
  bool isDark,
) {
  if (transactions.isEmpty) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.onSurfaceVariant.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 40,
              color: colors.onSurfaceVariant.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có thông báo nào',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  return ListView.builder(
    padding: const EdgeInsets.all(16),
    physics: const BouncingScrollPhysics(),
    itemCount: transactions.length,
    itemBuilder: (context, idx) {
      final transaction = transactions[idx];
      final isPositive = transaction.type == 'DEPOSIT';

      final iconData = transaction.type == 'DEPOSIT'
          ? Icons.add_circle_rounded
          : transaction.type == 'order' || transaction.type == 'purchase'
              ? Icons.shopping_bag_rounded
              : Icons.info_rounded;

      final iconColor = transaction.type == 'DEPOSIT'
          ? const Color(0xFF10B981)
          : transaction.type == 'order' || transaction.type == 'purchase'
              ? const Color(0xFFFF6BCB)
              : const Color(0xFF3B82F6);

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161B22) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? const Color(0xFF30363D) : const Color(0xFFE8ECF0),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(iconData, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.type == 'DEPOSIT' ? 'Nạp tiền' : transaction.type == 'order' || transaction.type == 'purchase' ? 'Mua hàng' : 'Hệ thống',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Số dư sau: ${transaction.balanceAfter.toVND()}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isPositive
                  ? '+${transaction.amount.toVND()}'
                  : '-${transaction.amount.toVND()}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isPositive
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      );
    },
  );
}
