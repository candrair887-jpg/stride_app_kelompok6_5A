import 'package:flutter/material.dart';

const Color kStarColor = Color(0xFFF5A623);

const List<String> _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

// 12 Des 2026, 14:30
String formatTanggal(DateTime d) {
  final jam = d.hour.toString().padLeft(2, '0');
  final menit = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${_bulan[d.month - 1]} ${d.year}, $jam:$menit';
}

String formatTanggalPendek(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]} ${d.year}';
