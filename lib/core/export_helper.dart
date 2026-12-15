import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/orders.dart';
import 'app_theme.dart';
import 'helpers.dart';

// Ganti dengan nomor WhatsApp penjual (format 62...)
const String kSellerWhatsApp = '628152817095';

String normalizePhone(String input) {
  var d = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (d.startsWith('0')) d = '62${d.substring(1)}';
  return d;
}

Future<bool> openWhatsApp(String phone, String message) {
  final uri = Uri.parse(
    'https://wa.me/${normalizePhone(phone)}?text=${Uri.encodeComponent(message)}',
  );
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<bool> openMaps(double lat, double lng) {
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
  );
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

String buildReceiptText(Order o) {
  final b = StringBuffer();
  b.writeln('================================');
  b.writeln('$kBrandName$kBrandSuffix');
  b.writeln('Struk Pesanan');
  b.writeln('================================');
  b.writeln('No      : ${o.number}');
  b.writeln('Tanggal : ${formatTanggal(o.createdAt)}');
  b.writeln('Status  : ${statusLabel(o.status)}');
  b.writeln('Bayar   : ${o.paymentMethod}');
  b.writeln('Kurir   : ${o.courier}${o.resi == null ? '' : ' (${o.resi})'}');
  b.writeln('Penerima: ${o.receiverName} / ${o.receiverPhone}');
  b.writeln('Alamat  : ${o.receiverAddress}');
  b.writeln('--------------------------------');
  for (final i in o.items) {
    b.writeln(i.product.fullName);
    b.writeln('  ${i.color.name}, EU ${i.size}');
    b.writeln(
      '  ${i.qty} x ${formatRupiah(i.product.price)} = ${formatRupiah(i.total)}',
    );
  }
  b.writeln('--------------------------------');
  b.writeln('Subtotal: ${formatRupiah(o.subtotal)}');
  b.writeln(
    'Ongkir  : ${o.shipping == 0 ? 'GRATIS' : formatRupiah(o.shipping)}',
  );
  b.writeln('TOTAL   : ${formatRupiah(o.total)}');
  b.writeln('================================');
  b.writeln('Terima kasih sudah belanja!');
  return b.toString();
}

String buildWhatsAppOrderMessage(Order o) {
  final b = StringBuffer();
  b.writeln('Halo $kBrandName$kBrandSuffix, saya sudah membuat pesanan:');
  b.writeln('');
  b.writeln('No. pesanan: ${o.number}');
  for (final i in o.items) {
    b.writeln(
      '- ${i.product.fullName} (${i.color.name}, EU ${i.size}) x${i.qty}',
    );
  }
  b.writeln('');
  b.writeln('Total: ${formatRupiah(o.total)}');
  b.writeln('Pembayaran: ${o.paymentMethod}');
  b.writeln('Penerima: ${o.receiverName} (${o.receiverPhone})');
  b.writeln('Alamat: ${o.receiverAddress}');
  if (o.hasLocation) {
    b.writeln(
      'Lokasi: https://www.google.com/maps/search/?api=1&query=${o.lat},${o.lng}',
    );
  }
  b.writeln('');
  b.writeln('Mohon diproses, terima kasih.');
  return b.toString();
}

String _csv(String v) {
  final needsQuote = v.contains(',') || v.contains('"') || v.contains('\n');
  final esc = v.replaceAll('"', '""');
  return needsQuote ? '"$esc"' : esc;
}

String buildOrdersCsv(List<Order> orders) {
  final b = StringBuffer();
  b.writeln(
    'Nomor Pesanan,Tanggal,Status,Produk,Warna,Ukuran,Qty,Harga Satuan (Rp),Subtotal Item (Rp),Ongkir (Rp),Total Pesanan (Rp),Metode Pembayaran,Penerima,Alamat',
  );
  for (final o in orders) {
    for (final i in o.items) {
      b.writeln(
        [
          _csv(o.number),
          _csv(o.createdAt.toIso8601String()),
          _csv(statusLabel(o.status)),
          _csv(i.product.fullName),
          _csv(i.color.name),
          '${i.size}',
          '${i.qty}',
          '${i.product.price}',
          '${i.total}',
          '${o.shipping}',
          '${o.total}',
          _csv(o.paymentMethod),
          _csv(o.receiverName),
          _csv(o.receiverAddress),
        ].join(','),
      );
    }
  }
  return b.toString();
}

// Dialog teks (struk atau CSV) dengan tombol salin dan kirim WhatsApp
Future<void> showExportDialog(
  BuildContext context, {
  required String title,
  required String content,
  String? whatsappPhone,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
      ),
      content: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: AppColors.mist,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              content,
              style: const TextStyle(
                fontFamily: 'Courier New',
                fontFamilyFallback: ['Courier', 'monospace'],
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('TUTUP'),
        ),
        if (whatsappPhone != null)
          TextButton.icon(
            onPressed: () => openWhatsApp(whatsappPhone, '```\n$content\n```'),
            icon: const Icon(Icons.chat_outlined, size: 16),
            label: const Text('KIRIM WA'),
          ),
        FilledButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: content));
            if (!ctx.mounted) return;
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(content: Text('Berhasil disalin ke clipboard')),
            );
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ink,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: const Text('SALIN'),
        ),
      ],
    ),
  );
}
