import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/Order/controller/order_review_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Order/typedef/order_review_response.dart';
import 'package:laptrinhdidong/features/main/features/Home/controller/home_controller.dart';

class ReviewDetailScreen extends ConsumerStatefulWidget {
  final String orderId;
  final String productId;

  const ReviewDetailScreen({
    super.key,
    required this.orderId,
    required this.productId,
  });

  @override
  ConsumerState<ReviewDetailScreen> createState() => _ReviewDetailScreenState();
}

class _ReviewDetailScreenState extends ConsumerState<ReviewDetailScreen> {
  int selectedRating = 0;
  late final TextEditingController titleController;
  late final TextEditingController commentController;
  bool isSubmitting = false;
  bool isEditMode = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController();
    commentController = TextEditingController();


    selectedRating = 0;
    isEditMode = false;


    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingReview();
    });
  }


  void _loadExistingReview() {
    final reviewState = ref.read(reviewNotifierProvider);
    reviewState.whenData((state) {

      final existingReview = state.reviewedOrders
          .firstWhere(
            (item) => item.productId == widget.productId && item.orderId == widget.orderId,
            orElse: () => null as dynamic,
          );

      if (existingReview != null && existingReview.reviewInfo != null) {
        setState(() {
          isEditMode = true;
          selectedRating = existingReview.reviewInfo!.rating;
          titleController.text = existingReview.reviewInfo!.title ?? '';
          commentController.text = existingReview.reviewInfo!.comment;
        });
      } else {

        setState(() {
          isEditMode = false;
          selectedRating = 0;
          titleController.clear();
          commentController.clear();
        });
      }
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    commentController.dispose();
    super.dispose();
  }

  void _submitReview() async {

    FocusScope.of(context).unfocus();

    if (selectedRating == 0) {
      _showErrorSnackBar('Vui lòng chọn đánh giá');
      return;
    }

    if (titleController.text.trim().isEmpty) {
      _showErrorSnackBar('Vui lòng nhập tiêu đề');
      return;
    }

    if (commentController.text.trim().isEmpty) {
      _showErrorSnackBar('Vui lòng nhập bình luận');
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final notifier = ref.read(reviewNotifierProvider.notifier);

      late final bool success;

      if (isEditMode) {

        success = await notifier.editReview(
          productId: widget.productId,
          orderId: widget.orderId,
          newRating: selectedRating,
          newTitle: titleController.text.trim(),
          newComment: commentController.text.trim(),
        );
      } else {

        success = await notifier.submitReview(
          productId: widget.productId,
          orderId: widget.orderId,
          rating: selectedRating,
          title: titleController.text.trim(),
          comment: commentController.text.trim(),
        );
      }

      if (!mounted) return;

      if (success) {
        _showSuccessSnackBar(isEditMode ? 'Cập nhật đánh giá thành công' : 'Đánh giá thành công');


        ref.invalidate(GetDetailProductFutureProvider(widget.productId));
        ref.invalidate(GetProductReviewsFutureProvider(widget.productId));


        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            context.pop();
          }
        });
      } else {
        _showErrorSnackBar('Đánh giá thất bại');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Đã xảy ra lỗi: $e');
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        elevation: 0,
        title: Text(
          isEditMode ? 'Chỉnh sửa đánh giá' : 'Đánh giá sản phẩm',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        centerTitle: false,
      ),
      body: GestureDetector(
        onTap: () {

          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

            SizedBox(
              width: double.infinity,
              child: Card(
                color: isDark ? const Color(0xFF161B22) : const Color(0xFFF6F8FA),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF30363D)
                        : const Color(0xFFD0D7DE),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Chất lượng sản phẩm',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          final rating = index + 1;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: GestureDetector(
                              onTap: () {
                                setState(() => selectedRating = rating);
                              },
                              child: Icon(
                                selectedRating >= rating
                                    ? Icons.star
                                    : Icons.star_outline,
                                size: 36,
                                color: const Color(0xFFFF6BCB),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        selectedRating > 0
                            ? 'Bạn đánh giá: $selectedRating sao'
                            : 'Chọn số sao',
                        style: TextStyle(
                          fontSize: 14,
                          color: selectedRating == 0
                              ? colors.onSurfaceVariant
                              : const Color(0xFFFF6BCB),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Tiêu đề',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              maxLines: 1,
              maxLength: 100,
              decoration: InputDecoration(
                hintText: 'Tóm tắt đánh giá của bạn...',
                hintStyle: TextStyle(color: colors.onSurfaceVariant),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF30363D)
                        : const Color(0xFFD0D7DE),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF30363D)
                        : const Color(0xFFD0D7DE),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: const Color(0xFFFF6BCB),
                    width: 2,
                  ),
                ),
                fillColor: isDark ? const Color(0xFF0D1117) : Colors.white,
                filled: true,
              ),
              style: TextStyle(color: colors.onSurface),
            ),
            const SizedBox(height: 20),

            Text(
              'Bình luận',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: commentController,
              maxLines: 5,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Chia sẻ cảm nhận về sản phẩm...',
                hintStyle: TextStyle(color: colors.onSurfaceVariant),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF30363D)
                        : const Color(0xFFD0D7DE),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF30363D)
                        : const Color(0xFFD0D7DE),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: const Color(0xFFFF6BCB),
                    width: 2,
                  ),
                ),
                fillColor: isDark ? const Color(0xFF0D1117) : Colors.white,
                filled: true,
              ),
              style: TextStyle(color: colors.onSurface),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6BCB),
                  disabledBackgroundColor:
                      const Color(0xFFFF6BCB).withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isSubmitting
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.surface,
                          ),
                        ),
                      )
                    : Text(
                        isEditMode ? 'Cập nhật đánh giá' : 'Gửi đánh giá',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
