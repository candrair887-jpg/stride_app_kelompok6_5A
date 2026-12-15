import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/products.dart';
import '../store/shop_store.dart';
import '../widgets/product_card.dart';
import '../widgets/sneaker_art.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  void _lihatSemua() {
    shop.applyFilter();
    shop.goToPage(1);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final baru = kProducts.where((p) => p.isNew).toList();
    final sale = kProducts.where((p) => p.onSale).toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const _HeroBanner(),
        const _BrandStrip(),
        _SectionHeader(
          title: 'BARU DATANG',
          action: 'LIHAT SEMUA',
          onAction: _lihatSemua,
        ),
        _ProductRail(products: baru),
        const _PromoStrip(),
        _SectionHeader(
          title: 'SALE',
          action: 'LIHAT SEMUA',
          onAction: _lihatSemua,
        ),
        _ProductRail(products: sale),
        const _ValueProps(),
        const _FooterNote(),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final hero = kProducts.first;

    return Container(
      height: 380,
      color: AppColors.ink,
      child: Stack(
        children: [
          Positioned(
            right: -40,
            bottom: 60,
            width: 320,
            child: Transform.rotate(
              angle: -0.12,
              child: SneakerShape(product: hero),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "MEN'S CASUAL COLLECTION",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'WALK\nYOUR\nWAY.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    height: 0.95,
                    letterSpacing: -1,
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => shop.goToPage(1),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 16,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: const Text(
                    'BELANJA SEKARANG',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Baris merek: ketuk untuk langsung memfilter katalog
class _BrandStrip extends StatelessWidget {
  const _BrandStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          for (final b in kBrands)
            Expanded(
              child: InkWell(
                onTap: () {
                  shop.applyFilter(brand: b);
                  shop.goToPage(1);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 4,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      b.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 12, 12),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            child: Text(
              action,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRail extends StatelessWidget {
  final List<Product> products;
  const _ProductRail({required this.products});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 252,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) =>
            SizedBox(width: 168, child: ProductCard(product: products[i])),
      ),
    );
  }
}

class _PromoStrip extends StatelessWidget {
  const _PromoStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      padding: const EdgeInsets.all(20),
      color: AppColors.accent,
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GRATIS ONGKIR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Untuk belanja min. Rp 500.000 ke seluruh Indonesia.',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => shop.goToPage(1),
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _ValueProps extends StatelessWidget {
  const _ValueProps();

  Widget _item(IconData icon, String title, String sub) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 26),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _item(
            Icons.local_shipping_outlined,
            'GRATIS ONGKIR',
            'min. Rp 500.000',
          ),
          _item(Icons.autorenew, 'RETUR 14 HARI', 'tanpa ribet'),
          _item(Icons.verified_outlined, '100% ORIGINAL', 'dijamin asli'),
        ],
      ),
    );
  }
}

class _FooterNote extends StatelessWidget {
  const _FooterNote();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Text(
        '© 2026 STRIDE.ID  •  Proyek demo. Harga, ulasan, dan pesanan bersifat contoh.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 10, color: AppColors.muted),
      ),
    );
  }
}
