import 'package:flutter/material.dart';

enum ShoeStyle { low, high, slipOn }

class ProductColor {
  final String name;
  final int _upperHex;
  final int _soleHex;
  final int _accentHex;

  const ProductColor(this.name, this._upperHex, this._soleHex, this._accentHex);

  Color get upper => Color(_upperHex);
  Color get sole => Color(_soleHex);
  Color get accent => Color(_accentHex);

  // "Hitam Putih" -> "hitam-putih" (dipakai untuk nama file foto per warna)
  String get slug => name.toLowerCase().replaceAll(' ', '-');
}

class Product {
  final int id;
  final String name;
  final String brand;
  final String category;
  final int price;
  final int? oldPrice;
  final bool isNew;
  final String description;
  final String photoKey;
  final List<ProductColor> colors;

  // Opsional: link foto untuk warna pertama (foto di assets lebih diutamakan)
  final String imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.oldPrice,
    this.isNew = false,
    required this.description,
    required this.photoKey,
    required this.colors,
    this.imageUrl = '',
  });

  String get fullName => '$brand $name';
  ProductColor get defaultColor => colors.first;

  // Dipakai oleh ilustrasi bawaan
  Color get upper => defaultColor.upper;
  Color get sole => defaultColor.sole;
  Color get accent => defaultColor.accent;

  int get discountPercent {
    if (oldPrice == null || oldPrice! <= price) return 0;
    return (((oldPrice! - price) * 100) / oldPrice!).round();
  }

  bool get onSale => discountPercent > 0;

  ShoeStyle get style {
    switch (category) {
      case 'High Top':
        return ShoeStyle.high;
      case 'Slip-On':
        return ShoeStyle.slipOn;
      default:
        return ShoeStyle.low;
    }
  }
}

const List<String> kBrands = ['Nike', 'Adidas', 'New Balance', 'Puma', 'Vans'];

const List<String> kCategories = ['Low Top', 'High Top', 'Slip-On', 'Canvas'];

const Map<String, String> kCategoryInfo = {
  'Semua': 'Seluruh koleksi sepatu casual pria.',
  'Low Top': 'Ringan dan serbaguna untuk harian.',
  'High Top': 'Siluet tinggi, tampil beda.',
  'Slip-On': 'Praktis, tinggal masuk.',
  'Canvas': 'Kanvas adem bergaya klasik.',
};

const List<int> kSizes = [39, 40, 41, 42, 43, 44, 45];

const List<Product> kProducts = [
  Product(
    id: 1,
    name: "Air Force 1 '07",
    brand: 'Nike',
    category: 'Low Top',
    price: 1549000,
    isNew: true,
    photoKey: 'nike-air-force-1',
    description: 'Siluet basket klasik dengan midsole tebal yang empuk. Bersih, serbaguna, dan cocok untuk outfit harian.',
    colors: [
      ProductColor('Putih', 0xFFFAFAFA, 0xFFEFEFEF, 0xFFBDBDBD),
      ProductColor('Hitam', 0xFF1A1A1A, 0xFF2E2E2E, 0xFF555555),
      ProductColor('Biru Muda', 0xFFEAF2FA, 0xFFEFEFEF, 0xFF6FA8DC),
    ],
  ),
  Product(
    id: 2,
    name: 'Dunk Low',
    brand: 'Nike',
    category: 'Low Top',
    price: 1729000,
    isNew: true,
    photoKey: 'nike-dunk-low',
    description: 'Gaya basket retro berpotongan rendah dengan blok warna tegas. Favorit untuk tampilan streetwear.',
    colors: [
      ProductColor('Hitam Putih', 0xFF1A1A1A, 0xFFF2F2F2, 0xFFFFFFFF),
      ProductColor('Abu-abu', 0xFFB8BCC2, 0xFFF2F2F2, 0xFFFFFFFF),
      ProductColor('Hijau', 0xFF2F6B4F, 0xFFF2F2F2, 0xFFFFFFFF),
    ],
  ),
  Product(
    id: 3,
    name: "Blazer Mid '77",
    brand: 'Nike',
    category: 'High Top',
    price: 1549000,
    oldPrice: 1799000,
    photoKey: 'nike-blazer-mid',
    description: 'Siluet mid-top bergaya vintage dengan sol krem yang hangat. Memberi kesan klasik pada gaya kasualmu.',
    colors: [
      ProductColor('Putih', 0xFFF5F5F2, 0xFFE8DCC0, 0xFF111111),
      ProductColor('Hitam', 0xFF1B1B1B, 0xFFE8DCC0, 0xFFF5F5F2),
    ],
  ),
  Product(
    id: 4,
    name: 'Samba OG',
    brand: 'Adidas',
    category: 'Low Top',
    price: 1800000,
    isNew: true,
    photoKey: 'adidas-samba-og',
    description: 'Sepatu bergaya terrace klasik dengan sol gum. Ramping dan mudah dipadukan dengan celana apa pun.',
    colors: [
      ProductColor('Hitam', 0xFF1A1A1A, 0xFFD9C8A8, 0xFFFFFFFF),
      ProductColor('Putih', 0xFFF8F8F8, 0xFFD9C8A8, 0xFF1A1A1A),
    ],
  ),
  Product(
    id: 5,
    name: 'Stan Smith',
    brand: 'Adidas',
    category: 'Low Top',
    price: 1500000,
    photoKey: 'adidas-stan-smith',
    description: 'Sneakers tenis putih bersih dengan aksen di tumit. Minimalis dan tak lekang waktu.',
    colors: [
      ProductColor('Putih Hijau', 0xFFFFFFFF, 0xFFF0F0F0, 0xFF2E7D4F),
      ProductColor('Putih Navy', 0xFFFFFFFF, 0xFFF0F0F0, 0xFF23395B),
    ],
  ),
  Product(
    id: 6,
    name: 'Gazelle',
    brand: 'Adidas',
    category: 'Low Top',
    price: 1700000,
    oldPrice: 1999000,
    photoKey: 'adidas-gazelle',
    description: 'Siluet ramping dengan upper bertekstur lembut. Ringan dipakai untuk aktivitas di kota.',
    colors: [
      ProductColor('Biru', 0xFF2A4B7C, 0xFFD9C8A8, 0xFFFFFFFF),
      ProductColor('Abu-abu', 0xFF8E9299, 0xFFD9C8A8, 0xFFFFFFFF),
      ProductColor('Hitam', 0xFF1A1A1A, 0xFFD9C8A8, 0xFFFFFFFF),
    ],
  ),
  Product(
    id: 7,
    name: '574',
    brand: 'New Balance',
    category: 'Low Top',
    price: 1499000,
    photoKey: 'new-balance-574',
    description: 'Siluet retro runner yang nyaman dengan bantalan empuk. Cocok untuk berjalan seharian.',
    colors: [
      ProductColor('Abu-abu', 0xFFB4B7BC, 0xFFF1F1F1, 0xFFEDEDED),
      ProductColor('Navy', 0xFF2B3A55, 0xFFF1F1F1, 0xFFB4B7BC),
      ProductColor('Olive', 0xFF6B7350, 0xFFF1F1F1, 0xFFE7E1D2),
    ],
  ),
  Product(
    id: 8,
    name: '550',
    brand: 'New Balance',
    category: 'Low Top',
    price: 1899000,
    isNew: true,
    photoKey: 'new-balance-550',
    description: 'Gaya basket retro berpotongan rendah dengan tampilan bersih. Nyaman dan mudah dipadukan.',
    colors: [
      ProductColor('Putih Hijau', 0xFFFFFFFF, 0xFFF0F0F0, 0xFF2E7D4F),
      ProductColor('Putih Navy', 0xFFFFFFFF, 0xFFF0F0F0, 0xFF23395B),
    ],
  ),
  Product(
    id: 9,
    name: '530',
    brand: 'New Balance',
    category: 'Low Top',
    price: 1699000,
    photoKey: 'new-balance-530',
    description: 'Terinspirasi sepatu lari era 2000-an dengan midsole berlapis. Ringan dan bergaya sporty.',
    colors: [
      ProductColor('Silver', 0xFFD4D7DB, 0xFFF1F1F1, 0xFF9AA3AD),
      ProductColor('Putih Biru', 0xFFF4F4F4, 0xFFF1F1F1, 0xFF3F6FB5),
    ],
  ),
  Product(
    id: 10,
    name: 'Suede Classic XXI',
    brand: 'Puma',
    category: 'Low Top',
    price: 1299000,
    photoKey: 'puma-suede-classic',
    description: 'Sneakers suede klasik dengan strip khas di sisi. Tampil santai dan tetap rapi.',
    colors: [
      ProductColor('Hitam', 0xFF1A1A1A, 0xFFF5F5F5, 0xFFFFFFFF),
      ProductColor('Merah', 0xFFC62828, 0xFFF5F5F5, 0xFFFFFFFF),
      ProductColor('Biru', 0xFF23395B, 0xFFF5F5F5, 0xFFFFFFFF),
    ],
  ),
  Product(
    id: 11,
    name: 'Palermo',
    brand: 'Puma',
    category: 'Low Top',
    price: 1399000,
    oldPrice: 1599000,
    photoKey: 'puma-palermo',
    description: 'Gaya terrace retro dengan sol gum dan siluet ramping. Cocok untuk tampilan kasual vintage.',
    colors: [
      ProductColor('Cream', 0xFFE8DFCC, 0xFFD9C8A8, 0xFF2E7D4F),
      ProductColor('Biru', 0xFF2A4B7C, 0xFFD9C8A8, 0xFFF5F5F5),
    ],
  ),
  Product(
    id: 12,
    name: 'Smash v2',
    brand: 'Puma',
    category: 'Low Top',
    price: 799000,
    photoKey: 'puma-smash-v2',
    description: 'Sneakers tenis simpel dengan tampilan bersih. Harga bersahabat untuk dipakai harian.',
    colors: [
      ProductColor('Putih', 0xFFFFFFFF, 0xFFF0F0F0, 0xFF111111),
      ProductColor('Hitam', 0xFF1A1A1A, 0xFFF0F0F0, 0xFFFFFFFF),
    ],
  ),
  Product(
    id: 13,
    name: 'Old Skool',
    brand: 'Vans',
    category: 'Canvas',
    price: 999000,
    isNew: true,
    photoKey: 'vans-old-skool',
    description: 'Sepatu skate ikonik dengan garis samping khas. Awet, nyaman, dan selalu relevan.',
    colors: [
      ProductColor('Hitam Putih', 0xFF1A1A1A, 0xFFF5F5F5, 0xFFFFFFFF),
      ProductColor('Navy', 0xFF23395B, 0xFFF5F5F5, 0xFFFFFFFF),
      ProductColor('Merah', 0xFFB3282D, 0xFFF5F5F5, 0xFFFFFFFF),
    ],
  ),
  Product(
    id: 14,
    name: 'Sk8-Hi',
    brand: 'Vans',
    category: 'High Top',
    price: 1099000,
    photoKey: 'vans-sk8-hi',
    description: 'Siluet high top dengan kerah tinggi yang menopang pergelangan kaki. Tampilan skate yang tegas.',
    colors: [
      ProductColor('Hitam Putih', 0xFF1A1A1A, 0xFFF5F5F5, 0xFFFFFFFF),
      ProductColor('Putih', 0xFFF5F5F2, 0xFFF5F5F5, 0xFF111111),
    ],
  ),
  Product(
    id: 15,
    name: 'Classic Slip-On',
    brand: 'Vans',
    category: 'Slip-On',
    price: 899000,
    photoKey: 'vans-slip-on',
    description: 'Tanpa tali, tinggal masuk. Praktis untuk aktivitas santai sehari-hari.',
    colors: [
      ProductColor('Hitam', 0xFF1A1A1A, 0xFFF5F5F5, 0xFFFFFFFF),
      ProductColor('Navy', 0xFF23395B, 0xFFF5F5F5, 0xFFFFFFFF),
    ],
  ),
  Product(
    id: 16,
    name: 'Authentic',
    brand: 'Vans',
    category: 'Canvas',
    price: 799000,
    oldPrice: 899000,
    photoKey: 'vans-authentic',
    description: 'Kanvas ringan dengan siluet paling dasar. Simpel, bersih, dan mudah dipadukan.',
    colors: [
      ProductColor('Putih', 0xFFF5F5F2, 0xFFF5F5F5, 0xFF111111),
      ProductColor('Navy', 0xFF23395B, 0xFFF5F5F5, 0xFFFFFFFF),
      ProductColor('Hitam', 0xFF1A1A1A, 0xFFF5F5F5, 0xFFFFFFFF),
    ],
  ),
];
