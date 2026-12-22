import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/favorites_cubit.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select(
      (FavoritesCubit cubit) => cubit.state.contains(productId),
    );

    return IconButton(
      tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      color: Theme.of(context).colorScheme.primary,
      onPressed: () => context.read<FavoritesCubit>().toggle(productId),
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.cacheWidth});

  final String url;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerLow,
      child: Image.network(
        url,
        fit: BoxFit.contain,
        cacheWidth: cacheWidth,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: colors.outline,
          ),
        ),
      ),
    );
  }
}

class ProductRating extends StatelessWidget {
  const ProductRating({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star,
          size: 18,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 4),
        Text(rating.toStringAsFixed(1), semanticsLabel: 'Рейтинг $rating из 5'),
      ],
    );
  }
}
