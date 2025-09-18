import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/common/widgets/stepper_custom.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/cart_price_summary.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/checkout_button.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/voucher/voucher_apply_button.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/voucher/voucher_text_field.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/product_list_tile.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/voucher/voucher_title.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final TextEditingController _voucherController = TextEditingController();
  bool _isFetchingVoucherCode = false;

  @override
  void dispose() {
    _voucherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.read(UserNotifierStateProvider).value!.user!.id;
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final cart = ref.watch(CartStateAsyncNotifierProvider);
    final cartController = ref.read(CartStateAsyncNotifierProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6BCB).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: Color(0xFFFF6BCB),
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            const Text('Giỏ hàng', style: TextStyle(fontSize: 18)),
          ],
        ),
        centerTitle: true,
        actions: [ThemeToggle()],
      ),
      body: cart.when(
        data: (data) {
          if (data.cart.cartItems.isNotEmpty) {
            final cartItems = data.cart.cartItems;
            final cart = data.cart;
            final isUpdatingCart = data.isUpdatingCart;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Stack(
                children: [
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StepperCustom(currentStepper: 0, isDark: isDark),
                        const SizedBox(height: 8),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '${cartItems.length} sản phẩm',
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...List.generate(cartItems.length, (idx) {
                          final cart = cartItems[idx];
                          final product = cart.product;
                          final quantity = cart.quantity;
                          return ProductListTile(
                            product: product,
                            isDark: isDark,
                            quantity: quantity,
                            isUpdating: isUpdatingCart,
                          );
                        }),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF161B22)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF30363D)
                                    : const Color(0xFFE8ECF0),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? Colors.black.withValues(alpha: 0.2)
                                      : Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CartPriceSummary(isDark: isDark, cart: cart),
                                const SizedBox(height: 16),
                                CheckoutButton(isDark: isDark),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6BCB).withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: 56,
                      color: const Color(0xFFFF6BCB).withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Giỏ hàng trống',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hãy thêm sản phẩm yêu thích vào giỏ hàng',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }
        },
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'Lỗi khi lấy giỏ hàng',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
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
