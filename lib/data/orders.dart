import 'products.dart';

// Kesalahan yang pesannya boleh ditampilkan ke pengguna
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

enum OrderStatus { dikemas, dikirim, selesai, dibatalkan }

String statusLabel(OrderStatus s) {
  if (s == OrderStatus.dikemas) return 'Dikemas';
  if (s == OrderStatus.dikirim) return 'Dikirim';
  if (s == OrderStatus.selesai) return 'Selesai';
  return 'Dibatalkan';
}

OrderStatus statusFromName(String name) {
  for (final s in OrderStatus.values) {
    if (s.name == name) return s;
  }
  return OrderStatus.dikemas;
}

class OrderItem {
  final Product product;
  final ProductColor color;
  final int size;
  final int qty;

  const OrderItem({
    required this.product,
    required this.color,
    required this.size,
    required this.qty,
  });

  int get total => product.price * qty;
}

class TrackEvent {
  final DateTime time;
  final String text;
  const TrackEvent(this.time, this.text);
}

class Order {
  final String number;
  final DateTime createdAt;
  final List<OrderItem> items;
  final int subtotal;
  final int shipping;
  final String courier;
  OrderStatus status;
  String? resi;
  final List<TrackEvent> events;
  final String receiverName;
  final String receiverPhone;
  final String receiverAddress;
  final double? lat;
  final double? lng;
  final String paymentMethod;

  Order({
    required this.number,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.courier,
    required this.status,
    this.resi,
    required this.events,
    required this.receiverName,
    required this.receiverPhone,
    required this.receiverAddress,
    this.lat,
    this.lng,
    this.paymentMethod = 'Bayar di Tempat (COD)',
  });

  int get total => subtotal + shipping;
  int get itemCount => items.fold(0, (sum, i) => sum + i.qty);
  bool get hasLocation => lat != null && lng != null;
}

class Address {
  final int? id;
  final String label;
  final String receiverName;
  final String phone;
  final String fullAddress;
  final String city;
  final double? lat;
  final double? lng;
  final bool isDefault;

  const Address({
    this.id,
    required this.label,
    required this.receiverName,
    required this.phone,
    required this.fullAddress,
    required this.city,
    this.lat,
    this.lng,
    this.isDefault = false,
  });

  bool get hasLocation => lat != null && lng != null;
  String get oneLine => '$fullAddress, $city';

  Address copyWith({bool? isDefault}) {
    return Address(
      id: id,
      label: label,
      receiverName: receiverName,
      phone: phone,
      fullAddress: fullAddress,
      city: city,
      lat: lat,
      lng: lng,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class Review {
  final int? id;
  final int productId;
  final String author;
  final int rating;
  final String comment;
  final DateTime date;
  final String? variant;
  final bool verified;
  final String? orderNumber;
  final String? photo;
  final bool mine;

  const Review({
    this.id,
    required this.productId,
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
    this.variant,
    this.verified = false,
    this.orderNumber,
    this.photo,
    this.mine = false,
  });
}
