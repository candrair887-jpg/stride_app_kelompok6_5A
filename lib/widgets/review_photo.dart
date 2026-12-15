import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

// Menampilkan foto ulasan yang tersimpan sebagai data URI Base64
class ReviewPhoto extends StatelessWidget {
  final String data;
  final double size;

  const ReviewPhoto({super.key, required this.data, this.size = 84});

  @override
  Widget build(BuildContext context) {
    try {
      final comma = data.indexOf(',');
      final bytes = base64Decode(comma >= 0 ? data.substring(comma + 1) : data);
      return SizedBox(
        width: size,
        height: size,
        child: Image.memory(bytes, fit: BoxFit.cover),
      );
    } catch (_) {
      return SizedBox(
        width: size,
        height: size,
        child: const ColoredBox(
          color: AppColors.mist,
          child: Icon(Icons.broken_image_outlined, color: AppColors.muted),
        ),
      );
    }
  }
}
