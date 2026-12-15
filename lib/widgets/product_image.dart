import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../data/products.dart';
import 'sneaker_art.dart';

// Mendaftar foto yang ada di assets/images agar tidak ada permintaan file yang gagal
class PhotoCatalog {
  static final Set<String> _paths = {};

  static Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _paths
        ..clear()
        ..addAll(
          manifest.listAssets().where((a) => a.startsWith('assets/images/')),
        );
    } catch (_) {
      _paths.clear();
    }
  }

  // Urutan cari: <key>-<warna>.<ext>, lalu <key>.<ext> (hanya untuk warna pertama)
  static String? find(Product product, ProductColor color) {
    final keys = <String>['${product.photoKey}-${color.slug}'];
    if (color.name == product.defaultColor.name) keys.add(product.photoKey);
    for (final k in keys) {
      for (final ext in const ['jpg', 'jpeg', 'png', 'webp']) {
        final path = 'assets/images/$k.$ext';
        if (_paths.contains(path)) return path;
      }
    }
    return null;
  }
}

// Foto produk jika ada, kalau tidak ada tampil ilustrasi sesuai warna
class ProductImage extends StatelessWidget {
  final Product product;
  final ProductColor? color;
  final EdgeInsets padding;
  final Color background;

  const ProductImage({
    super.key,
    required this.product,
    this.color,
    this.padding = const EdgeInsets.all(14),
    this.background = AppColors.mist,
  });

  Widget _illustration(ProductColor c) {
    return AspectRatio(
      aspectRatio: 1.8,
      child: CustomPaint(
        painter: SneakerPainter(
          upper: c.upper,
          sole: c.sole,
          accent: c.accent,
          style: product.style,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = color ?? product.defaultColor;
    final path = PhotoCatalog.find(product, c);
    final isDefault = c.name == product.defaultColor.name;
    Widget content;

    if (path != null) {
      content = SizedBox.expand(
        child: Image.asset(
          path,
          fit: BoxFit.contain,
          color: background,
          colorBlendMode: BlendMode.multiply,
          errorBuilder: (_, __, ___) => _illustration(c),
        ),
      );
    } else if (product.imageUrl.isNotEmpty && isDefault) {
      content = SizedBox.expand(
        child: Image.network(
          product.imageUrl,
          fit: BoxFit.contain,
          color: background,
          colorBlendMode: BlendMode.multiply,
          errorBuilder: (_, __, ___) => _illustration(c),
        ),
      );
    } else {
      content = _illustration(c);
    }

    return Container(
      color: background,
      padding: padding,
      alignment: Alignment.center,
      child: content,
    );
  }
}
