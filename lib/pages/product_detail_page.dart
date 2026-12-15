import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/helpers.dart';
import '../data/orders.dart';
import '../data/products.dart';
import '../store/shop_store.dart';
import '../widgets/product_extras.dart';
import '../widgets/product_image.dart';
import '../widgets/product_parts.dart';
import '../widgets/review_photo.dart';
import 'review_sheet.dart';

Future<void> openProduct(BuildContext context, Product product) {
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
  );
}

class ProductDetailPage extends StatefulWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late ProductColor _color = widget.product.defaultColor;
  int? _size;
  bool _showAllReviews = false;

  void _tambahKeKeranjang() {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    if (_size == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Pilih ukuran terlebih dahulu')),
      );
      return;
    }

    final err = shop.addToCart(widget.product, _color, _size!);
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${widget.product.fullName} (${_color.name}, EU $_size) masuk keranjang',
        ),
        action: SnackBarAction(
          label: 'LIHAT',
          textColor: Colors.white,
          onPressed: () {
            Navigator.of(context).pop();
            shop.goToPage(4);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '$kBrandName$kBrandSuffix',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
        ),
        centerTitle: true,
        actions: [
          FavoriteButton(productId: p.id),
          ListenableBuilder(
            listenable: shop,
            builder: (context, _) => IconButton(
              onPressed: () {
                Navigator.of(context).pop();
                shop.goToPage(4);
              },
              icon: Badge(
                isLabelVisible: shop.cartCount > 0,
                label: Text('${shop.cartCount}'),
                backgroundColor: AppColors.accent,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListenableBuilder(
        listenable: shop,
        builder: (context, _) {
          final avg = shop.ratingOf(p.id);
          final count = shop.reviewCountOf(p.id);
          final reviews = shop.reviewsFor(p.id);
          final shown = _showAllReviews ? reviews : reviews.take(3).toList();
          final stok = shop.stockOf(p.id);

          return ListView(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: SizedBox(
                  key: ValueKey(_color.name),
                  height: 300,
                  width: double.infinity,
                  child: ProductImage(
                    product: p,
                    color: _color,
                    padding: const EdgeInsets.all(28),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductBadges(product: p),
                    if (p.isNew || p.onSale) const SizedBox(height: 10),
                    Text(
                      '${p.brand.toUpperCase()}  •  ${p.category.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        RatingStars(rating: avg, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          count == 0
                              ? 'Belum ada ulasan'
                              : avg.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (count > 0)
                          Text(
                            '  ($count ulasan)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PriceText(product: p, size: 20),
                    const SizedBox(height: 8),
                    Text(
                      stok == 0
                          ? 'STOK HABIS'
                          : (stok <= 5
                                ? 'Tersisa $stok pasang'
                                : 'Stok tersedia ($stok pasang)'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: stok <= 5
                            ? AppColors.accent
                            : const Color(0xFF2E7D4F),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 14),
                    Text(
                      p.description,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: Color(0xFF444444),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ===== WARNA =====
                    Row(
                      children: [
                        const Text(
                          'WARNA',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _color.name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: p.colors.map((c) {
                        final selected = c.name == _color.name;
                        return GestureDetector(
                          onTap: () => setState(() => _color = c),
                          child: Tooltip(
                            message: c.name,
                            child: Container(
                              width: 42,
                              height: 42,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? AppColors.ink
                                      : Colors.transparent,
                                  width: 1.6,
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c.upper,
                                  border: Border.all(color: Colors.black12),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // ===== UKURAN =====
                    Row(
                      children: [
                        const Text(
                          'PILIH UKURAN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _size == null ? 'EU' : 'EU $_size',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kSizes.map((s) {
                        final selected = s == _size;
                        return GestureDetector(
                          onTap: () => setState(() => _size = s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 52,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.ink : AppColors.paper,
                              border: Border.all(
                                color: selected
                                    ? AppColors.ink
                                    : AppColors.line,
                              ),
                            ),
                            child: Text(
                              '$s',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : AppColors.ink,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 26),
                    _InfoRow(
                      icon: Icons.local_shipping_outlined,
                      text:
                          'Gratis ongkir untuk belanja min. ${formatRupiah(kFreeShippingMin)}',
                    ),
                    const _InfoRow(
                      icon: Icons.autorenew,
                      text: 'Retur mudah dalam 14 hari',
                    ),
                    const _InfoRow(
                      icon: Icons.verified_outlined,
                      text: 'Produk 100% original',
                    ),
                    const SizedBox(height: 22),
                    const Divider(),
                    const SizedBox(height: 16),

                    // ===== ULASAN =====
                    Row(
                      children: [
                        Text(
                          'ULASAN ($count)',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton(
                          onPressed: () => showReviewSheet(
                            context,
                            product: p,
                            variant: _size == null
                                ? _color.name
                                : '${_color.name}  •  EU $_size',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            side: const BorderSide(color: AppColors.ink),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Text(
                            'TULIS ULASAN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (reviews.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Jadilah yang pertama memberi ulasan.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    for (final r in shown) _ReviewTile(review: r, product: p),
                    if (reviews.length > 3)
                      TextButton(
                        onPressed: () =>
                            setState(() => _showAllReviews = !_showAllReviews),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.ink,
                        ),
                        child: Text(
                          _showAllReviews
                              ? 'SEMBUNYIKAN'
                              : 'LIHAT SEMUA ULASAN',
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
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ListenableBuilder(
            listenable: shop,
            builder: (context, _) {
              final habis = shop.stockOf(p.id) == 0;
              return FilledButton(
                onPressed: habis ? null : _tambahKeKeranjang,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: Text(
                  habis ? 'STOK HABIS' : 'TAMBAH KE KERANJANG',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;
  final Product product;
  const _ReviewTile({required this.review, required this.product});

  void _hapus(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text(
          'HAPUS ULASAN?',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        content: const Text('Ulasanmu akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              shop.deleteReview(review);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.mist,
                child: Text(
                  review.author.isNotEmpty ? review.author[0] : '?',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.mine ? '${review.author} (kamu)' : review.author,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (review.verified)
                      const Text(
                        'PEMBELI TERVERIFIKASI',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: Color(0xFF2E7D4F),
                        ),
                      ),
                  ],
                ),
              ),
              RatingStars(rating: review.rating.toDouble(), size: 13),
              if (review.mine)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert, size: 18),
                  onSelected: (v) {
                    if (v == 'edit') {
                      showReviewSheet(
                        context,
                        product: product,
                        variant: review.variant,
                        orderNumber: review.orderNumber,
                        existing: review,
                      );
                    } else {
                      _hapus(context);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Ubah ulasan')),
                    PopupMenuItem(value: 'hapus', child: Text('Hapus ulasan')),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF333333),
            ),
          ),
          if (review.photo != null) ...[
            const SizedBox(height: 8),
            ReviewPhoto(data: review.photo!, size: 88),
          ],
          const SizedBox(height: 6),
          Text(
            [
              if (review.variant != null) review.variant!,
              formatTanggalPendek(review.date),
            ].join('  •  '),
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.ink),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
