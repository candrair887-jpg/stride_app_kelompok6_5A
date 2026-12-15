import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/helpers.dart';
import '../data/products.dart';
import '../store/shop_store.dart';

// Bintang rating (mendukung setengah bintang)
class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  const RatingStars({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final fill = rating - i;
        final icon = fill >= 0.75
            ? Icons.star
            : (fill >= 0.25 ? Icons.star_half : Icons.star_border);
        return Icon(icon, size: size, color: kStarColor);
      }),
    );
  }
}

// ★ 4.7 (12) kecil di kartu produk
class RatingBadge extends StatelessWidget {
  final int productId;
  const RatingBadge({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: shop,
      builder: (context, _) {
        final n = shop.reviewCountOf(productId);
        if (n == 0) return const SizedBox.shrink();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 12, color: kStarColor),
            const SizedBox(width: 2),
            Text(
              shop.ratingOf(productId).toStringAsFixed(1),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
            Text(
              ' ($n)',
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        );
      },
    );
  }
}

// Titik-titik warna yang tersedia
class ColorDots extends StatelessWidget {
  final List<ProductColor> colors;
  const ColorDots({super.key, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in colors.take(4))
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: c.upper,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black26, width: 0.8),
            ),
          ),
        if (colors.length > 4)
          Text(
            '+${colors.length - 4}',
            style: const TextStyle(fontSize: 9, color: AppColors.muted),
          ),
      ],
    );
  }
}
