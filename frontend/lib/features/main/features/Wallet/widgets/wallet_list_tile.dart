import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';


class WalletListTile extends ConsumerWidget {
  final bool isDark;
  const WalletListTile({super.key, required this.isDark});

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final user = ref.read(UserNotifierStateProvider).value!.user!;
    return Row(
      children: [

        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Center(
            child: Icon(
              Icons.person,
              color: !isDark ? Colors.black : Colors.grey,
            ),
          ),
        ),
        SizedBox(width: 8),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Xin chào,',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      user.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 20),
                ],
              ),
            ],
          ),
        ),


        Row(
          children: [
            Icon(
              Icons.add_alert_rounded,
              color: Colors.white,
            ),
            SizedBox(width: 16),
            Icon(
              Icons.settings,
              color: Colors.white,
            ),
          ],
        ),
      ],
    );
  }
}
