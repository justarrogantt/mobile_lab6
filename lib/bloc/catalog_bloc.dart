import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product.dart';
import '../data/product_repository.dart';

enum CatalogStatus { initial, loading, loaded, error }

enum ProductSort {
  original('По умолчанию'),
  cheapest('Сначала дешёвые'),
  expensive('Сначала дорогие');

  const ProductSort(this.label);
  final String label;
}

sealed class CatalogEvent {
  const CatalogEvent();
}

class CatalogRequested extends CatalogEvent {
  const CatalogRequested();
}

class SearchChanged extends CatalogEvent {
  const SearchChanged(this.query);
  final String query;
}

class CategoryChanged extends CatalogEvent {
  const CategoryChanged(this.category);
  final String category;
}

class SortChanged extends CatalogEvent {
  const SortChanged(this.sort);
  final ProductSort sort;
}

class CatalogState {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.products = const [],
    this.query = '',
    this.category = '',
    this.sort = ProductSort.original,
  });

  final CatalogStatus status;
  final List<Product> products;
  final String query;
  final String category;
  final ProductSort sort;

  List<String> get categories =>
      products.map((product) => product.category).toSet().toList()..sort();

  List<Product> get visibleProducts {
    final search = query.trim().toLowerCase();
    final result = products.where((product) {
      return (category.isEmpty || product.category == category) &&
          product.title.toLowerCase().contains(search);
    }).toList();

    switch (sort) {
      case ProductSort.original:
        break;
      case ProductSort.cheapest:
        result.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.expensive:
        result.sort((a, b) => b.price.compareTo(a.price));
    }
    return result;
  }

  CatalogState copyWith({
    CatalogStatus? status,
    List<Product>? products,
    String? query,
    String? category,
    ProductSort? sort,
  }) {
    return CatalogState(
      status: status ?? this.status,
      products: products ?? this.products,
      query: query ?? this.query,
      category: category ?? this.category,
      sort: sort ?? this.sort,
    );
  }
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc(this._repository) : super(const CatalogState()) {
    on<CatalogRequested>(_load);
    on<SearchChanged>(
      (event, emit) => emit(state.copyWith(query: event.query)),
    );
    on<CategoryChanged>(
      (event, emit) => emit(state.copyWith(category: event.category)),
    );
    on<SortChanged>((event, emit) => emit(state.copyWith(sort: event.sort)));
  }

  final ProductRepository _repository;

  Future<void> _load(CatalogRequested event, Emitter<CatalogState> emit) async {
    if (state.status == CatalogStatus.loading) return;
    emit(state.copyWith(status: CatalogStatus.loading));
    try {
      final products = await _repository.loadProducts();
      emit(state.copyWith(status: CatalogStatus.loaded, products: products));
    } catch (error) {
      if (kDebugMode) debugPrint('Ошибка загрузки каталога: $error');
      emit(state.copyWith(status: CatalogStatus.error));
    }
  }
}
