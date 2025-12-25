import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/core/storage/token_storage.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/auth/controller/auth_controller.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';
import 'package:laptrinhdidong/features/main/features/Profile/controller/profile_controller.dart';
import 'package:laptrinhdidong/features/main/features/Profile/typedef/profile_response.dart';
import 'package:laptrinhdidong/features/main/features/Profile/widgets/profile_theme_toggle.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(GetUserProfileControllerFutureProvider);
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: profile.when(
        data: (data) {
          if (data is GetUserProfileSuccess) {
            final profile = data.userProfile;
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1C1040), const Color(0xFF0D1117)]
                            : [const Color(0xFFFF6BCB), const Color(0xFFA855F7)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                        child: Column(
                          children: [

                            Row(
                              children: [
                                const Text(
                                  'Tài khoản',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                ProfileThemeToggle(),
                              ],
                            ),
                            const SizedBox(height: 24),

                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                                    ),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
                                    child: SizedBox(
                                      width: 64,
                                      height: 64,
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl: profile.avatar.url,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.fullName.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                          color: Colors.white.withValues(alpha: 0.2),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.verified_rounded,
                                              size: 14,
                                              color: Colors.greenAccent.shade200,
                                            ),
                                            const SizedBox(width: 4),
                                            const Text(
                                              'Đã xác thực',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.edit_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),


                  Transform.translate(
                    offset: const Offset(0, -16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              _buildPaymentCard(
                                isDark: isDark,
                                colors: colors,
                                text1: 'Zalo',
                                text2: 'Pay',
                                color1: Colors.blue.shade600,
                                color2: Colors.green,
                                subtitle: 'Nạp tiền bằng Zalopay',
                                imagePath: 'assets/zalopaylogo.png',
                              ),
                              const SizedBox(width: 12),
                              _buildPaymentCard(
                                isDark: isDark,
                                colors: colors,
                                text1: 'VN',
                                text2: 'PAY',
                                color1: Colors.blue.shade900,
                                color2: Colors.red,
                                subtitle: 'Nạp tiền bằng VNPAY',
                                imagePath: 'assets/vnpaylogo.jpg',
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),


                          Text(
                            'Đơn mua',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF161B22) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark ? const Color(0xFF30363D) : const Color(0xFFE8ECF0),
                              ),
                            ),
                            child: Row(
                              children: List.generate(4, (idx) {
                                final icons = [
                                  Icons.hourglass_bottom_rounded,
                                  Icons.library_books_outlined,
                                  Icons.local_shipping_rounded,
                                  Icons.stars_rounded,
                                ];
                                final labels = [
                                  'Chờ xác nhận',
                                  'Đã xác nhận',
                                  'Đang giao',
                                  'Đánh giá',
                                ];
                                final iconColors = [
                                  const Color(0xFFF59E0B),
                                  const Color(0xFF3B82F6),
                                  const Color(0xFFFF6BCB),
                                  const Color(0xFF10B981),
                                ];
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () {

                                      if(idx == 3){
                                        context.pushNamed(GoRouteNames.reviewScreen);
                                        return;
                                      }


                                      context.pushNamed(
                                        GoRouteNames.myOrderScreen,
                                        pathParameters: {
                                          "userId": ref.read(UserNotifierStateProvider).value!.user!.id,
                                        },
                                        extra: idx,
                                      );
                                    },
                                    child: Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: iconColors[idx].withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            icons[idx],
                                            color: iconColors[idx],
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          labels[idx],
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: colors.onSurfaceVariant,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),

                          const SizedBox(height: 24),


                          Text(
                            'Hỗ trợ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(3, (idx) {
                            final icons = [
                              Icons.chat_outlined,
                              Icons.headset_mic_rounded,
                              Icons.article_outlined,
                            ];
                            final titles = [
                              'Chat với bot',
                              'Trò chuyện với Admin',
                              'Anh Trung Blog',
                            ];
                            final subtitles = [
                              'AI hỗ trợ 24/7',
                              'Hỗ trợ trực tuyến 24/7',
                              'Tin tức & cập nhật',
                            ];
                            return GestureDetector(
                              onTap: () {
                                if (idx == 0) {

                                  context.pushNamed(GoRouteNames.chatBot);
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF161B22) : Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isDark ? const Color(0xFF30363D) : const Color(0xFFE8ECF0),
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF6BCB).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      icons[idx],
                                      color: const Color(0xFFFF6BCB),
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    titles[idx],
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  subtitle: Text(
                                    subtitles[idx],
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.chevron_right_rounded,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            );
                          }),

                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/deposit_banner.jpg',
                              fit: BoxFit.cover,
                              height: 160,
                              width: double.infinity,
                            ),
                          ),
                          const SizedBox(height: 24),
                          GestureDetector(
                            onTap: () async {
                              final result = await ref.read(AuthControllerProvider).LogoutController();

                              if (result is LogoutSuccess) {
                                await TokenStorage.clearTokens();

                                await GoogleSignIn().signOut();
                                ref.read(UserNotifierStateProvider.notifier).logout();
                                if (mounted) {
                                  context.go('/auth/login');
                                }
                              } else if (result is LogoutFailed) {
                                showSnackbarCustom(context: context, text: result.message);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isDark ? Colors.red.shade500 : Colors.purple
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text('Đăng xuất',style: TextStyle(fontSize: 16),),
                              ),
                            ),
                          ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else if (data is GetUserProfileFailed) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, size: 48, color: colors.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text(data.message, style: TextStyle(color: colors.onSurfaceVariant)),
                ],
              ),
            );
          }
          return Center(
            child: Text('Đã có lỗi không mong muốn xảy ra', style: TextStyle(color: colors.onSurfaceVariant)),
          );
        },
        error: (err, _) => Center(
          child: Text(
            'Đã có lỗi xảy ra khi lấy thông tin người dùng',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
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

Widget _buildPaymentCard({
  required bool isDark,
  required ColorScheme colors,
  required String text1,
  required String text2,
  required Color color1,
  required Color color2,
  required String subtitle,
  required String imagePath,
}) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF30363D) : const Color(0xFFE8ECF0),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      text1,
                      style: TextStyle(color: color1, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    Text(
                      text2,
                      style: TextStyle(color: color2, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(imagePath, fit: BoxFit.cover, height: 40, width: 40),
          ),
        ],
      ),
    ),
  );
}
