import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/export_helper.dart';
import '../core/helpers.dart';
import '../data/orders.dart';
import '../store/shop_store.dart';
import '../widgets/product_image.dart';
import 'review_sheet.dart';

Future<void> openOrders(BuildContext context, {int initialTab = 0}) {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => OrdersPage(initialTab: initialTab)));
}

Color statusColor(OrderStatus s) {
  if (s == OrderStatus.dikemas) return const Color(0xFFE08A00);
  if (s == OrderStatus.dikirim) return const Color(0xFF1E66D0);
  if (s == OrderStatus.selesai) return const Color(0xFF2E7D4F);
  return AppColors.muted;
}

Future<void> _guard(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
  }
}

class OrdersPage extends StatefulWidget {
  final int initialTab;
  const OrdersPage({super.key, this.initialTab = 0});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  static const List<OrderStatus?> _tabs = [
    null,
    OrderStatus.dikemas,
    OrderStatus.dikirim,
    OrderStatus.selesai,
    OrderStatus.dibatalkan,
  ];

  final TextEditingController _search = TextEditingController();
  Set<String>? _found; // hasil pencarian SQL LIKE (null = tanpa pencarian)

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _label(OrderStatus? s) {
    if (s == null) return 'SEMUA';
    final n = shop.countByStatus(s);
    final base = statusLabel(s).toUpperCase();
    final aktif = s == OrderStatus.dikemas || s == OrderStatus.dikirim;
    return (aktif && n > 0) ? '$base ($n)' : base;
  }

  Future<void> _cari(String q) async {
    if (q.trim().isEmpty) {
      setState(() => _found = null);
      return;
    }
    final result = await shop.searchOrderNumbers(q);
    if (!mounted) return;
    setState(() => _found = result);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      initialIndex: widget.initialTab,
      child: ListenableBuilder(
        listenable: shop,
        builder: (context, _) => Scaffold(
          backgroundColor: AppColors.paper,
          appBar: AppBar(
            backgroundColor: AppColors.paper,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            title: const Text(
              'PESANAN SAYA',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
            ),
            actions: [
              IconButton(
                tooltip: 'Ekspor CSV',
                icon: const Icon(Icons.table_view),
                onPressed: () => showExportDialog(
                  context,
                  title: 'EKSPOR RIWAYAT PESANAN (CSV)',
                  content: buildOrdersCsv(shop.orders),
                  whatsappPhone: kSellerWhatsApp,
                ),
              ),
            ],
            bottom: TabBar(
              isScrollable: true,
              indicatorColor: AppColors.ink,
              labelColor: AppColors.ink,
              unselectedLabelColor: AppColors.muted,
              labelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
              tabs: [for (final s in _tabs) Tab(text: _label(s))],
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  controller: _search,
                  onChanged: _cari,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Cari no. pesanan, produk, atau penerima...',
                    hintStyle: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _search.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _search.clear();
                              _cari('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.mist,
                    contentPadding: EdgeInsets.zero,
                    border: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    for (final s in _tabs) _OrderList(status: s, found: _found),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final OrderStatus? status;
  final Set<String>? found;
  const _OrderList({required this.status, required this.found});

  @override
  Widget build(BuildContext context) {
    final all = shop.ordersByStatus(status);
    final orders = found == null
        ? all
        : all.where((o) => found!.contains(o.number)).toList();

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 52,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              found == null ? 'Belum ada pesanan' : 'Pesanan tidak ditemukan',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, i) => _OrderCard(order: orders[i]),
    );
  }
}

Widget _actionButton(String label, VoidCallback onTap, {bool filled = false}) {
  const textStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
  );
  const shape = RoundedRectangleBorder(borderRadius: BorderRadius.zero);
  const padding = EdgeInsets.symmetric(horizontal: 14);

  return SizedBox(
    height: 34,
    child: filled
        ? FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              padding: padding,
              shape: shape,
            ),
            child: Text(label, style: textStyle),
          )
        : OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              side: const BorderSide(color: AppColors.line),
              padding: padding,
              shape: shape,
            ),
            child: Text(label, style: textStyle),
          ),
  );
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  void _konfirmasiBatal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text(
          'BATALKAN PESANAN?',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        content: Text(
          'Pesanan ${order.number} akan dibatalkan dan stok dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('TIDAK'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _guard(context, () => shop.cancelOrder(order));
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text('YA, BATALKAN'),
          ),
        ],
      ),
    );
  }

  void _lacak(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => _TrackingSheet(order: order),
    );
  }

  void _beliLagi(BuildContext context) {
    final err = shop.reorder(order);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.of(context).pop();
    shop.goToPage(4);
  }

  List<Widget> _actions(BuildContext context) {
    switch (order.status) {
      case OrderStatus.dikemas:
        return [
          _actionButton('BATALKAN', () => _konfirmasiBatal(context)),
          _actionButton('LACAK', () => _lacak(context)),
          _actionButton(
            'SIMULASI KIRIM',
            () => _guard(context, () => shop.advanceOrder(order)),
            filled: true,
          ),
        ];
      case OrderStatus.dikirim:
        return [
          _actionButton('LACAK', () => _lacak(context)),
          _actionButton('PESANAN DITERIMA', () async {
            await _guard(context, () => shop.confirmReceived(order));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Pesanan selesai. Jangan lupa beri ulasan!'),
              ),
            );
          }, filled: true),
        ];
      case OrderStatus.selesai:
        return [
          _actionButton('LACAK', () => _lacak(context)),
          _actionButton('BELI LAGI', () => _beliLagi(context), filled: true),
        ];
      case OrderStatus.dibatalkan:
        return [
          _actionButton('BELI LAGI', () => _beliLagi(context), filled: true),
        ];
    }
  }

  Widget _link(IconData icon, String label, VoidCallback onTap) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 14),
      label: Text(
        label,
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
      ),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 30),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = statusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(border: Border.all(color: AppColors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.number,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        formatTanggal(order.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  color: color.withAlpha(28),
                  child: Text(
                    statusLabel(order.status).toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final item in order.items) _ItemRow(order: order, item: item),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(
              children: [
                Text(
                  '${order.itemCount} produk',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const Spacer(),
                const Text('Total Pesanan: ', style: TextStyle(fontSize: 12)),
                Text(
                  formatRupiah(order.total),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            child: Text(
              'Kirim ke: ${order.receiverName}, ${order.receiverAddress}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ),
          if (order.resi != null && order.status == OrderStatus.dikirim)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
              child: Text(
                '${order.courier}  •  Resi ${order.resi}',
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: _actions(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
            child: Wrap(
              children: [
                _link(
                  Icons.receipt_long_outlined,
                  'STRUK',
                  () => showExportDialog(
                    context,
                    title: 'STRUK ${order.number}',
                    content: buildReceiptText(order),
                    whatsappPhone: kSellerWhatsApp,
                  ),
                ),
                _link(
                  Icons.chat_outlined,
                  'WA PENJUAL',
                  () => openWhatsApp(
                    kSellerWhatsApp,
                    'Halo $kBrandName$kBrandSuffix, saya mau menanyakan pesanan ${order.number}.',
                  ),
                ),
                if (order.hasLocation)
                  _link(
                    Icons.map_outlined,
                    'LOKASI',
                    () => openMaps(order.lat!, order.lng!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final Order order;
  final OrderItem item;
  const _ItemRow({required this.order, required this.item});

  @override
  Widget build(BuildContext context) {
    final reviewed = shop.isReviewed(order.number, item.product.id);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: ProductImage(
              product: item.product,
              color: item.color,
              padding: const EdgeInsets.all(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.color.name}  •  EU ${item.size}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('x${item.qty}', style: const TextStyle(fontSize: 12)),
                    const Spacer(),
                    Text(
                      formatRupiah(item.product.price),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (order.status == OrderStatus.selesai) ...[
                  const SizedBox(height: 6),
                  reviewed
                      ? const Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 14,
                              color: Color(0xFF2E7D4F),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Sudah diulas',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        )
                      : TextButton(
                          onPressed: () => showReviewSheet(
                            context,
                            product: item.product,
                            variant: '${item.color.name}  •  EU ${item.size}',
                            orderNumber: order.number,
                          ),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 28),
                            foregroundColor: AppColors.accent,
                          ),
                          child: const Text(
                            'BERI ULASAN ★',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingSheet extends StatelessWidget {
  final Order order;
  const _TrackingSheet({required this.order});

  @override
  Widget build(BuildContext context) {
    final events = order.events.reversed.toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'LACAK PESANAN',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              order.number,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            Text(
              order.resi == null
                  ? 'Kurir: ${order.courier}  •  Resi belum tersedia'
                  : 'Kurir: ${order.courier}  •  Resi ${order.resi}',
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            for (var i = 0; i < events.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Column(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == 0 ? AppColors.ink : AppColors.line,
                            ),
                          ),
                          if (i != events.length - 1)
                            Expanded(
                              child: Container(width: 1, color: AppColors.line),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              events[i].text,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.3,
                                fontWeight: i == 0
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatTanggal(events[i].time),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
