import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/export_helper.dart';
import '../core/app_theme.dart';
import '../data/orders.dart';
import '../store/shop_store.dart';

PreferredSizeWidget _appBar(String title) {
  return AppBar(
    backgroundColor: AppColors.paper,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
    ),
  );
}

// ===== DAFTAR ALAMAT =====
class AddressListPage extends StatelessWidget {
  final bool selectMode;
  const AddressListPage({super.key, this.selectMode = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: _appBar(selectMode ? 'PILIH ALAMAT' : 'ALAMAT PENGIRIMAN'),
      body: ListenableBuilder(
        listenable: shop,
        builder: (context, _) {
          final list = shop.addresses;
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_off_outlined,
                    size: 52,
                    color: AppColors.muted,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada alamat',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _AddressCard(address: list[i], selectMode: selectMode),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddressFormPage())),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text(
              'TAMBAH ALAMAT',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address address;
  final bool selectMode;
  const _AddressCard({required this.address, required this.selectMode});

  void _hapus(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text(
          'HAPUS ALAMAT?',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        content: Text('Alamat "${address.label}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              shop.deleteAddress(address);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  Widget _link(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = selectMode && shop.selectedAddress?.id == address.id;

    return GestureDetector(
      onTap: selectMode
          ? () {
              shop.selectAddress(address);
              Navigator.of(context).pop();
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.line,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  color: AppColors.mist,
                  child: Text(
                    address.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (address.isDefault) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    color: AppColors.ink,
                    child: const Text(
                      'UTAMA',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                if (selected) const Icon(Icons.check_circle, size: 20),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${address.receiverName}  •  ${address.phone}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              address.oneLine,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: Color(0xFF444444),
              ),
            ),
            if (address.hasLocation)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'GPS: ${address.lat!.toStringAsFixed(5)}, ${address.lng!.toStringAsFixed(5)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _link(
                  'EDIT',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AddressFormPage(address: address),
                    ),
                  ),
                ),
                _link('HAPUS', () => _hapus(context)),
                if (!address.isDefault)
                  _link('JADIKAN UTAMA', () => shop.setDefaultAddress(address)),
                if (address.hasLocation)
                  _link(
                    'LIHAT DI MAPS',
                    () => openMaps(address.lat!, address.lng!),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ===== FORM ALAMAT (TAMBAH / EDIT + GPS) =====
class AddressFormPage extends StatefulWidget {
  final Address? address;
  const AddressFormPage({super.key, this.address});

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _hp = TextEditingController();
  final _alamat = TextEditingController();
  final _kota = TextEditingController();

  static const List<String> _labels = ['Rumah', 'Kantor', 'Kos', 'Lainnya'];
  String _label = 'Rumah';
  double? _lat;
  double? _lng;
  bool _isDefault = false;
  bool _loadingGps = false;
  bool _saving = false;

  bool get _forceDefault =>
      shop.addresses.isEmpty || (widget.address?.isDefault ?? false);

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    if (a != null) {
      _label = _labels.contains(a.label) ? a.label : 'Lainnya';
      _nama.text = a.receiverName;
      _hp.text = a.phone;
      _alamat.text = a.fullAddress;
      _kota.text = a.city;
      _lat = a.lat;
      _lng = a.lng;
      _isDefault = a.isDefault;
    } else {
      _nama.text = shop.buyerName;
      _isDefault = shop.addresses.isEmpty;
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    _kota.dispose();
    super.dispose();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _ambilLokasi() async {
    setState(() => _loadingGps = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _snack('Layanan lokasi belum aktif.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _snack(
          'Izin lokasi ditolak. Izinkan lewat pengaturan browser atau aplikasi.',
        );
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
      _snack('Lokasi berhasil dikunci');
    } catch (e) {
      _snack('Gagal mengambil lokasi: $e');
    } finally {
      if (mounted) setState(() => _loadingGps = false);
    }
  }

  String? _vNama(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Nama penerima wajib diisi';
    if (t.length < 3) return 'Minimal 3 karakter';
    return null;
  }

  String? _vHp(String? v) {
    final t = (v ?? '').replaceAll(RegExp(r'[\s\-]'), '');
    if (t.isEmpty) return 'Nomor HP wajib diisi';
    if (!RegExp(r'^(\+62|62|0)8[0-9]{8,12}$').hasMatch(t)) {
      return 'Gunakan nomor HP Indonesia (contoh 081234567890)';
    }
    return null;
  }

  String? _vAlamat(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Alamat wajib diisi';
    if (t.length < 10) return 'Tulis alamat lebih lengkap (min. 10 karakter)';
    return null;
  }

  String? _vKota(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Kota wajib diisi';
    return null;
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final a = Address(
      id: widget.address?.id,
      label: _label,
      receiverName: _nama.text.trim(),
      phone: _hp.text.trim(),
      fullAddress: _alamat.text.trim(),
      city: _kota.text.trim(),
      lat: _lat,
      lng: _lng,
      isDefault: _isDefault,
    );

    try {
      final err = await shop.saveAddress(a);
      if (!mounted) return;
      if (err != null) {
        _snack(err);
        setState(() => _saving = false);
        return;
      }
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal menyimpan: $e');
      setState(() => _saving = false);
    }
  }

  InputDecoration _dekor(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.mist,
      labelStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.address != null;

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: _appBar(edit ? 'EDIT ALAMAT' : 'TAMBAH ALAMAT'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'LABEL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _labels.map((l) {
                  final sel = l == _label;
                  return GestureDetector(
                    onTap: () => setState(() => _label = l),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.ink : AppColors.paper,
                        border: Border.all(
                          color: sel ? AppColors.ink : AppColors.line,
                        ),
                      ),
                      child: Text(
                        l.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nama,
                decoration: _dekor('Nama penerima'),
                validator: _vNama,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _hp,
                keyboardType: TextInputType.phone,
                decoration: _dekor('Nomor HP', hint: '081234567890'),
                validator: _vHp,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _alamat,
                maxLines: 3,
                decoration: _dekor(
                  'Alamat lengkap',
                  hint: 'Jalan, nomor, RT/RW, kelurahan',
                ),
                validator: _vAlamat,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _kota,
                decoration: _dekor('Kota / Kabupaten'),
                validator: _vKota,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.my_location, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'TITIK LOKASI (GPS)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _lat == null
                          ? 'Belum ada koordinat. Ambil lokasi jika kamu sedang berada di alamat ini.'
                          : 'Koordinat: ${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _loadingGps ? null : _ambilLokasi,
                          icon: _loadingGps
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.gps_fixed, size: 16),
                          label: Text(
                            _loadingGps ? 'MENGUNCI...' : 'AMBIL LOKASI',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            side: const BorderSide(color: AppColors.ink),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                        ),
                        if (_lat != null)
                          TextButton(
                            onPressed: () => openMaps(_lat!, _lng!),
                            child: const Text('LIHAT DI MAPS'),
                          ),
                        if (_lat != null)
                          TextButton(
                            onPressed: () => setState(() {
                              _lat = null;
                              _lng = null;
                            }),
                            child: const Text('HAPUS'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isDefault,
                onChanged: _forceDefault
                    ? null
                    : (v) => setState(() => _isDefault = v),
                activeThumbColor: AppColors.ink,
                title: const Text(
                  'Jadikan alamat utama',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _simpan,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: Text(
              _saving ? 'MENYIMPAN...' : 'SIMPAN ALAMAT',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
