import 'package:flutter/material.dart';

class PaymentMethod {
  final String id;
  final String label;
  final String note;
  final IconData icon;
  final String? vaPrefix;

  const PaymentMethod({
    required this.id,
    required this.label,
    required this.note,
    required this.icon,
    this.vaPrefix,
  });

  bool get isCod => id == 'cod';
  bool get isQris => id == 'qris';
  bool get isBank => vaPrefix != null;
}

const List<PaymentMethod> kPaymentMethods = [
  PaymentMethod(
    id: 'cod',
    label: 'Bayar di Tempat (COD)',
    note: 'Bayar tunai saat paket tiba',
    icon: Icons.payments_outlined,
  ),
  PaymentMethod(
    id: 'bca',
    label: 'Transfer Bank BCA',
    note: 'Virtual Account BCA',
    icon: Icons.account_balance_outlined,
    vaPrefix: '39201',
  ),
  PaymentMethod(
    id: 'bni',
    label: 'Transfer Bank BNI',
    note: 'Virtual Account BNI',
    icon: Icons.account_balance_outlined,
    vaPrefix: '8808',
  ),
  PaymentMethod(
    id: 'mandiri',
    label: 'Transfer Bank Mandiri',
    note: 'Virtual Account Mandiri',
    icon: Icons.account_balance_outlined,
    vaPrefix: '88608',
  ),
  PaymentMethod(
    id: 'qris',
    label: 'QRIS',
    note: 'Scan lewat e-wallet atau m-banking',
    icon: Icons.qr_code_2,
  ),
  PaymentMethod(
    id: 'dana',
    label: 'DANA',
    note: 'Bayar lewat aplikasi DANA',
    icon: Icons.account_balance_wallet_outlined,
  ),
];
