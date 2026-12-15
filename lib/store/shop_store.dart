import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_theme.dart';
import '../data/app_database.dart';
import '../data/orders.dart';
import '../data/products.dart';

enum SortMode { terbaru, termurah, termahal }

class CartLine {
  final Product product;
  final ProductColor color;
  final int size;
  int qty;

  CartLine({
    required this.product,
    required this.color,
    required this.size,
    this.qty = 1,
  });

  int get total => product.price * qty;
}

Product productById(int id) => kProducts.firstWhere((p) => p.id == id);

const List<String> _couriers = ['J&T Express', 'JNE Reguler', 'SiCepat REG'];
const List<String> _seedNames = [
  'Rizky A.',
  'Dimas P.',
  'Fajar H.',
  'Bagas S.',
  'Andi M.',
  'Yoga R.',
  'Reza K.',
  'Hendra W.',
];
const List<int> _seedRatings = [5, 5, 4, 5, 4, 3, 5, 4];
const List<String> _seedComments = [
  'Kualitas mantap, sesuai deskripsi. Nyaman dipakai seharian.',
  'Barang sampai cepat dan packing rapi. Recommended!',
  'Ukurannya pas, bahannya enak di kaki. Puas banget.',
  'Warnanya bagus, aslinya lebih keren dari foto.',
  'Overall oke, hanya agak kaku di awal pemakaian.',
  'Lumayan, tapi pengiriman sedikit lama.',
  'Worth it untuk harganya. Pasti beli lagi.',
  'Desainnya simpel dan gampang dipadukan.',
];

// Satu sumber data. Data disimpan di SQLite (dan SharedPreferences),
// lalu di-cache di memori agar tampilan tetap cepat.
class ShopStore extends ChangeNotifier {
  final AppDatabase _dao = AppDatabase.instance;
  SharedPreferences? _prefs;

  Set<int> _favorites = {};
  final List<CartLine> _cart = [];
  List<Order> _orders = [];
  List<Review> _reviews = [];
  List<Address> _addresses = [];
  Map<int, int> _stock = {};
  int? _selectedAddressId;
  String _buyerName = '';

  String _category = 'Semua';
  String _brand = 'Semua';
  String _query = '';
  SortMode _sort = SortMode.terbaru;

  // Diisi oleh halaman utama agar halaman lain bisa pindah tab
  void Function(int page)? pageJumper;
  void goToPage(int page) => pageJumper?.call(page);

  // ===== INISIALISASI =====
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _buyerName = _prefs!.getString('buyer_name') ?? '';
    final sortIndex = (_prefs!.getInt('sort_mode') ?? 0).clamp(
      0,
      SortMode.values.length - 1,
    );
    _sort = SortMode.values[sortIndex.toInt()];

    await _dao.db; // buka database (akan error jika setup web belum dijalankan)
    if (await _dao.countOrders() == 0 && await _dao.countReviews() == 0) {
      await _seedSampleData();
    }
    _stock = await _dao.loadStock();
    _favorites = await _dao.loadFavorites();
    _reviews = await _dao.loadReviews();
    _orders = await _dao.loadOrders();
    _addresses = await _dao.loadAddresses();
    _selectedAddressId = _prefs!.getInt('selected_address_id');
    _restoreCart();
  }

  // ===== GETTER =====
  String get category => _category;
  String get brand => _brand;
  String get query => _query;
  SortMode get sort => _sort;
  String get buyerName => _buyerName;
  List<CartLine> get cart => List.unmodifiable(_cart);
  List<Address> get addresses => List.unmodifiable(_addresses);

  // ===== KATALOG =====
  List<Product> get filtered {
    final q = _query.trim().toLowerCase();
    final list = kProducts.where((p) {
      final okCategory = _category == 'Semua' || p.category == _category;
      final okBrand = _brand == 'Semua' || p.brand == _brand;
      final okQuery =
          q.isEmpty ||
          p.fullName.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return okCategory && okBrand && okQuery;
    }).toList();

    switch (_sort) {
      case SortMode.terbaru:
        list.sort((a, b) {
          final n = (b.isNew ? 1 : 0) - (a.isNew ? 1 : 0);
          return n != 0 ? n : b.id.compareTo(a.id);
        });
        break;
      case SortMode.termurah:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortMode.termahal:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
    }
    return list;
  }

  int countInCategory(String category) {
    if (category == 'Semua') return kProducts.length;
    return kProducts.where((p) => p.category == category).length;
  }

  int countInBrand(String brand) =>
      kProducts.where((p) => p.brand == brand).length;

  void setCategory(String value) {
    _category = value;
    notifyListeners();
  }

  void setBrand(String value) {
    _brand = value;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setSort(SortMode value) {
    _sort = value;
    _prefs?.setInt('sort_mode', value.index);
    notifyListeners();
  }

  void applyFilter({
    String category = 'Semua',
    String brand = 'Semua',
    String query = '',
  }) {
    _category = category;
    _brand = brand;
    _query = query;
    notifyListeners();
  }

  // ===== STOK =====
  int stockOf(int productId) => _stock[productId] ?? 0;

  // ===== FAVORIT =====
  bool isFavorite(int productId) => _favorites.contains(productId);

  List<Product> get favoriteProducts =>
      kProducts.where((p) => _favorites.contains(p.id)).toList();

  void toggleFavorite(int productId) {
    final nowFav = !_favorites.contains(productId);
    if (nowFav) {
      _favorites.add(productId);
    } else {
      _favorites.remove(productId);
    }
    _dao.setFavorite(productId, nowFav);
    notifyListeners();
  }

  // ===== KERANJANG (disimpan di SharedPreferences) =====
  int get cartCount => _cart.fold(0, (sum, l) => sum + l.qty);

  int get subtotal => _cart.fold(0, (sum, l) => sum + l.total);

  int get shipping {
    if (subtotal == 0) return 0;
    return subtotal >= kFreeShippingMin ? 0 : kShippingFee;
  }

  int get total => subtotal + shipping;

  int inCartQty(int productId) => _cart
      .where((l) => l.product.id == productId)
      .fold(0, (s, l) => s + l.qty);

  // Mengembalikan pesan kesalahan, atau null jika berhasil
  String? addToCart(
    Product product,
    ProductColor color,
    int size, {
    int qty = 1,
  }) {
    final stok = stockOf(product.id);
    if (stok <= 0) return 'Stok ${product.fullName} habis';
    final sudah = inCartQty(product.id);
    if (sudah + qty > stok) {
      return 'Stok tidak cukup. Tersisa $stok pasang, $sudah sudah ada di keranjang';
    }

    final i = _cart.indexWhere(
      (l) =>
          l.product.id == product.id &&
          l.color.name == color.name &&
          l.size == size,
    );
    if (i >= 0) {
      if (_cart[i].qty + qty > 10) return 'Maksimal 10 pasang per varian';
      _cart[i].qty += qty;
    } else {
      _cart.add(CartLine(product: product, color: color, size: size, qty: qty));
    }
    _saveCart();
    notifyListeners();
    return null;
  }

  String? changeQty(CartLine line, int delta) {
    if (delta > 0) {
      final stok = stockOf(line.product.id);
      if (inCartQty(line.product.id) + delta > stok) {
        return 'Stok ${line.product.fullName} hanya tersisa $stok pasang';
      }
      if (line.qty + delta > 10) return 'Maksimal 10 pasang per varian';
    }
    line.qty += delta;
    if (line.qty <= 0) _cart.remove(line);
    _saveCart();
    notifyListeners();
    return null;
  }

  void removeLine(CartLine line) {
    _cart.remove(line);
    _saveCart();
    notifyListeners();
  }

  void _saveCart() {
    final data = _cart
        .map(
          (l) => {
            'p': l.product.id,
            'c': l.color.name,
            's': l.size,
            'q': l.qty,
          },
        )
        .toList();
    _prefs?.setString('cart_v1', jsonEncode(data));
  }

  void _restoreCart() {
    _cart.clear();
    final raw = _prefs?.getString('cart_v1');
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      for (final e in list) {
        final m = e as Map<String, dynamic>;
        final matches = kProducts.where((p) => p.id == m['p']);
        if (matches.isEmpty) continue;
        final p = matches.first;
        final color = p.colors.firstWhere(
          (col) => col.name == m['c'],
          orElse: () => p.colors.first,
        );
        _cart.add(
          CartLine(
            product: p,
            color: color,
            size: m['s'] as int,
            qty: m['q'] as int,
          ),
        );
      }
    } catch (_) {
      _cart.clear();
    }
  }

  // ===== ALAMAT (CRUD) =====
  Address? get selectedAddress {
    if (_addresses.isEmpty) return null;
    for (final a in _addresses) {
      if (a.id == _selectedAddressId) return a;
    }
    for (final a in _addresses) {
      if (a.isDefault) return a;
    }
    return _addresses.first;
  }

  void selectAddress(Address a) {
    _selectedAddressId = a.id;
    if (a.id != null) _prefs?.setInt('selected_address_id', a.id!);
    notifyListeners();
  }

  // Mengembalikan pesan kesalahan, atau null jika berhasil
  Future<String?> saveAddress(Address a) async {
    if (a.id == null && _addresses.length >= 5) {
      return 'Maksimal 5 alamat tersimpan. Hapus salah satu dulu.';
    }
    final makeDefault = a.isDefault || _addresses.isEmpty;
    final toSave = a.copyWith(isDefault: makeDefault);

    if (toSave.id == null) {
      final newId = await _dao.insertAddress(toSave);
      _selectedAddressId = newId;
      _prefs?.setInt('selected_address_id', newId);
    } else {
      await _dao.updateAddress(toSave);
    }
    _addresses = await _dao.loadAddresses();

    if (makeDefault && toSave.receiverName.trim().isNotEmpty) {
      _buyerName = toSave.receiverName.trim();
      _prefs?.setString('buyer_name', _buyerName);
    }
    notifyListeners();
    return null;
  }

  Future<void> deleteAddress(Address a) async {
    await _dao.deleteAddress(a.id!);
    _addresses = await _dao.loadAddresses();
    if (_selectedAddressId == a.id) {
      _selectedAddressId = null;
      _prefs?.remove('selected_address_id');
    }
    notifyListeners();
  }

  Future<void> setDefaultAddress(Address a) async {
    await _dao.setDefaultAddress(a.id!);
    _addresses = await _dao.loadAddresses();
    notifyListeners();
  }

  // ===== PESANAN =====
  List<Order> get orders => List.unmodifiable(_orders);

  List<Order> ordersByStatus(OrderStatus? status) {
    if (status == null) return orders;
    return _orders.where((o) => o.status == status).toList();
  }

  int countByStatus(OrderStatus status) =>
      _orders.where((o) => o.status == status).length;

  int get activeOrderCount =>
      countByStatus(OrderStatus.dikemas) + countByStatus(OrderStatus.dikirim);

  // Pencarian SQL LIKE pada pesanan
  Future<List<Order>> searchOrders(String query) async {
    if (query.trim().isEmpty) return orders;
    final numbers = await _dao.searchOrderNumbers(query);
    return _orders.where((o) => numbers.contains(o.number)).toList();
  }

  Future<Set<String>> searchOrderNumbers(String query) =>
      _dao.searchOrderNumbers(query);

  // paymentMethod: label metode yang dipilih. paid: false untuk COD (bayar saat tiba)
  Future<Order> placeOrder({
    required String paymentMethod,
    required bool paid,
  }) async {
    if (_cart.isEmpty) throw const AppException('Keranjang masih kosong');
    final address = selectedAddress;
    if (address == null) {
      throw const AppException('Pilih atau tambahkan alamat pengiriman dulu');
    }

    final now = DateTime.now();
    final seq = await _dao.nextOrderSeq();
    final items = _cart
        .map(
          (l) => OrderItem(
            product: l.product,
            color: l.color,
            size: l.size,
            qty: l.qty,
          ),
        )
        .toList();

    final order = Order(
      number: 'SO-${now.year}-${seq.toString().padLeft(4, '0')}',
      createdAt: now,
      items: items,
      subtotal: subtotal,
      shipping: shipping,
      courier: _couriers[seq % _couriers.length],
      status: OrderStatus.dikemas,
      events: [
        TrackEvent(now, 'Pesanan dibuat. Metode pembayaran: $paymentMethod'),
        TrackEvent(
          now.add(const Duration(seconds: 1)),
          paid ? 'Pembayaran diterima. Penjual sedang mengemas pesananmu' : 'Bayar tunai saat paket tiba. Penjual sedang mengemas pesananmu',
        ),
      ],
      receiverName: address.receiverName,
      receiverPhone: address.phone,
      receiverAddress: address.oneLine,
      lat: address.lat,
      lng: address.lng,
      paymentMethod: paymentMethod,
    );

    await _dao.createOrderWithStock(order); // cek stok + simpan + potong stok
    _stock = await _dao.loadStock();
    _orders.insert(0, order);
    _cart.clear();
    _saveCart();
    notifyListeners();
    return order;
  }

  // Simulasi aksi penjual: dikemas -> dikirim
  Future<void> advanceOrder(Order o) async {
    if (o.status != OrderStatus.dikemas) return;
    final now = DateTime.now();
    final resi = 'STR${now.millisecondsSinceEpoch % 100000000}';
    final events = [
      TrackEvent(
        now,
        'Pesanan diserahkan ke kurir ${o.courier}. No. resi: $resi',
      ),
      TrackEvent(
        now.add(const Duration(seconds: 1)),
        'Paket dalam perjalanan ke alamat tujuan',
      ),
    ];
    await _dao.saveOrderProgress(o.number, OrderStatus.dikirim, resi, events);
    o.status = OrderStatus.dikirim;
    o.resi = resi;
    o.events.addAll(events);
    notifyListeners();
  }

  Future<void> confirmReceived(Order o) async {
    if (o.status != OrderStatus.dikirim) return;
    final event = TrackEvent(DateTime.now(), 'Paket diterima. Pesanan selesai');
    await _dao.saveOrderProgress(o.number, OrderStatus.selesai, o.resi, [
      event,
    ]);
    o.status = OrderStatus.selesai;
    o.events.add(event);
    notifyListeners();
  }

  Future<void> cancelOrder(Order o) async {
    if (o.status != OrderStatus.dikemas) return;
    final event = TrackEvent(DateTime.now(), 'Pesanan dibatalkan oleh pembeli');
    await _dao.cancelOrder(o, event); // stok dikembalikan
    _stock = await _dao.loadStock();
    o.status = OrderStatus.dibatalkan;
    o.events.add(event);
    notifyListeners();
  }

  String? reorder(Order o) {
    String? firstError;
    for (final i in o.items) {
      final err = addToCart(i.product, i.color, i.size, qty: i.qty);
      firstError ??= err;
    }
    return firstError;
  }

  // ===== ULASAN (CRUD) =====
  List<Review> reviewsFor(int productId) {
    final list = _reviews.where((r) => r.productId == productId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int reviewCountOf(int productId) =>
      _reviews.where((r) => r.productId == productId).length;

  double ratingOf(int productId) {
    final list = _reviews.where((r) => r.productId == productId).toList();
    if (list.isEmpty) return 0;
    final sum = list.fold(0, (s, r) => s + r.rating);
    return sum / list.length;
  }

  bool hasPurchased(int productId) => _orders.any(
    (o) =>
        o.status == OrderStatus.selesai &&
        o.items.any((i) => i.product.id == productId),
  );

  bool isReviewed(String orderNumber, int productId) => _reviews.any(
    (r) => r.mine && r.orderNumber == orderNumber && r.productId == productId,
  );

  void _validateReview(int rating, String comment) {
    if (rating < 1 || rating > 5)
      throw const AppException('Pilih rating 1 sampai 5 bintang');
    if (comment.trim().length < 5)
      throw const AppException('Ulasan minimal 5 karakter');
  }

  Future<void> addReview({
    required Product product,
    required int rating,
    required String comment,
    String? variant,
    String? orderNumber,
    String? photo,
  }) async {
    _validateReview(rating, comment);
    final r = Review(
      productId: product.id,
      author: _buyerName.isEmpty ? 'Kamu' : _buyerName,
      rating: rating,
      comment: comment.trim(),
      date: DateTime.now(),
      variant: variant,
      verified: hasPurchased(product.id),
      orderNumber: orderNumber,
      photo: photo,
      mine: true,
    );
    final id = await _dao.insertReview(r);
    _reviews.add(
      Review(
        id: id,
        productId: r.productId,
        author: r.author,
        rating: r.rating,
        comment: r.comment,
        date: r.date,
        variant: r.variant,
        verified: r.verified,
        orderNumber: r.orderNumber,
        photo: r.photo,
        mine: true,
      ),
    );
    notifyListeners();
  }

  Future<void> updateReview(
    Review old, {
    required int rating,
    required String comment,
    String? photo,
  }) async {
    _validateReview(rating, comment);
    final updated = Review(
      id: old.id,
      productId: old.productId,
      author: old.author,
      rating: rating,
      comment: comment.trim(),
      date: old.date,
      variant: old.variant,
      verified: old.verified,
      orderNumber: old.orderNumber,
      photo: photo,
      mine: old.mine,
    );
    await _dao.updateReview(updated);
    final i = _reviews.indexWhere((r) => r.id == old.id);
    if (i >= 0) _reviews[i] = updated;
    notifyListeners();
  }

  Future<void> deleteReview(Review r) async {
    if (r.id == null) return;
    await _dao.deleteReview(r.id!);
    _reviews.removeWhere((x) => x.id == r.id);
    notifyListeners();
  }

  // ===== DATA CONTOH (hanya saat database pertama kali dibuat) =====
  Order _seedOrder({
    required String number,
    required DateTime createdAt,
    required List<OrderItem> items,
    required String courier,
    required OrderStatus status,
    required String paymentMethod,
    String? resi,
  }) {
    final sub = items.fold(0, (s, i) => s + i.total);
    final events = <TrackEvent>[
      TrackEvent(
        createdAt,
        'Pesanan dibuat. Metode pembayaran: $paymentMethod',
      ),
      TrackEvent(
        createdAt.add(const Duration(seconds: 1)),
        'Pembayaran diterima. Penjual sedang mengemas pesananmu',
      ),
    ];
    if (status == OrderStatus.dikirim || status == OrderStatus.selesai) {
      events.add(
        TrackEvent(
          createdAt.add(const Duration(hours: 5)),
          'Pesanan diserahkan ke kurir $courier. No. resi: $resi',
        ),
      );
      events.add(
        TrackEvent(
          createdAt.add(const Duration(hours: 20)),
          'Paket dalam perjalanan ke alamat tujuan',
        ),
      );
    }
    if (status == OrderStatus.selesai) {
      events.add(
        TrackEvent(
          createdAt.add(const Duration(days: 2)),
          'Paket diterima. Pesanan selesai',
        ),
      );
    }
    return Order(
      number: number,
      createdAt: createdAt,
      items: items,
      subtotal: sub,
      shipping: sub >= kFreeShippingMin ? 0 : kShippingFee,
      courier: courier,
      status: status,
      resi: resi,
      events: events,
      receiverName: 'Pembeli Contoh',
      receiverPhone: '081234567890',
      receiverAddress: 'Jl. Contoh No. 1, Banjarmasin',
      lat: -3.3194,
      lng: 114.5908,
      paymentMethod: paymentMethod,
    );
  }

  Future<void> _seedSampleData() async {
    final now = DateTime.now();

    await _dao.insertAddress(
      const Address(
        label: 'Rumah',
        receiverName: 'Pembeli Contoh',
        phone: '081234567890',
        fullAddress: 'Jl. Contoh No. 1',
        city: 'Banjarmasin',
        lat: -3.3194,
        lng: 114.5908,
        isDefault: true,
      ),
    );

    final oldSkool = productById(13);
    final af1 = productById(1);
    final samba = productById(4);

    await _dao.insertOrder(
      _seedOrder(
        number: 'SO-2026-0001',
        createdAt: now.subtract(const Duration(days: 9)),
        items: [
          OrderItem(
            product: oldSkool,
            color: oldSkool.colors.first,
            size: 42,
            qty: 1,
          ),
        ],
        courier: 'J&T Express',
        status: OrderStatus.selesai,
        paymentMethod: 'Transfer Bank BCA',
        resi: 'JT5012345678',
      ),
    );
    await _dao.insertOrder(
      _seedOrder(
        number: 'SO-2026-0002',
        createdAt: now.subtract(const Duration(days: 1)),
        items: [
          OrderItem(product: af1, color: af1.colors.first, size: 43, qty: 1),
          OrderItem(
            product: samba,
            color: samba.colors.first,
            size: 42,
            qty: 1,
          ),
        ],
        courier: 'JNE Reguler',
        status: OrderStatus.dikirim,
        paymentMethod: 'QRIS',
        resi: 'JNE0098765432',
      ),
    );

    final reviews = <Review>[];
    for (final p in kProducts) {
      for (var k = 0; k < 3; k++) {
        final idx = (p.id + k * 3) % _seedComments.length;
        reviews.add(
          Review(
            productId: p.id,
            author: _seedNames[(p.id * 2 + k) % _seedNames.length],
            rating: _seedRatings[idx],
            comment: _seedComments[idx],
            date: now.subtract(Duration(days: p.id + k * 6 + 2)),
            variant:
                '${p.colors[k % p.colors.length].name}  •  EU ${kSizes[(p.id + k) % kSizes.length]}',
            verified: true,
          ),
        );
      }
    }
    await _dao.insertReviews(reviews);
  }
}

final ShopStore shop = ShopStore();
