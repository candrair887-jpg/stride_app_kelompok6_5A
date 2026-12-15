import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'pages/home_page.dart';
import 'pages/catalog_page.dart';
import 'pages/collections_page.dart';
import 'pages/wishlist_page.dart';
import 'pages/cart_page.dart';
import 'pages/orders_page.dart';
import 'store/shop_store.dart';
import 'widgets/product_image.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PhotoCatalog.init();
  try {
    await shop.init(); // buka SQLite, muat data, muat preferensi
    runApp(const StrideApp());
  } catch (e) {
    runApp(InitErrorApp(message: '$e'));
  }
}

// Ditampilkan jika database gagal dibuka (misalnya setup web belum dijalankan)
class InitErrorApp extends StatelessWidget {
  final String message;
  const InitErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Database gagal dibuka',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Jalankan perintah ini di terminal, lalu jalankan ulang aplikasi:\n\ndart run sqflite_common_ffi_web:setup',
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    message,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Agar halaman bisa digeser dengan mouse di Chrome
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class StrideApp extends StatelessWidget {
  const StrideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STRIDE.ID | Sepatu Casual Pria',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      scrollBehavior: const AppScrollBehavior(),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFE9E9E9),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    shop.pageJumper = _goTo;
  }

  @override
  void dispose() {
    shop.pageJumper = null;
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _AnnouncementBar(),
            _TopBar(onSearch: () => _goTo(1), onCart: () => _goTo(4)),
            _PageProgress(index: _index),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: const [
                  HomePage(),
                  CatalogPage(),
                  CollectionsPage(),
                  WishlistPage(),
                  CartPage(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(index: _index, onTap: _goTo),
    );
  }
}

class _AnnouncementBar extends StatelessWidget {
  const _AnnouncementBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.ink,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: const Text(
        'GRATIS ONGKIR MIN. RP 500.000  •  RETUR 14 HARI',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onSearch;
  final VoidCallback onCart;

  const _TopBar({required this.onSearch, required this.onCart});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(
        children: [
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: kBrandName,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                TextSpan(
                  text: kBrandSuffix,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onSearch,
            tooltip: 'Cari',
            icon: const Icon(Icons.search),
          ),
          ListenableBuilder(
            listenable: shop,
            builder: (context, _) => IconButton(
              onPressed: () => openOrders(context),
              tooltip: 'Pesanan saya',
              icon: Badge(
                isLabelVisible: shop.activeOrderCount > 0,
                label: Text('${shop.activeOrderCount}'),
                backgroundColor: AppColors.accent,
                child: const Icon(Icons.local_shipping_outlined),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: shop,
            builder: (context, _) => IconButton(
              onPressed: onCart,
              tooltip: 'Keranjang',
              icon: Badge(
                isLabelVisible: shop.cartCount > 0,
                label: Text('${shop.cartCount}'),
                backgroundColor: AppColors.accent,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageProgress extends StatelessWidget {
  final int index;
  const _PageProgress({required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (i) {
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            color: i == index ? AppColors.ink : AppColors.line,
          ),
        );
      }),
    );
  }
}

class _NavSpec {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _NavSpec(this.label, this.icon, this.activeIcon);
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.index, required this.onTap});

  static const List<_NavSpec> _items = [
    _NavSpec('BERANDA', Icons.home_outlined, Icons.home),
    _NavSpec('KATALOG', Icons.grid_view_outlined, Icons.grid_view),
    _NavSpec('KOLEKSI', Icons.category_outlined, Icons.category),
    _NavSpec('FAVORIT', Icons.favorite_border, Icons.favorite),
    _NavSpec('KERANJANG', Icons.shopping_bag_outlined, Icons.shopping_bag),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(_items.length, (i) {
              final spec = _items[i];
              final active = i == index;
              final color = active ? AppColors.ink : AppColors.muted;
              final Widget base = Icon(
                active ? spec.activeIcon : spec.icon,
                size: 22,
                color: color,
              );
              final Widget icon = i == 4
                  ? ListenableBuilder(
                      listenable: shop,
                      builder: (context, _) => Badge(
                        isLabelVisible: shop.cartCount > 0,
                        label: Text('${shop.cartCount}'),
                        backgroundColor: AppColors.accent,
                        child: base,
                      ),
                    )
                  : base;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 2,
                        width: active ? 28 : 0,
                        color: AppColors.ink,
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            icon,
                            const SizedBox(height: 3),
                            Text(
                              spec.label,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
