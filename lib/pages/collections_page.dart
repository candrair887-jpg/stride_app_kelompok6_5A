import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/products.dart';
import '../store/shop_store.dart';
import '../widgets/sneaker_art.dart';

class CollectionsPage extends StatefulWidget {
  const CollectionsPage({super.key});

  @override
  State<CollectionsPage> createState() => _CollectionsPageState();
}

class _CollectionsPageState extends State<CollectionsPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final daftar = ['Semua', ...kCategories];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        const Text(
          'KOLEKSI PRIA',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Sepatu casual pilihan untuk setiap gaya.',
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 22),
        const _SectionLabel('MEREK'),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.3,
          children: [
            for (var i = 0; i < kBrands.length; i++)
              _BrandTile(brand: kBrands[i], dark: ((i ~/ 2) + (i % 2)).isEven),
          ],
        ),
        const SizedBox(height: 26),
        const _SectionLabel('KATEGORI'),
        for (var i = 0; i < daftar.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CollectionTile(category: daftar[i], dark: i.isEven),
          ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _BrandTile extends StatelessWidget {
  final String brand;
  final bool dark;
  const _BrandTile({required this.brand, required this.dark});

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : AppColors.ink;

    return GestureDetector(
      onTap: () {
        shop.applyFilter(brand: brand);
        shop.goToPage(1);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        color: dark ? AppColors.ink : AppColors.mist,
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                brand.toUpperCase(),
                style: TextStyle(
                  color: fg,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${shop.countInBrand(brand)} PRODUK',
              style: TextStyle(
                color: dark ? Colors.white70 : AppColors.muted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  final String category;
  final bool dark;

  const _CollectionTile({required this.category, required this.dark});

  @override
  Widget build(BuildContext context) {
    final product = kProducts.firstWhere(
      (p) => category == 'Semua' || p.category == category,
    );
    final fg = dark ? Colors.white : AppColors.ink;
    final sub = dark ? Colors.white70 : AppColors.muted;

    return GestureDetector(
      onTap: () {
        shop.applyFilter(category: category);
        shop.goToPage(1);
      },
      child: Container(
        height: 128,
        padding: const EdgeInsets.only(left: 20),
        color: dark ? AppColors.ink : AppColors.mist,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.toUpperCase(),
                    style: TextStyle(
                      color: fg,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kCategoryInfo[category] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: sub, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${shop.countInCategory(category)} PRODUK  →',
                    style: TextStyle(
                      color: fg,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 170,
              child: Center(child: SneakerShape(product: product)),
            ),
          ],
        ),
      ),
    );
  }
}
