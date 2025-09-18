import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/Order/controller/order_status_notifier_controller.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class TabBarViewCustom extends ConsumerStatefulWidget {
  final int idx;

  const TabBarViewCustom({super.key, required this.idx});

  @override
  ConsumerState<TabBarViewCustom> createState() => _TabBarViewCustomState();
}

class _TabBarViewCustomState extends ConsumerState<TabBarViewCustom> {
  final List<String> statusList = [
    'pending',
    'confirmed',
    'shipping',
    'delivered',
    'cancelled',
  ];
  late String status;

  @override
  void initState() {
    print('Idx ${widget.idx}');
    status = statusList[widget.idx];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;
    final orders = ref.watch(OrderStatusNotifierControllerProvider(status));

    return orders.when(
      data: (data) {
        final orders = data.orders;

        if (orders.isEmpty) {
          return _buildEmptyState(context, colors, isDark);
        }

        return RefreshIndicator(
          onRefresh: _refreshOrders,
          backgroundColor: isDark ? const Color(0xFF161B22) : Colors.white,
          color: const Color(0xFFFF6BCB),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: ListView.builder(
            padding: EdgeInsets.only(bottom: 30),
            itemCount: orders.length,
            itemBuilder: (context, orderIdx) {
              final order = orders[orderIdx];
              return Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                padding: EdgeInsets.only(
                  left: 12,
                  right: 12,
                  top: 16,
                  bottom: 12,
                ),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF161B22) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: isDark
                      ? Border.all(color: const Color(0xFF30363D).withValues(alpha: 0.6))
                      : null,
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.storefront_outlined,
                          color: colors.onSurface,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'The Ordinary',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: colors.onSurface,
                          ),
                        ),
                        Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6BCB).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _buildGetStatus(idx: widget.idx),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFFF6BCB),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14),
                    Column(
                      children: order.orderItems.map((orderItem) {
                        return Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: CachedNetworkImage(
                                    imageUrl: orderItem.productItem.image,
                                    fit: BoxFit.cover,
                                    width: 85,
                                    height: 85,
                                    placeholder: (context, url) => Container(
                                      color: colors.surfaceVariant,
                                      child: Center(
                                        child: CircularProgressIndicator(strokeWidth: 1),
                                      ),
                                    ),
                                    fadeInCurve: Curves.easeInOut,
                                    fadeInDuration: const Duration(milliseconds: 500),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            orderItem.productItem.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: colors.onSurface,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                '${orderItem.productItem.gender} • ${orderItem.productItem.size}',
                                                style: TextStyle(
                                                  color: colors.onSurfaceVariant,
                                                  fontSize: 10,
                                                ),
                                              ),
                                              Spacer(),
                                              Text(
                                                'x${orderItem.quantity}',
                                                style: TextStyle(
                                                  color: colors.onSurfaceVariant,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        orderItem.productItem.price.toVND(),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFFFF6BCB),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 14),
                          ],
                        );
                      }).toList(),
                    ),

                    Divider(
                      color: colors.outlineVariant.withValues(alpha: 0.3),
                      height: 12,
                      thickness: 0.5,
                    ),

                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Tổng số tiền ',
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '(${order.orderItems.length} sản phẩm): ',
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          order.totalAmount.toVND(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFFF6BCB),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: List.generate(2, (idx) {
                        final isReviewBtn = idx == 0;
                        final btnLabel = isReviewBtn ? 'Xem đánh giá' : 'Mua lại';

                        return Container(
                          margin: EdgeInsets.only(left: idx == 0 ? 0 : 10),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isReviewBtn ? colors.outlineVariant : const Color(0xFFFF6BCB),
                            ),
                            color: isReviewBtn ? Colors.transparent : const Color(0xFFFF6BCB).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            btnLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isReviewBtn ? colors.onSurfaceVariant : const Color(0xFFFF6BCB),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              );
            },
          ),
          ),
        );
      },
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _buildErrorState(context, colors, isDark, error),
    );
  }

  Widget _buildEmptyState(BuildContext context, ColorScheme colors, bool isDark) {
    return RefreshIndicator(
      onRefresh: _refreshOrders,
      backgroundColor: isDark ? const Color(0xFF161B22) : Colors.white,
      color: const Color(0xFFFF6BCB),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.folder_outlined,
                  size: 80,
                  color: colors.outlineVariant.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 20),
                Text(
                  'Chưa có đơn hàng',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Thêm sản phẩm vào giỏ hàng và thanh toán để xem đơn hàng tại đây',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                GestureDetector(
                  onTap: _refreshOrders,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6BCB).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFFF6BCB),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.refresh_outlined,
                          size: 18,
                          color: const Color(0xFFFF6BCB),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Làm mới',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFF6BCB),
                          ),
                        ),
                      ],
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

  Widget _buildErrorState(BuildContext context, ColorScheme colors, bool isDark, Object error) {
    return RefreshIndicator(
      onRefresh: _refreshOrders,
      backgroundColor: isDark ? const Color(0xFF161B22) : Colors.white,
      color: const Color(0xFFFF6BCB),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: colors.error.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 20),
                Text(
                  'Có lỗi xảy ra',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Vui lòng kiểm tra kết nối mạng và thử lại',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                GestureDetector(
                  onTap: _refreshOrders,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6BCB).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFFF6BCB),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.refresh_outlined,
                          size: 18,
                          color: const Color(0xFFFF6BCB),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Thử lại',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFF6BCB),
                          ),
                        ),
                      ],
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

  Future<void> _refreshOrders() async {
    await ref.refresh(OrderStatusNotifierControllerProvider(status).future);
  }

  String _buildGetStatus({required int idx}) {
    switch (idx) {
      case 0:
        return 'Đang chờ';
      case 1:
        return 'Đã xác nhận';
      case 2:
        return 'Đang giao';
      case 3:
        return 'Đã giao';
      case 4:
        return 'Đã hủy';
      default:
        return '';
    }
  }
}
