import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/core/state/payment_notification_state.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class Header extends ConsumerWidget {
  final String userId;
  final int totalProductsInCart;
  final bool isDark;
  const Header({super.key, required this.userId, required this.totalProductsInCart, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final notificationCount = ref.watch(paymentNotificationCountProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6BCB).withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/logo.jpg',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Đảo Mèo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              Text(
                'Pet Store 🐱',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const Spacer(),
          ThemeToggle(),
          const SizedBox(width: 4),
          _buildNotificationBell(context: context, isDark: isDark, colors: colors, ref: ref, notificationCount: notificationCount),
        ],
      ),
    );
  }
}

Widget _buildNotificationBell({required BuildContext context, required bool isDark, required ColorScheme colors, required WidgetRef ref, required int notificationCount}) {
  return Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: isDark
          ? const Color(0xFF161B22)
          : const Color(0xFFF6F8FA),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isDark
            ? const Color(0xFF30363D)
            : const Color(0xFFD0D7DE),
      ),
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            ref.read(paymentNotificationCountProvider.notifier).reset();
            context.pushNamed(GoRouteNames.transactionWalletScreen);
          },
          icon: Icon(
            Icons.notifications_outlined,
            color: colors.onSurface,
            size: 20,
          ),
        ),
        if (notificationCount > 0)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                notificationCount > 9 ? '9+' : '$notificationCount',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
