import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class WalletIconHandle extends ConsumerWidget {
  final bool isDark;
  const WalletIconHandle({super.key, required this.isDark});

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final user = ref.read(UserNotifierStateProvider).value!.user;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildIconWallet(
          icon: Icons.add_card_sharp,
          title: 'Nạp tiền',
          isDark: isDark,
          onTap: () {
            context.pushNamed(
              GoRouteNames.depositScreen,
              pathParameters: {"userId": user!.id},
            );
          },
        ),
        _buildIconWallet(
          icon: Icons.send,
          title: 'Chuyển tiền',
          isDark: isDark,
          onTap: () {},
        ),
        _buildIconWallet(
          icon: Icons.history,
          title: 'Lịch sử',
          isDark: isDark,
          onTap: () {},
        ),
        _buildIconWallet(
          icon: Icons.qr_code,
          title: 'Quét mã',
          isDark: isDark,
          onTap: () {},
        ),
      ],
    );
  }
}

Widget _buildIconWallet({
  required IconData icon,
  required String title,
  required bool isDark,
  required VoidCallback onTap,
}) {
  return Material(
    clipBehavior: Clip.antiAlias,
    shape: const CircleBorder(),
    color: Colors.transparent,

    child: InkWell(
      onTap: onTap,
      customBorder: CircleBorder(),
      child: Ink(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 9,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
