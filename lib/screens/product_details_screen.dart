import 'package:flutter/material.dart';

import '../data/product.dart';
import '../widgets/product_widgets.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rating = product.rating;

    return Scaffold(
      appBar: AppBar(
        title: const Text('О товаре'),
        actions: [FavoriteButton(productId: product.id)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 260,
                  child: ProductImage(url: product.image),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                categoryLabel(product.category),
                style: textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Text(product.title, style: textTheme.headlineSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(product.priceLabel, style: textTheme.titleLarge),
                  if (rating != null) ProductRating(rating: rating),
                ],
              ),
              const SizedBox(height: 24),
              Text('Описание', style: textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(product.description, style: textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
