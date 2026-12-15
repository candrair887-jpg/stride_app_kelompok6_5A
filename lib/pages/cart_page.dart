import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/export_helper.dart';
import '../data/orders.dart';
import '../store/shop_store.dart';
import '../widgets/product_image.dart';
import 'address_pages.dart';
import 'orders_page.dart';
import 'payment_sheet.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage>
    with AutomaticKeepAliveClientMixin {
  bool _processing = false;

  @override
  bool get wantKeepAlive => true;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _checkout() async {
    if (shop.selectedAddress == null) {
      _snack('Tambahkan alamat pengiriman dulu');
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const AddressListPage(selectMode: true),
        ),
      );
      return;
    }

    // Langkah pembayaran: pilih metode (dan simulasi bayar jika bukan COD)
    final method = await showPaymentSheet(context, total: shop.total);
    if (method == null || !mounted) return;

    setState(() => _processing = true);
    try {
      final order = await shop.placeOrder(
        paymentMethod: method.label,
        paid: !method.isCod,
      );
      if (!mounted) return;
      _showSuccess(order, cod: method.isCod);
    } on AppException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('Gagal membuat pesanan: $e');
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _showSuccess(Order order, {required bool cod}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text(
          'PESANAN DITERIMA',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        content: Text(
          'No. pesanan: ${order.number}\n'
          'Total: ${formatRupiah(order.total)}\n'
          'Pembayaran: ${order.paymentMethod}\n'
          '${cod ? 'Siapkan uang tunai saat paket tiba.\n' : ''}'
          'Kirim ke: ${order.receiverName}\n'
          'Status: Dikemas\n\n'
          'Kirim detail pesanan ke penjual lewat WhatsApp agar cepat diproses.',
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              shop.goToPage(0);
            },
            child: const Text('OK'),
          ),
          OutlinedButton.icon(
            onPressed: () =>
                openWhatsApp(kSellerWhatsApp, buildWhatsAppOrderMessage(order)),
            icon: const Icon(Icons.chat_outlined, size: 16),
            label: const Text('KIRIM KE WHATSAPP'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2E7D4F),
              side: const BorderSide(color: Color(0xFF2E7D4F)),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              openOrders(context, initialTab: 1);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text(
              'LIHAT PESANAN',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ListenableBuilder(
      listenable: shop,
      builder: (context, _) {
        final lines = shop.cart;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Text(
                'KERANJANG (${shop.cartCount})',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            if (lines.isNotEmpty) const _AddressBar(),
            Expanded(
              child: lines.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.shopping_bag_outlined,
                            size: 56,
                            color: AppColors.muted,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Keranjangmu masih kosong.',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: () => shop.goToPage(1),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.ink,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 14,
                              ),
                            ),
                            child: const Text(
                              'MULAI BELANJA',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: lines.length,
                      separatorBuilder: (_, __) => const Divider(height: 28),
                      itemBuilder: (context, i) =>
                          _CartLineTile(line: lines[i]),
                    ),
            ),
            if (lines.isNotEmpty)
              _Summary(onCheckout: _checkout, processing: _processing),
          ],
        );
      },
    );
  }
}

class _AddressBar extends StatelessWidget {
  const _AddressBar();

  @override
  Widget build(BuildContext context) {
    final a = shop.selectedAddress;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AddressListPage(selectMode: true),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(border: Border.all(color: AppColors.line)),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: a == null
                      ? const [
                          Text(
                            'Belum ada alamat pengiriman',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            'Ketuk untuk menambahkan',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ]
                      : [
                          Text(
                            '${a.label}  •  ${a.receiverName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            a.oneLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  final CartLine line;
  const _CartLineTile({required this.line});

  void _ubah(BuildContext context, int delta) {
    final err = shop.changeQty(line, delta);
    if (err != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = line.product;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 88,
          height: 88,
          child: ProductImage(
            product: p,
            color: line.color,
            padding: const EdgeInsets.all(6),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${line.color.name}  •  EU ${line.size}',
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _QtyButton(
                    icon: Icons.remove,
                    onTap: () => _ubah(context, -1),
                  ),
                  SizedBox(
                    width: 36,
                    child: Center(
                      child: Text(
                        '${line.qty}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  _QtyButton(icon: Icons.add, onTap: () => _ubah(context, 1)),
                  const Spacer(),
                  Text(
                    formatRupiah(line.total),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => shop.removeLine(line),
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close, size: 18),
          tooltip: 'Hapus',
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(border: Border.all(color: AppColors.line)),
        child: Icon(icon, size: 16),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final VoidCallback onCheckout;
  final bool processing;
  const _Summary({required this.onCheckout, required this.processing});

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sisa = kFreeShippingMin - shop.subtotal;
    final progress = (shop.subtotal / kFreeShippingMin)
        .clamp(0.0, 1.0)
        .toDouble();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                sisa > 0
                    ? 'Tambah ${formatRupiah(sisa)} lagi untuk gratis ongkir'
                    : 'Selamat! Kamu dapat gratis ongkir.',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: progress,
              minHeight: 3,
              color: AppColors.ink,
              backgroundColor: AppColors.line,
            ),
            const SizedBox(height: 12),
            _row('Subtotal', formatRupiah(shop.subtotal)),
            _row(
              'Ongkir',
              shop.shipping == 0 ? 'GRATIS' : formatRupiah(shop.shipping),
            ),
            const Divider(height: 18),
            _row('TOTAL', formatRupiah(shop.total), bold: true),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: processing ? null : onCheckout,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
              ),
              child: Text(
                processing ? 'MEMPROSES...' : 'CHECKOUT',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
