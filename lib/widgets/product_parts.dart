import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/products.dart';
import '../store/shop_store.dart';

// Tombol hati (favorit)
class FavoriteButton extends StatelessWidget {
  final int productId;
  final double size;

  const FavoriteButton({super.key, required this.productId, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: shop,
      builder: (context, _) {
        final fav = shop.isFavorite(productId);
        return IconButton(
          onPressed: () => shop.toggleFavorite(productId),
          visualDensity: VisualDensity.compact,
          iconSize: size,
          tooltip: fav ? 'Hapus dari favorit' : 'Tambah ke favorit',
          icon: Icon(
            fav ? Icons.favorite : Icons.favorite_border,
            color: fav ? AppColors.accent : AppColors.ink,
          ),
        );
      },
    );
  }
}

// Lencana NEW dan diskon
class ProductBadges extends StatelessWidget {
  final Product product;
  const ProductBadges({super.key, required this.product});

  Widget _badge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      color: color,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (product.isNew) _badge('NEW', AppColors.ink),
        if (product.onSale)
          _badge('-${product.discountPercent}%', AppColors.accent),
      ],
    );
  }
}

// Harga (dan harga coret jika diskon)
class PriceText extends StatelessWidget {
  final Product product;
  final double size;

  const PriceText({super.key, required this.product, this.size = 13});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatRupiah(product.price),
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w800,
              color: product.onSale ? AppColors.accent : AppColors.ink,
            ),
          ),
          if (product.onSale) ...[
            const SizedBox(width: 6),
            Text(
              formatRupiah(product.oldPrice!),
              style: TextStyle(
                fontSize: size - 2,
                color: AppColors.muted,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
