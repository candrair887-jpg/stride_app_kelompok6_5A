import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/products.dart';

// Ilustrasi sepatu yang digambar lewat kode (tanpa file gambar)
class SneakerPainter extends CustomPainter {
  final Color upper;
  final Color sole;
  final Color accent;
  final ShoeStyle style;

  const SneakerPainter({
    required this.upper,
    required this.sole,
    required this.accent,
    required this.style,
  });

  Path _upperPath(double w, double h) {
    final p = Path()..moveTo(w * 0.10, h * 0.72);
    switch (style) {
      case ShoeStyle.high:
        p.cubicTo(w * 0.07, h * 0.55, w * 0.06, h * 0.32, w * 0.10, h * 0.14);
        p.cubicTo(w * 0.13, h * 0.08, w * 0.30, h * 0.08, w * 0.40, h * 0.14);
        p.cubicTo(w * 0.46, h * 0.24, w * 0.54, h * 0.34, w * 0.66, h * 0.42);
        break;
      case ShoeStyle.slipOn:
        p.cubicTo(w * 0.07, h * 0.62, w * 0.07, h * 0.48, w * 0.11, h * 0.38);
        p.cubicTo(w * 0.16, h * 0.34, w * 0.30, h * 0.40, w * 0.42, h * 0.38);
        p.cubicTo(w * 0.52, h * 0.36, w * 0.58, h * 0.40, w * 0.66, h * 0.43);
        break;
      case ShoeStyle.low:
        p.cubicTo(w * 0.07, h * 0.60, w * 0.06, h * 0.45, w * 0.10, h * 0.32);
        p.cubicTo(w * 0.14, h * 0.27, w * 0.22, h * 0.30, w * 0.28, h * 0.36);
        p.cubicTo(w * 0.33, h * 0.30, w * 0.37, h * 0.20, w * 0.42, h * 0.17);
        p.cubicTo(w * 0.50, h * 0.26, w * 0.56, h * 0.36, w * 0.66, h * 0.42);
        break;
    }
    p.cubicTo(w * 0.80, h * 0.46, w * 0.92, h * 0.52, w * 0.95, h * 0.64);
    p.lineTo(w * 0.95, h * 0.72);
    p.close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset o(double x, double y) => Offset(x * w, y * h);

    // Bayangan
    canvas.drawOval(
      Rect.fromCenter(center: o(0.51, 0.90), width: w * 0.88, height: h * 0.07),
      Paint()..color = Colors.black.withAlpha(28),
    );

    // Sol
    final soleRect = RRect.fromLTRBR(
      w * 0.04,
      h * 0.70,
      w * 0.97,
      h * 0.85,
      Radius.circular(h * 0.07),
    );
    canvas.drawRRect(soleRect, Paint()..color = sole);
    canvas.drawRRect(
      soleRect,
      Paint()
        ..color = Colors.black.withAlpha(30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.010,
    );
    canvas.drawLine(
      o(0.08, 0.775),
      o(0.93, 0.775),
      Paint()
        ..color = Colors.black.withAlpha(22)
        ..strokeWidth = h * 0.012,
    );

    // Upper
    final path = _upperPath(w, h);
    canvas.drawPath(path, Paint()..color = upper);

    // Bayangan toe cap
    final toe = Path()
      ..moveTo(w * 0.76, h * 0.455)
      ..cubicTo(w * 0.88, h * 0.49, w * 0.94, h * 0.56, w * 0.95, h * 0.64)
      ..lineTo(w * 0.95, h * 0.72)
      ..lineTo(w * 0.80, h * 0.72)
      ..cubicTo(w * 0.82, h * 0.62, w * 0.80, h * 0.52, w * 0.76, h * 0.455)
      ..close();
    canvas.drawPath(toe, Paint()..color = Colors.black.withAlpha(20));

    // Strip samping + tab tumit
    if (style != ShoeStyle.slipOn) {
      final stripe = Path()
        ..moveTo(w * 0.18, h * 0.64)
        ..cubicTo(w * 0.34, h * 0.64, w * 0.48, h * 0.57, w * 0.60, h * 0.46);
      canvas.drawPath(
        stripe,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.05
          ..strokeCap = StrokeCap.round,
      );
      final high = style == ShoeStyle.high;
      canvas.drawRRect(
        RRect.fromLTRBR(
          w * 0.075,
          h * (high ? 0.22 : 0.36),
          w * 0.115,
          h * (high ? 0.40 : 0.52),
          Radius.circular(h * 0.02),
        ),
        Paint()..color = accent,
      );
    }

    // Tali / strap
    final laceColor = upper.computeLuminance() > 0.55
        ? const Color(0xFF9A9A9A)
        : Colors.white.withAlpha(235);
    final lace = Paint()
      ..color = laceColor
      ..strokeWidth = h * 0.022
      ..strokeCap = StrokeCap.round;

    if (style == ShoeStyle.low) {
      for (final pt in const [
        Offset(0.46, 0.23),
        Offset(0.51, 0.285),
        Offset(0.56, 0.335),
        Offset(0.61, 0.385),
      ]) {
        canvas.drawLine(o(pt.dx, pt.dy), o(pt.dx - 0.07, pt.dy + 0.06), lace);
      }
    } else if (style == ShoeStyle.high) {
      for (final pt in const [
        Offset(0.43, 0.20),
        Offset(0.48, 0.255),
        Offset(0.53, 0.31),
        Offset(0.58, 0.36),
        Offset(0.62, 0.40),
      ]) {
        canvas.drawLine(o(pt.dx, pt.dy), o(pt.dx - 0.07, pt.dy + 0.06), lace);
      }
    } else {
      canvas.drawRRect(
        RRect.fromLTRBR(
          w * 0.50,
          h * 0.395,
          w * 0.66,
          h * 0.46,
          Radius.circular(h * 0.03),
        ),
        Paint()..color = accent,
      );
    }

    // Garis tepi
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withAlpha(45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.012
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant SneakerPainter old) =>
      old.upper != upper ||
      old.sole != sole ||
      old.accent != accent ||
      old.style != style;
}

// Sepatu saja, tanpa latar
class SneakerShape extends StatelessWidget {
  final Product product;
  const SneakerShape({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.8,
      child: CustomPaint(
        painter: SneakerPainter(
          upper: product.upper,
          sole: product.sole,
          accent: product.accent,
          style: product.style,
        ),
      ),
    );
  }
}

// Sepatu dengan latar abu muda (dipakai di kartu, detail, dan keranjang)
class SneakerArt extends StatelessWidget {
  final Product product;
  final EdgeInsets padding;
  final Color background;

  const SneakerArt({
    super.key,
    required this.product,
    this.padding = const EdgeInsets.all(14),
    this.background = AppColors.mist,
  });

  @override
  Widget build(BuildContext context) {
    final Widget art = product.imageUrl.isEmpty
        ? SneakerShape(product: product)
        : Image.network(
            product.imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => SneakerShape(product: product),
          );

    return Container(
      color: background,
      padding: padding,
      alignment: Alignment.center,
      child: art,
    );
  }
}
