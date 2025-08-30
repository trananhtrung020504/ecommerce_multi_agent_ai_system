import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Search/repository/search_repository.dart';
import 'package:laptrinhdidong/features/main/features/Search/typedef/search_response.dart';

final SearchControllerProvider = Provider((ref) {
  final repo = ref.read(SearchRepositoryProvider);
  return SearchController(repo: repo);
});



final SearchFutureProvider =
    FutureProvider.family<SearchResponse, (String, int)>((ref, params) {
  final (query, page) = params;
  final searchController = ref.read(SearchControllerProvider);
  return searchController.searchProductsController(
    query: query,
    page: page,
  );
});

class SearchController {
  final SearchRepository _repository;

  SearchController({required SearchRepository repo}) : _repository = repo;


  Future<SearchResponse> searchProductsController({
    required String query,
    int page = 1,
    int limit = 8,
  }) async {
    try {
      print('\nSearchController.searchProductsController() called');
      print('Query: $query, Page: $page');

      if (query.trim().isEmpty) {
        return SearchEmpty();
      }

      final response = await _repository.searchProductsRepository(
        query: query,
        page: page,
        limit: limit,
      );

      print('Response type: ${response.runtimeType}');

      if (response is SearchSuccess) {
        print('SearchSuccess: ${response.products.length} products found');
        return response;
      } else if (response is SearchFailed) {
        print('SearchFailed: ${response.message}');
        return response;
      } else if (response is SearchEmpty) {
        print('SearchEmpty: Query is empty');
        return response;
      }

      return SearchFailed(message: 'Unknown response type');
    } catch (e, st) {
      print('Exception in searchProductsController: $e');
      print('StackTrace: $st');
      return SearchFailed(message: 'Đã xảy ra lỗi: $e');
    }
  }
}
