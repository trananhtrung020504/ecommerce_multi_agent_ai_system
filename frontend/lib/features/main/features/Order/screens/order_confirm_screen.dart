import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/common/widgets/stepper_custom.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Order/controller/order_controller.dart';
import 'package:laptrinhdidong/features/main/features/Order/typedef/order_response.dart';
import 'package:laptrinhdidong/features/main/features/Order/widgets/price_summary.dart';
import 'package:laptrinhdidong/features/main/features/Order/widgets/voucher_apply_button.dart';
import 'package:laptrinhdidong/features/main/features/Order/widgets/voucher_text_field.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/controller/transaction_wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller_async_notifier.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:laptrinhdidong/model/order/order_model.dart';

class OrderConfirmScreen extends ConsumerStatefulWidget {
  const OrderConfirmScreen({super.key});

  @override
  ConsumerState<OrderConfirmScreen> createState() => _OrderConfirmScreenState();
}

class _OrderConfirmScreenState extends ConsumerState<OrderConfirmScreen> {
  int _selectedShippingIdx = 2;
  final TextEditingController _voucherController = TextEditingController();
  bool _isFetchingVoucherCode = false;
  bool _isCreateOrder = false;

  void createOrder({required CartState cartState}) async {
    if (_isCreateOrder)
      return showSnackbarCustom(
        context: context,
        text: 'Đơn hàng đang được tạo, vui lòng chờ',
      );

    if (cartState.cart.shipping == null) {
      showSnackbarCustom(
        context: context,
        text: 'Vui lòng chọn phương thức vận chuyển',
      );
      return;
    }

    setState(() {
      _isCreateOrder = true;
    });

    final orderItems = cartState.cart.cartItems
        .map((item) =>
            {"productId": item.product.productId, "quantity": item.quantity})
        .toList();
    final result = await ref.read(OrderControllerProvider).createOrderResponse(
          shippingId: cartState.cart.shipping!.shippingId,
          voucher: cartState.cart.voucher?.voucherCode,
          orderItems: orderItems,
        );

    if (!mounted) return;
    setState(() {
      _isCreateOrder = false;
    });

    if (result is CreateOrderSuccess) {
      showSnackbarCustom(context: context, text: result.message);
      ref.invalidate(GetTransactionFutureProvider);
      ref.invalidate(WalletControllerAsyncNotifierProvider);
      context.goNamed(GoRouteNames.orderCompleteScreen);
    } else if (result is CreateOrderFailed) {
      showSnackbarCustom(context: context, text: result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final cartController = ref.read(CartStateAsyncNotifierProvider.notifier);
    final cartState = ref.watch(CartStateAsyncNotifierProvider).value!;
    final shippingMethodAsync = ref.watch(GetShippingMethodFutureProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            title: const Text(
              'Xác nhận thanh toán',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
            pinned: true,
            automaticallyImplyLeading: false,
            leading: IconButton(
              onPressed: () {
                cartController.restartShippingAndVoucher();
                context.pop();
              },
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StepperCustom(currentStepper: 1, isDark: isDark),
                  const SizedBox(height: 16),


                  _buildSectionTitle('Địa chỉ nhận hàng', colors),
                  const SizedBox(height: 8),
                  _buildStyledCard(
                    isDark: isDark,
                    colors: colors,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.location_on_rounded,
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Trần Anh Trung',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: colors.onSurface)),
                              const SizedBox(height: 4),
                              Text(
                                '624 Đường Âu Cơ, Quận Bình Tân | TP.HCM',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),


                  _buildSectionTitle('Phương thức vận chuyển', colors),
                  const SizedBox(height: 8),
                  shippingMethodAsync.when(
                    data: (state) {
                      if (state is GetShippingMethodSuccess) {
                        final shippingMethods = state.shipMethods;
                        return Column(
                          children:
                              List.generate(shippingMethods.length, (idx) {
                            final ship = shippingMethods[idx];
                            final isSelected = idx == _selectedShippingIdx;
                            return GestureDetector(
                              onTap: () {
                                _selectedShippingIdx = idx;
                                cartController.updateShipping(ship);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: isDark
                                      ? const Color(0xFF161B22)
                                      : Colors.white,
                                  border: Border.all(
                                    width: isSelected ? 2 : 1,
                                    color: isSelected
                                        ? const Color(0xFFFF6BCB)
                                        : isDark
                                            ? const Color(0xFF30363D)
                                            : const Color(0xFFE8ECF0),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: (idx == 0
                                                ? const Color(0xFF10B981)
                                                : const Color(0xFF3B82F6))
                                            .withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        idx == 0
                                            ? Icons.bolt_rounded
                                            : Icons.two_wheeler_rounded,
                                        color: idx == 0
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFF3B82F6),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ship.title,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: colors.onSurface,
                                            ),
                                          ),
                                          Text(
                                            ship.subTitle,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: colors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      ship.price == 0
                                          ? 'Miễn phí'
                                          : '${ship.price} xu',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: ship.price == 0
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFFF6BCB),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        );
                      }
                      return Text('Có lỗi xảy ra',
                          style: TextStyle(color: colors.onSurfaceVariant));
                    },
                    error: (error, _) => const SizedBox.shrink(),
                    loading: () => Center(
                      child: CircularProgressIndicator(
                        color: const Color(0xFFFF6BCB),
                        strokeWidth: 2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),


                  _buildSectionTitle('Phương thức thanh toán', colors),
                  const SizedBox(height: 8),
                  _buildStyledCard(
                    isDark: isDark,
                    colors: colors,
                    selected: true,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFF59E0B).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.paid_rounded,
                              color: Color(0xFFF59E0B), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Thanh toán bằng xu',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: colors.onSurface)),
                              Text('Phí giao dịch 0 đồng',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: colors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                            ),
                          ),
                          child: const Icon(Icons.check_rounded,
                              color: Colors.white, size: 16),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),


                  _buildSectionTitle('Mã giảm giá', colors),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      VoucherTextField(
                        voucherController: _voucherController,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 8),
                      VoucherApplyButton(
                        onTap: () async {
                          _isFetchingVoucherCode = true;
                          setState(() {});
                          await cartController.applyVoucher(
                            code: _voucherController.text.trim(),
                            context: context,
                          );
                          _isFetchingVoucherCode = false;
                          setState(() {});
                        },
                        isDark: isDark,
                        isFetchingVoucher: _isFetchingVoucherCode,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  Divider(color: isDark ? const Color(0xFF21262D) : const Color(0xFFE8ECF0)),
                  const SizedBox(height: 16),

                  PriceSummary(isDark: isDark, cart: cartState.cart),

                  const SizedBox(height: 20),


                  _buildSectionTitle('Tóm tắt đơn hàng', colors),
                  const SizedBox(height: 8),
                  _buildStyledCard(
                    isDark: isDark,
                    colors: colors,
                    child: Row(
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 18, color: colors.onSurfaceVariant),
                        const SizedBox(width: 8),
                        Text('Sản phẩm ',
                            style: TextStyle(
                                fontSize: 13, color: colors.onSurface)),
                        Text('(${cartState.cart.cartItems.length})',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFFF6BCB))),
                        const Spacer(),
                        Text(cartState.cart.afterPrice.toVND(),
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),


                  GestureDetector(
                    onTap: () async => createOrder(cartState: cartState),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFFFF6BCB).withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _isCreateOrder
                          ? const Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle_outline_rounded,
                                    color: Colors.white, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Xác nhận đơn hàng',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildSectionTitle(String title, ColorScheme colors) {
  return Text(
    title,
    style: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    ),
  );
}

Widget _buildStyledCard({
  required bool isDark,
  required ColorScheme colors,
  required Widget child,
  bool selected = false,
}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      color: isDark ? const Color(0xFF161B22) : Colors.white,
      border: Border.all(
        width: selected ? 2 : 1,
        color: selected
            ? const Color(0xFFFF6BCB)
            : isDark
                ? const Color(0xFF30363D)
                : const Color(0xFFE8ECF0),
      ),
    ),
    child: child,
  );
}
