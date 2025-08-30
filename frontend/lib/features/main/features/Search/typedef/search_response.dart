import 'package:laptrinhdidong/model/product/product_model.dart';

sealed class SearchResponse {}

class SearchSuccess extends SearchResponse {
  final List<Product> products;
  final int totalPages;
  final int totalDocuments;
  final int currentPage;

  SearchSuccess({
    required this.products,
    required this.totalPages,
    required this.totalDocuments,
    required this.currentPage,
  });
}

class SearchFailed extends SearchResponse {
  final String message;
  SearchFailed({required this.message});
}

class SearchLoading extends SearchResponse {}

class SearchEmpty extends SearchResponse {}
