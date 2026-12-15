import 'package:flutter/material.dart';

class AppColors {
  static const Color ink = Color(0xFF111111);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color mist = Color(0xFFF3F3F3);
  static const Color line = Color(0xFFE4E4E4);
  static const Color muted = Color(0xFF8A8A8A);
  static const Color accent = Color(0xFFD71920);
}

// Ganti nama toko di sini
const String kBrandName = 'STRIDE';
const String kBrandSuffix = '.ID';

const int kFreeShippingMin = 500000;
const int kShippingFee = 20000;

// 1299000 -> "Rp 1.299.000"
String formatRupiah(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    buf.write(s[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buf.write('.');
  }
  return 'Rp ${buf.toString()}';
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.ink,
      brightness: Brightness.light,
    ).copyWith(primary: AppColors.ink, onPrimary: Colors.white),
    splashFactory: NoSplash.splashFactory,
    dividerColor: AppColors.line,
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}
