import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_theme.dart';
import '../core/helpers.dart';
import '../data/orders.dart';
import '../data/products.dart';
import '../store/shop_store.dart';
import '../widgets/review_photo.dart';

// Tulis ulasan baru, atau ubah ulasan milik sendiri jika `existing` diisi
Future<void> showReviewSheet(
  BuildContext context, {
  required Product product,
  String? variant,
  String? orderNumber,
  Review? existing,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: _ReviewForm(
        product: product,
        variant: variant,
        orderNumber: orderNumber,
        existing: existing,
      ),
    ),
  );
}

class _ReviewForm extends StatefulWidget {
  final Product product;
  final String? variant;
  final String? orderNumber;
  final Review? existing;

  const _ReviewForm({
    required this.product,
    this.variant,
    this.orderNumber,
    this.existing,
  });

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  int _rating = 0;
  String? _photo;
  String? _error;
  bool _saving = false;

  static const List<String> _labels = [
    'Pilih bintang',
    'Sangat buruk',
    'Kurang bagus',
    'Cukup',
    'Bagus',
    'Sempurna',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _rating = e.rating;
      _controller.text = e.comment;
      _photo = e.photo;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _ambilFoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = 'data:image/jpeg;base64,${base64Encode(bytes)}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal mengambil foto: $e');
    }
  }

  Future<void> _kirim() async {
    if (_rating == 0) {
      setState(() => _error = 'Pilih jumlah bintang dulu');
      return;
    }
    if (_controller.text.trim().length < 5) {
      setState(() => _error = 'Ulasan minimal 5 karakter');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      if (widget.existing == null) {
        await shop.addReview(
          product: widget.product,
          rating: _rating,
          comment: _controller.text,
          variant: widget.variant,
          orderNumber: widget.orderNumber,
          photo: _photo,
        );
      } else {
        await shop.updateReview(
          widget.existing!,
          rating: _rating,
          comment: _controller.text,
          photo: _photo,
        );
      }
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.existing == null
                ? 'Terima kasih! Ulasanmu sudah terkirim.'
                : 'Ulasan berhasil diperbarui.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final edit = widget.existing != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                edit ? 'UBAH ULASAN' : 'TULIS ULASAN',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text(p.fullName, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (widget.variant != null)
            Text(
              widget.variant!,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(5, (i) {
              return IconButton(
                onPressed: () => setState(() => _rating = i + 1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  i < _rating ? Icons.star : Icons.star_border,
                  size: 36,
                  color: kStarColor,
                ),
              );
            }),
          ),
          Text(
            _labels[_rating],
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
              hintText: 'Ceritakan kualitas, kenyamanan, dan ukuran (min. 5 karakter)',
              hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
              filled: true,
              fillColor: AppColors.mist,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'FOTO (OPSIONAL)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_photo != null)
                Stack(
                  children: [
                    ReviewPhoto(data: _photo!, size: 84),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => setState(() => _photo = null),
                        child: Container(
                          color: AppColors.ink,
                          padding: const EdgeInsets.all(2),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              if (_photo != null) const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _ambilFoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined, size: 16),
                      label: const Text('KAMERA'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.line),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _ambilFoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 16),
                      label: const Text('GALERI'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.line),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _error!,
                style: const TextStyle(fontSize: 12, color: AppColors.accent),
              ),
            ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _saving ? null : _kirim,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: Text(
              _saving
                  ? 'MENYIMPAN...'
                  : (edit ? 'SIMPAN PERUBAHAN' : 'KIRIM ULASAN'),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
