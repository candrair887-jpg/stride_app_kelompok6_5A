import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/products.dart';
import '../store/shop_store.dart';
import '../widgets/product_card.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _controller = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller.text = shop.query;
    shop.addListener(_sinkronkanPencarian);
  }

  void _sinkronkanPencarian() {
    if (_controller.text != shop.query) _controller.text = shop.query;
  }

  @override
  void dispose() {
    shop.removeListener(_sinkronkanPencarian);
    _controller.dispose();
    super.dispose();
  }

  String _labelUrutan(SortMode mode) {
    switch (mode) {
      case SortMode.terbaru:
        return 'TERBARU';
      case SortMode.termurah:
        return 'HARGA TERENDAH';
      case SortMode.termahal:
        return 'HARGA TERTINGGI';
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ListenableBuilder(
      listenable: shop,
      builder: (context, _) {
        final items = shop.filtered;
        final kategori = ['Semua', ...kCategories];
        final merek = ['Semua', ...kBrands];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                controller: _controller,
                onChanged: shop.setQuery,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Cari sepatu pria...',
                  hintStyle: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: shop.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => shop.setQuery(''),
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.mist,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: const OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Tab merek
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: merek.length,
                separatorBuilder: (_, __) => const SizedBox(width: 20),
                itemBuilder: (context, i) {
                  final selected = shop.brand == merek[i];
                  return GestureDetector(
                    onTap: () => shop.setBrand(merek[i]),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          merek[i].toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: selected
                                ? FontWeight.w900
                                : FontWeight.w600,
                            letterSpacing: 0.8,
                            color: selected ? AppColors.ink : AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 2,
                          width: selected ? 24 : 0,
                          color: AppColors.ink,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),

            // Chip kategori
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: kategori.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final selected = shop.category == kategori[i];
                  return GestureDetector(
                    onTap: () => shop.setCategory(kategori[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.ink : AppColors.paper,
                        border: Border.all(
                          color: selected ? AppColors.ink : AppColors.line,
                        ),
                      ),
                      child: Text(
                        kategori[i].toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: selected ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Text(
                    '${items.length} PRODUK',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<SortMode>(
                    initialValue: shop.sort,
                    onSelected: shop.setSort,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: SortMode.terbaru,
                        child: Text('Terbaru'),
                      ),
                      PopupMenuItem(
                        value: SortMode.termurah,
                        child: Text('Harga terendah'),
                      ),
                      PopupMenuItem(
                        value: SortMode.termahal,
                        child: Text('Harga tertinggi'),
                      ),
                    ],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.swap_vert, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          _labelUrutan(shop.sort),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Text(
                        'Sepatu tidak ditemukan.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    )
                  : ProductGrid(products: items),
            ),
          ],
        );
      },
    );
  }
}
