import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/payment.dart';

// Mengembalikan metode yang dipilih, atau null jika dibatalkan
Future<PaymentMethod?> showPaymentSheet(
  BuildContext context, {
  required int total,
}) {
  return showModalBottomSheet<PaymentMethod>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    builder: (ctx) => _PaymentSheet(total: total),
  );
}

class _PaymentSheet extends StatefulWidget {
  final int total;
  const _PaymentSheet({required this.total});

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  PaymentMethod _selected = kPaymentMethods.first;
  bool _step2 = false;
  late final String _ref;

  @override
  void initState() {
    super.initState();
    _ref = (DateTime.now().millisecondsSinceEpoch % 100000000)
        .toString()
        .padLeft(8, '0');
  }

  String get _vaNumber {
    final raw = '${_selected.vaPrefix ?? ''}$_ref';
    final buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(raw[i]);
    }
    return buf.toString();
  }

  void _lanjut() {
    if (_selected.isCod) {
      Navigator.of(context).pop(_selected);
    } else {
      setState(() => _step2 = true);
    }
  }

  Widget _tile(PaymentMethod m) {
    final sel = m.id == _selected.id;
    return GestureDetector(
      onTap: () => setState(() => _selected = m),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(
            color: sel ? AppColors.ink : AppColors.line,
            width: sel ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(m.icon, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.label,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    m.note,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: sel ? AppColors.ink : AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepPilih() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'METODE PEMBAYARAN',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Text(
          'Total yang harus dibayar',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        Text(
          formatRupiah(widget.total),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        for (final m in kPaymentMethods) _tile(m),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: _lanjut,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: Text(
            _selected.isCod ? 'PESAN SEKARANG' : 'LANJUT BAYAR',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _instruksi() {
    if (_selected.isBank) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NOMOR VIRTUAL ACCOUNT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            color: AppColors.mist,
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    _vaNumber,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Salin',
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: _vaNumber.replaceAll(' ', '')),
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nomor VA disalin')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '1. Buka aplikasi m-banking atau ATM.\n2. Pilih menu Transfer, lalu Virtual Account.\n3. Masukkan nomor di atas dan cek nominalnya.\n4. Selesaikan pembayaran, lalu tekan tombol di bawah.',
            style: TextStyle(fontSize: 12.5, height: 1.6),
          ),
        ],
      );
    }

    if (_selected.isQris) {
      return Column(
        children: [
          Container(
            width: 190,
            height: 190,
            color: AppColors.mist,
            alignment: Alignment.center,
            child: const Icon(Icons.qr_code_2, size: 150),
          ),
          const SizedBox(height: 12),
          const Text(
            'Scan kode QR melalui aplikasi e-wallet atau m-banking apa pun yang mendukung QRIS.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 1.5),
          ),
        ],
      );
    }

    return const Text(
      'Kamu akan diarahkan ke aplikasi DANA untuk mengonfirmasi pembayaran. Setelah selesai, kembali ke sini dan tekan tombol di bawah.',
      style: TextStyle(fontSize: 12.5, height: 1.6),
    );
  }

  Widget _stepBayar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'SELESAIKAN PEMBAYARAN',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Text(
          _selected.label,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        Text(
          formatRupiah(widget.total),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        _instruksi(),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(10),
          color: const Color(0xFFFFF4E0),
          child: const Text(
            'Ini simulasi pembayaran untuk demo aplikasi. Tidak ada uang yang diproses.',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF8A5A00)),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: const Text(
            'SAYA SUDAH BAYAR (SIMULASI)',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _step2 = false),
          style: TextButton.styleFrom(foregroundColor: AppColors.ink),
          child: const Text(
            'GANTI METODE',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: _step2 ? _stepBayar() : _stepPilih(),
      ),
    );
  }
}
