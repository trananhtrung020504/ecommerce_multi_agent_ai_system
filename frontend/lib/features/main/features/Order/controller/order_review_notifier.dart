import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Order/repository/order_review_repository.dart';
import 'package:laptrinhdidong/features/main/features/Order/typedef/order_review_response.dart';
import 'package:laptrinhdidong/model/order/order_review_model.dart';


class ReviewState {
  final List<OrderForReviewItem> unreviewedOrders;
  final List<OrderForReviewItem> reviewedOrders;
  final bool isLoading;
  final String? error;

  ReviewState({
    this.unreviewedOrders = const [],
    this.reviewedOrders = const [],
    this.isLoading = false,
    this.error,
  });

  ReviewState copyWith({
    List<OrderForReviewItem>? unreviewedOrders,
    List<OrderForReviewItem>? reviewedOrders,
    bool? isLoading,
    String? error,
  }) {
    return ReviewState(
      unreviewedOrders: unreviewedOrders ?? this.unreviewedOrders,
      reviewedOrders: reviewedOrders ?? this.reviewedOrders,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}


class ReviewNotifier extends AsyncNotifier<ReviewState> {
  late final OrderReviewRepository _repository;

  @override
  Future<ReviewState> build() async {
    _repository = ref.read(OrderReviewRepositoryProvider);


    return await _loadBothTabs();
  }


  Future<ReviewState> _loadBothTabs() async {
    try {
      print('\nLoading both tabs...');
      final unreviewedResponse = await _repository.getOrdersForReview();
      print('Unreviewed response: ${unreviewedResponse.runtimeType}');

      final reviewedResponse = await _repository.getReviewedOrders();
      print('Reviewed response: ${reviewedResponse.runtimeType}');

      List<OrderForReviewItem> unreviewedOrders = [];
      List<OrderForReviewItem> reviewedOrders = [];

      if (unreviewedResponse is GetOrdersForReviewSuccess) {
        unreviewedOrders = unreviewedResponse.orderForReview.orders;
        print('Unreviewed orders: ${unreviewedOrders.length}');
      }

      if (reviewedResponse is GetOrdersForReviewSuccess) {
        reviewedOrders = reviewedResponse.orderForReview.orders;
        print('Reviewed orders: ${reviewedOrders.length}');
      }

      return ReviewState(
        unreviewedOrders: unreviewedOrders,
        reviewedOrders: reviewedOrders,
      );
    } catch (e) {
      print('Error loading tabs: $e');
      throw e;
    }
  }


  Future<bool> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    required String title,
    required String comment,
  }) async {
    try {
      print('\nNOTIFIER.submitReview() CALLED');
      print('Input: productId=$productId, orderId=$orderId, rating=$rating, title=$title');

      final response = await _repository.submitReview(
        productId: productId,
        orderId: orderId,
        rating: rating,
        title: title,
        comment: comment,
      );

      print('Response type: ${response.runtimeType}');

      if (response is SubmitReviewSuccess) {
        print('Got SubmitReviewSuccess');


        final currentData = state.asData?.value;
        if (currentData == null) {
          print('currentData is null');
          return false;
        }


        final itemIndex = currentData.unreviewedOrders
            .indexWhere((item) => item.productId == productId);

        print('Item index in unreviewedOrders: $itemIndex');

        if (itemIndex >= 0) {
          final removedItem = currentData.unreviewedOrders[itemIndex];


          final reviewedItem = OrderForReviewItem(
            productId: removedItem.productId,
            orderId: removedItem.orderId,
            orderCode: removedItem.orderCode,
            createdAt: removedItem.createdAt,
            status: removedItem.status,
            isReviewed: true,
            productInfo: removedItem.productInfo,
            reviewInfo: ReviewInfo(
              reviewerName: 'Bạn',
              rating: rating,
              title: title,
              comment: comment,
              createdAt: DateTime.now(),
            ),
          );


          final newUnreviewed = [...currentData.unreviewedOrders];
          newUnreviewed.removeAt(itemIndex);


          final newReviewed = [reviewedItem, ...currentData.reviewedOrders];
          newReviewed.sort((a, b) {
            return b.createdAt.compareTo(a.createdAt);
          });

          state = AsyncValue.data(currentData.copyWith(
            unreviewedOrders: newUnreviewed,
            reviewedOrders: newReviewed,
          ));

          print('State updated: unreviewed=${newUnreviewed.length}, reviewed=${newReviewed.length}');
        }

        return true;
      } else if (response is SubmitReviewFailed) {
        print('Got SubmitReviewFailed: ${response.message}');
        state = AsyncValue.error(response.message, StackTrace.current);
        return false;
      }

      print('Unknown response type');
    } catch (e, st) {
      print('EXCEPTION in submitReview: $e');
      print('StackTrace: $st');
      state = AsyncValue.error(e, st);
      return false;
    }
    return false;
  }


  Future<bool> editReview({
    required String productId,
    required String orderId,
    required int newRating,
    required String newTitle,
    required String newComment,
  }) async {
    try {
      final currentData = state.asData?.value;
      if (currentData == null) return false;


      final itemIndex = currentData.reviewedOrders
          .indexWhere((item) => item.productId == productId && item.orderId == orderId);

      if (itemIndex >= 0) {
        final item = currentData.reviewedOrders[itemIndex];


        final response = await _repository.submitReview(
          productId: productId,
          orderId: item.orderId,
          rating: newRating,
          title: newTitle,
          comment: newComment,
        );

        if (response is SubmitReviewSuccess) {

          final updatedItem = item.copyWith(
            reviewInfo: ReviewInfo(
              reviewerName: item.reviewInfo?.reviewerName ?? 'Bạn',
              rating: newRating,
              title: newTitle,
              comment: newComment,
              createdAt: item.reviewInfo?.createdAt ?? DateTime.now(),
            ),
          );

          final newReviewed = [...currentData.reviewedOrders];
          newReviewed[itemIndex] = updatedItem;

          state = AsyncValue.data(currentData.copyWith(
            reviewedOrders: newReviewed,
          ));

          return true;
        } else if (response is SubmitReviewFailed) {
          state = AsyncValue.error(response.message, StackTrace.current);
          return false;
        }
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
    return false;
  }


  Future<void> refreshReviews() async {
    state = const AsyncValue.loading();
    final newState = await _loadBothTabs();
    state = AsyncValue.data(newState);
  }
}


final reviewNotifierProvider =
    AsyncNotifierProvider.autoDispose<ReviewNotifier, ReviewState>(
  () => ReviewNotifier(),
);


final unreviewedOrdersProvider = Provider.autoDispose<List<OrderForReviewItem>>((ref) {
  final state = ref.watch(reviewNotifierProvider);
  return state.whenData((data) => data.unreviewedOrders).value ?? [];
});

final reviewedOrdersProvider = Provider.autoDispose<List<OrderForReviewItem>>((ref) {
  final state = ref.watch(reviewNotifierProvider);
  return state.whenData((data) => data.reviewedOrders).value ?? [];
});
