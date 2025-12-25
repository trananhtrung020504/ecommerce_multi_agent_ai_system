import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/core/config/app_config.dart';
import 'package:laptrinhdidong/core/services/socket_service.dart';
import 'package:laptrinhdidong/core/services/socket_events.dart';
import 'package:laptrinhdidong/core/state/payment_notification_state.dart';
import 'package:laptrinhdidong/core/storage/token_storage.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/main/features/Cart/screens/cart_screen.dart';
import 'package:laptrinhdidong/features/main/features/Home/screen/home_screen.dart';
import 'package:laptrinhdidong/features/main/features/Profile/screen/profile_screen.dart';
import 'package:laptrinhdidong/features/main/features/Search/screen/search_screen.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/controller/transaction_wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/screen/wallet_screen.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class MainScreen extends ConsumerStatefulWidget {
  final GoRouterState state;
  const MainScreen({super.key, required this.state});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  StreamSubscription<PaymentSuccessData>? _paymentSubscription;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSocket();
      _setupPaymentListener();
    });
  }

  void _setupPaymentListener() {
    _paymentSubscription?.cancel();
    final socketService = ref.read(socketServiceProvider);

    _paymentSubscription = socketService.onPaymentSuccess.listen((event) {
      ref.read(WalletControllerAsyncNotifierProvider.notifier).updateWallet(event.balanceAfter);
      ref.invalidate(WalletControllerAsyncNotifierProvider);
      ref.invalidate(GetTransactionFutureProvider);
      ref.read(paymentNotificationCountProvider.notifier).increment();
      print('[MainScreen] Wallet synchronized from payment:success. transactionCode=${event.transactionCode}');
    });
  }

  @override
  void dispose() {
    _paymentSubscription?.cancel();
    super.dispose();
  }


  Future<void> _initializeSocket() async {
    try {
      final socketService = ref.read(socketServiceProvider);


      if (socketService.isConnected) {
        print('[MainScreen] Socket already connected');
        return;
      }

      final user = ref.read(UserNotifierStateProvider).value?.user;
      final authToken = await TokenStorage.getAccessToken();

      if (user != null && authToken != null && authToken.isNotEmpty) {
        print('[MainScreen] Initializing socket for user: ${user.id}');
        print('[MainScreen] Socket URL: ${AppConfig.socketIOUrl}');
        await socketService.connect(
          serverUrl: AppConfig.socketIOUrl,
          userId: user.id,
          token: authToken,
        );
        print('[MainScreen]  Socket connected successfully');
      } else {
        print('[MainScreen]  Missing user or token for socket connection');
      }
    } catch (e) {
      print('[MainScreen]  Socket connection error: $e');
    }
  }

  int get currentIdx {
    final location = widget.state.matchedLocation;

    if (location.startsWith('/main/home')) return 0;
    if (location.startsWith('/main/wallet')) return 1;
    if (location.startsWith('/main/cart')) return 3;
    if (location.startsWith('/main/profile')) return 4;

    return 0;
  }

  List<Widget> get pages => [
    const HomeScreen(),
    const WalletScreen(),
    const SizedBox.shrink(),
    const CartScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.read(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: IndexedStack(index: currentIdx, children: pages),
      floatingActionButton: !isKeyboardOpen
          ? Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF6BCB).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FloatingActionButton(
                heroTag: UniqueKey(),
                backgroundColor: Colors.transparent,
                elevation: 0,
                hoverElevation: 0,
                focusElevation: 0,
                highlightElevation: 0,
                shape: const CircleBorder(),
                onPressed: () {},
                child: const Icon(Icons.add, color: Colors.white, size: 26),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: !isKeyboardOpen
          ? _buildGlassBottomBar(colors, isDark, context)
          : null,
    );
  }

  Widget _buildGlassBottomBar(
    ColorScheme colors,
    bool isDark,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: isDark
            ? const Color(0xFF161B22).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.9),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.4)
                : Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(5, (idx) {
                if (idx == 2) {
                  return const SizedBox(width: 48);
                }
                return _buildNavItem(
                  idx: idx,
                  colors: colors,
                  isDark: isDark,
                  context: context,
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int idx,
    required ColorScheme colors,
    required bool isDark,
    required BuildContext context,
  }) {
    final bool isActive = idx == currentIdx;
    final icons = [
      Icons.home_rounded,
      Icons.account_balance_wallet_rounded,
      Icons.add,
      Icons.shopping_bag_rounded,
      Icons.person_rounded,
    ];
    final labels = ['Trang chủ', 'Ví', '', 'Giỏ hàng', 'Tôi'];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        switch (idx) {
          case 0:
            context.goNamed(GoRouteNames.mainHome);
            break;
          case 1:
            context.goNamed(GoRouteNames.mainWallet);
            break;
          case 3:
            context.goNamed(GoRouteNames.mainCart);
            break;
          case 4:
            context.goNamed(GoRouteNames.mainProfile);
            break;
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isActive ? const LinearGradient(
            colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : null,
          color: isActive ? null : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icons[idx],
              size: 22,
              color: isActive
                  ? Colors.white
                  : isDark
                      ? const Color(0xFF8B949E)
                      : const Color(0xFF656D76),
            ),
            const SizedBox(height: 2),
            Text(
              labels[idx],
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive
                    ? Colors.white
                    : isDark
                        ? const Color(0xFF8B949E)
                        : const Color(0xFF656D76),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
