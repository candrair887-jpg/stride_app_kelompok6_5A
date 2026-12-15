import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'orders.dart';
import 'products.dart';

// Stok awal per produk (contoh): produk 9 habis, produk 12 menipis
const Map<int, int> _stokKhusus = {9: 0, 12: 2};

const String _defaultPayment = 'Bayar di Tempat (COD)';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  static Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return openDatabase(
        'stride.db',
        version: 3,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    }
    final path = join(await getDatabasesPath(), 'stride.db');
    return openDatabase(
      path,
      version: 3,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database d) async {
    await d.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database d, int version) async {
    await d.execute('''
      CREATE TABLE produk_stok (
        id_produk INTEGER PRIMARY KEY,
        stok INTEGER NOT NULL CHECK (stok >= 0)
      )
    ''');
    await d.execute('''
      CREATE TABLE alamat (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        label TEXT NOT NULL,
        nama_penerima TEXT NOT NULL,
        telepon TEXT NOT NULL,
        alamat_lengkap TEXT NOT NULL,
        kota TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await d.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor TEXT UNIQUE NOT NULL,
        tanggal TEXT NOT NULL,
        status TEXT NOT NULL,
        kurir TEXT NOT NULL,
        resi TEXT,
        subtotal INTEGER NOT NULL,
        ongkir INTEGER NOT NULL,
        id_alamat INTEGER,
        nama_penerima TEXT NOT NULL,
        telepon TEXT NOT NULL,
        alamat_lengkap TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        metode_bayar TEXT NOT NULL DEFAULT '$_defaultPayment'
      )
    ''');
    await d.execute('''
      CREATE TABLE detail_pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_pesanan INTEGER NOT NULL,
        id_produk INTEGER NOT NULL,
        nama_produk TEXT NOT NULL,
        warna TEXT NOT NULL,
        ukuran INTEGER NOT NULL,
        qty INTEGER NOT NULL CHECK (qty > 0),
        harga INTEGER NOT NULL,
        FOREIGN KEY (id_pesanan) REFERENCES pesanan (id) ON DELETE CASCADE
      )
    ''');
    await d.execute('''
      CREATE TABLE riwayat_pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_pesanan INTEGER NOT NULL,
        waktu TEXT NOT NULL,
        keterangan TEXT NOT NULL,
        FOREIGN KEY (id_pesanan) REFERENCES pesanan (id) ON DELETE CASCADE
      )
    ''');
    await d.execute('''
      CREATE TABLE ulasan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_produk INTEGER NOT NULL,
        penulis TEXT NOT NULL,
        rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
        komentar TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        varian TEXT,
        verified INTEGER NOT NULL DEFAULT 0,
        nomor_pesanan TEXT,
        foto_base64 TEXT,
        milik_sendiri INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await d.execute('CREATE TABLE favorit (id_produk INTEGER PRIMARY KEY)');

    for (final p in kProducts) {
      await d.insert('produk_stok', {
        'id_produk': p.id,
        'stok': _stokKhusus[p.id] ?? (6 + (p.id * 7) % 18),
      });
    }
  }

  // Jalur migrasi bertahap
  Future<void> _onUpgrade(Database d, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v1 -> v2: foto pada ulasan
      await d.execute('ALTER TABLE ulasan ADD COLUMN foto_base64 TEXT');
    }
    if (oldVersion < 3) {
      // v2 -> v3: metode pembayaran pada pesanan
      await d.execute(
        "ALTER TABLE pesanan ADD COLUMN metode_bayar TEXT NOT NULL DEFAULT '$_defaultPayment'",
      );
    }
  }

  // ===== UMUM =====
  Future<int> countOrders() async {
    final d = await db;
    return Sqflite.firstIntValue(
          await d.rawQuery('SELECT COUNT(*) FROM pesanan'),
        ) ??
        0;
  }

  Future<int> countReviews() async {
    final d = await db;
    return Sqflite.firstIntValue(
          await d.rawQuery('SELECT COUNT(*) FROM ulasan'),
        ) ??
        0;
  }

  // ===== STOK =====
  Future<Map<int, int>> loadStock() async {
    final d = await db;
    final rows = await d.query('produk_stok');
    return {for (final r in rows) (r['id_produk'] as int): (r['stok'] as int)};
  }

  // ===== FAVORIT =====
  Future<Set<int>> loadFavorites() async {
    final d = await db;
    final rows = await d.query('favorit');
    return rows.map((r) => r['id_produk'] as int).toSet();
  }

  Future<void> setFavorite(int productId, bool fav) async {
    final d = await db;
    if (fav) {
      await d.insert('favorit', {
        'id_produk': productId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await d.delete('favorit', where: 'id_produk = ?', whereArgs: [productId]);
    }
  }

  // ===== ALAMAT (CRUD) =====
  Map<String, Object?> _addressMap(Address a) => {
    'label': a.label,
    'nama_penerima': a.receiverName,
    'telepon': a.phone,
    'alamat_lengkap': a.fullAddress,
    'kota': a.city,
    'latitude': a.lat,
    'longitude': a.lng,
    'is_default': a.isDefault ? 1 : 0,
  };

  Future<void> _ensureDefault(DatabaseExecutor ex) async {
    final n =
        Sqflite.firstIntValue(
          await ex.rawQuery('SELECT COUNT(*) FROM alamat WHERE is_default = 1'),
        ) ??
        0;
    if (n == 0) {
      await ex.rawUpdate(
        'UPDATE alamat SET is_default = 1 WHERE id = (SELECT MIN(id) FROM alamat)',
      );
    }
  }

  Future<List<Address>> loadAddresses() async {
    final d = await db;
    final rows = await d.query('alamat', orderBy: 'is_default DESC, id ASC');
    return rows
        .map(
          (r) => Address(
            id: r['id'] as int,
            label: r['label'] as String,
            receiverName: r['nama_penerima'] as String,
            phone: r['telepon'] as String,
            fullAddress: r['alamat_lengkap'] as String,
            city: r['kota'] as String,
            lat: (r['latitude'] as num?)?.toDouble(),
            lng: (r['longitude'] as num?)?.toDouble(),
            isDefault: (r['is_default'] as int) == 1,
          ),
        )
        .toList();
  }

  Future<int> insertAddress(Address a) async {
    final d = await db;
    return d.transaction<int>((txn) async {
      if (a.isDefault) await txn.rawUpdate('UPDATE alamat SET is_default = 0');
      final id = await txn.insert('alamat', _addressMap(a));
      await _ensureDefault(txn);
      return id;
    });
  }

  Future<void> updateAddress(Address a) async {
    final d = await db;
    await d.transaction((txn) async {
      if (a.isDefault) await txn.rawUpdate('UPDATE alamat SET is_default = 0');
      await txn.update(
        'alamat',
        _addressMap(a),
        where: 'id = ?',
        whereArgs: [a.id],
      );
      await _ensureDefault(txn);
    });
  }

  Future<void> deleteAddress(int id) async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.delete('alamat', where: 'id = ?', whereArgs: [id]);
      await _ensureDefault(txn);
    });
  }

  Future<void> setDefaultAddress(int id) async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.rawUpdate('UPDATE alamat SET is_default = 0');
      await txn.update(
        'alamat',
        {'is_default': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // ===== PESANAN =====
  Future<int> nextOrderSeq() async {
    final d = await db;
    final rows = await d.rawQuery(
      'SELECT COALESCE(MAX(id), 0) + 1 AS n FROM pesanan',
    );
    return rows.first['n'] as int;
  }

  Future<void> _insertOrderRows(DatabaseExecutor ex, Order o) async {
    final id = await ex.insert('pesanan', {
      'nomor': o.number,
      'tanggal': o.createdAt.toIso8601String(),
      'status': o.status.name,
      'kurir': o.courier,
      'resi': o.resi,
      'subtotal': o.subtotal,
      'ongkir': o.shipping,
      'nama_penerima': o.receiverName,
      'telepon': o.receiverPhone,
      'alamat_lengkap': o.receiverAddress,
      'latitude': o.lat,
      'longitude': o.lng,
      'metode_bayar': o.paymentMethod,
    });
    for (final i in o.items) {
      await ex.insert('detail_pesanan', {
        'id_pesanan': id,
        'id_produk': i.product.id,
        'nama_produk': i.product.fullName,
        'warna': i.color.name,
        'ukuran': i.size,
        'qty': i.qty,
        'harga': i.product.price,
      });
    }
    for (final e in o.events) {
      await ex.insert('riwayat_pesanan', {
        'id_pesanan': id,
        'waktu': e.time.toIso8601String(),
        'keterangan': e.text,
      });
    }
  }

  // Untuk data contoh (stok tidak diubah)
  Future<void> insertOrder(Order o) async {
    final d = await db;
    await _insertOrderRows(d, o);
  }

  // Pesanan baru: cek stok, simpan pesanan, potong stok (satu transaksi atomik)
  Future<void> createOrderWithStock(Order o) async {
    final d = await db;
    await d.transaction((txn) async {
      final need = <int, int>{};
      for (final i in o.items) {
        need[i.product.id] = (need[i.product.id] ?? 0) + i.qty;
      }
      for (final e in need.entries) {
        final rows = await txn.query(
          'produk_stok',
          columns: ['stok'],
          where: 'id_produk = ?',
          whereArgs: [e.key],
        );
        final stok = rows.isEmpty ? 0 : rows.first['stok'] as int;
        if (stok < e.value) {
          final name = kProducts.firstWhere((p) => p.id == e.key).fullName;
          throw AppException('Stok $name tidak mencukupi (sisa $stok pasang)');
        }
      }
      await _insertOrderRows(txn, o);
      for (final e in need.entries) {
        await txn.rawUpdate(
          'UPDATE produk_stok SET stok = stok - ? WHERE id_produk = ?',
          [e.value, e.key],
        );
      }
    });
  }

  Future<void> saveOrderProgress(
    String number,
    OrderStatus status,
    String? resi,
    List<TrackEvent> events,
  ) async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.update(
        'pesanan',
        {'status': status.name, 'resi': resi},
        where: 'nomor = ?',
        whereArgs: [number],
      );
      for (final e in events) {
        await txn.rawInsert(
          'INSERT INTO riwayat_pesanan (id_pesanan, waktu, keterangan) '
          'SELECT id, ?, ? FROM pesanan WHERE nomor = ?',
          [e.time.toIso8601String(), e.text, number],
        );
      }
    });
  }

  // Batalkan pesanan dan kembalikan stok
  Future<void> cancelOrder(Order o, TrackEvent event) async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.update(
        'pesanan',
        {'status': OrderStatus.dibatalkan.name},
        where: 'nomor = ?',
        whereArgs: [o.number],
      );
      await txn.rawInsert(
        'INSERT INTO riwayat_pesanan (id_pesanan, waktu, keterangan) '
        'SELECT id, ?, ? FROM pesanan WHERE nomor = ?',
        [event.time.toIso8601String(), event.text, o.number],
      );
      for (final i in o.items) {
        await txn.rawUpdate(
          'UPDATE produk_stok SET stok = stok + ? WHERE id_produk = ?',
          [i.qty, i.product.id],
        );
      }
    });
  }

  Future<List<Order>> loadOrders() async {
    final d = await db;
    final rows = await d.query('pesanan', orderBy: 'id DESC');
    final detailRows = await d.query('detail_pesanan', orderBy: 'id ASC');
    final eventRows = await d.query('riwayat_pesanan', orderBy: 'id ASC');

    final itemsBy = <int, List<OrderItem>>{};
    for (final r in detailRows) {
      final matches = kProducts.where((p) => p.id == r['id_produk']);
      if (matches.isEmpty) continue;
      final product = matches.first;
      final color = product.colors.firstWhere(
        (c) => c.name == r['warna'],
        orElse: () => product.colors.first,
      );
      (itemsBy[r['id_pesanan'] as int] ??= <OrderItem>[]).add(
        OrderItem(
          product: product,
          color: color,
          size: r['ukuran'] as int,
          qty: r['qty'] as int,
        ),
      );
    }

    final eventsBy = <int, List<TrackEvent>>{};
    for (final r in eventRows) {
      (eventsBy[r['id_pesanan'] as int] ??= <TrackEvent>[]).add(
        TrackEvent(
          DateTime.parse(r['waktu'] as String),
          r['keterangan'] as String,
        ),
      );
    }

    return rows.map((r) {
      final id = r['id'] as int;
      return Order(
        number: r['nomor'] as String,
        createdAt: DateTime.parse(r['tanggal'] as String),
        items: itemsBy[id] ?? <OrderItem>[],
        subtotal: r['subtotal'] as int,
        shipping: r['ongkir'] as int,
        courier: r['kurir'] as String,
        status: statusFromName(r['status'] as String),
        resi: r['resi'] as String?,
        events: eventsBy[id] ?? <TrackEvent>[],
        receiverName: r['nama_penerima'] as String,
        receiverPhone: r['telepon'] as String,
        receiverAddress: r['alamat_lengkap'] as String,
        lat: (r['latitude'] as num?)?.toDouble(),
        lng: (r['longitude'] as num?)?.toDouble(),
        paymentMethod: (r['metode_bayar'] as String?) ?? _defaultPayment,
      );
    }).toList();
  }

  // Pencarian SQL LIKE: nomor pesanan, nama produk, nama penerima, atau metode bayar
  Future<Set<String>> searchOrderNumbers(String query) async {
    final d = await db;
    final like = '%${query.trim()}%';
    final rows = await d.rawQuery(
      '''
      SELECT DISTINCT p.nomor AS nomor
      FROM pesanan p
      LEFT JOIN detail_pesanan dp ON dp.id_pesanan = p.id
      WHERE p.nomor LIKE ? OR dp.nama_produk LIKE ? OR p.nama_penerima LIKE ?
         OR p.metode_bayar LIKE ?
    ''',
      [like, like, like, like],
    );
    return rows.map((r) => r['nomor'] as String).toSet();
  }

  // ===== ULASAN (CRUD) =====
  Map<String, Object?> _reviewMap(Review r) => {
    'id_produk': r.productId,
    'penulis': r.author,
    'rating': r.rating,
    'komentar': r.comment,
    'tanggal': r.date.toIso8601String(),
    'varian': r.variant,
    'verified': r.verified ? 1 : 0,
    'nomor_pesanan': r.orderNumber,
    'foto_base64': r.photo,
    'milik_sendiri': r.mine ? 1 : 0,
  };

  Future<List<Review>> loadReviews() async {
    final d = await db;
    final rows = await d.query('ulasan', orderBy: 'id ASC');
    return rows
        .map(
          (r) => Review(
            id: r['id'] as int,
            productId: r['id_produk'] as int,
            author: r['penulis'] as String,
            rating: r['rating'] as int,
            comment: r['komentar'] as String,
            date: DateTime.parse(r['tanggal'] as String),
            variant: r['varian'] as String?,
            verified: (r['verified'] as int) == 1,
            orderNumber: r['nomor_pesanan'] as String?,
            photo: r['foto_base64'] as String?,
            mine: (r['milik_sendiri'] as int) == 1,
          ),
        )
        .toList();
  }

  Future<int> insertReview(Review r) async {
    final d = await db;
    return d.insert('ulasan', _reviewMap(r));
  }

  Future<void> insertReviews(List<Review> list) async {
    final d = await db;
    final batch = d.batch();
    for (final r in list) {
      batch.insert('ulasan', _reviewMap(r));
    }
    await batch.commit(noResult: true);
  }

  Future<void> updateReview(Review r) async {
    final d = await db;
    await d.update('ulasan', _reviewMap(r), where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> deleteReview(int id) async {
    final d = await db;
    await d.delete('ulasan', where: 'id = ?', whereArgs: [id]);
  }
}
