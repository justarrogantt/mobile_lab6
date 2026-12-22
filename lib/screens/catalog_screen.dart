import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/catalog_bloc.dart';
import '../bloc/favorites_cubit.dart';
import '../data/product.dart';
import '../widgets/product_widgets.dart';
import 'product_details_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  var _showFavorites = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_showFavorites ? 'Избранное' : 'Справочник продуктов'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: BlocBuilder<CatalogBloc, CatalogState>(
              builder: (context, state) {
                switch (state.status) {
                  case CatalogStatus.initial:
                  case CatalogStatus.loading:
                    return const Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: 'Загрузка',
                      ),
                    );
                  case CatalogStatus.error:
                    return _error(context);
                  case CatalogStatus.loaded:
                    return _showFavorites
                        ? _favorites(state)
                        : _catalog(context, state);
                }
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _showFavorites ? 1 : 0,
        onDestinationSelected: (index) {
          FocusScope.of(context).unfocus();
          setState(() => _showFavorites = index == 1);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Каталог',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Избранное',
          ),
        ],
      ),
    );
  }

  Widget _error(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 44),
            const SizedBox(height: 12),
            const Text(
              'Не удалось загрузить товары. Проверьте подключение к интернету.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () {
                context.read<CatalogBloc>().add(const CatalogRequested());
              },
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _catalog(BuildContext context, CatalogState state) {
    final bloc = context.read<CatalogBloc>();
    final products = state.visibleProducts;
    return CustomScrollView(
      key: const PageStorageKey('catalog'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: (value) => bloc.add(SearchChanged(value)),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: 'Поиск по названию',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: state.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Очистить поиск',
                            onPressed: () {
                              _search.clear();
                              bloc.add(const SearchChanged(''));
                            },
                            icon: const Icon(Icons.close),
                          ),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final category in ['', ...state.categories])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            category.isEmpty
                                ? 'Все категории'
                                : categoryLabel(category),
                          ),
                          selected: state.category == category,
                          onSelected: (_) {
                            bloc.add(
                              CategoryChanged(
                                state.category == category ? '' : category,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: Text('Найдено: ${products.length}')),
                    PopupMenuButton<ProductSort>(
                      tooltip: 'Сортировка',
                      initialValue: state.sort,
                      onSelected: (sort) => bloc.add(SortChanged(sort)),
                      itemBuilder: (context) => [
                        for (final sort in ProductSort.values)
                          PopupMenuItem(value: sort, child: Text(sort.label)),
                      ],
                      icon: const Icon(Icons.sort),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (products.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyMessage('Товары не найдены'),
          )
        else
          _ProductList(products: products),
      ],
    );
  }

  Widget _favorites(CatalogState state) {
    return BlocBuilder<FavoritesCubit, Set<int>>(
      builder: (context, ids) {
        final products = state.products
            .where((product) => ids.contains(product.id))
            .toList();
        return products.isEmpty
            ? const _EmptyMessage('В избранном пока нет товаров')
            : CustomScrollView(
                key: const PageStorageKey('favorites'),
                slivers: [_ProductList(products: products)],
              );
      },
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      sliver: SliverList.separated(
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _ProductCard(product: products[index]),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rating = product.rating;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(product: product),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: ProductImage(url: product.thumbnail, cacheWidth: 216),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(product.priceLabel, style: textTheme.labelLarge),
                        if (rating != null) ProductRating(rating: rating),
                      ],
                    ),
                  ],
                ),
              ),
              FavoriteButton(productId: product.id),
            ],
          ),
        ),
      ),
    );
  }
}
