import 'dart:typed_data';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/services/supabase_service.dart';

class EditMerchantProfileScreen extends StatefulWidget {
  final Map<String, dynamic> initialData;

  const EditMerchantProfileScreen({
    super.key,
    required this.initialData,
  });

  @override
  State<EditMerchantProfileScreen> createState() =>
      _EditMerchantProfileScreenState();
}

class _EditMerchantProfileScreenState extends State<EditMerchantProfileScreen> {
  static const Color orange = Color(0xFFF47B20);
  static const Color brown = Color(0xFF96500E);
  static const Color cardBorder = Color(0xFFF0EAE4);
  static const Color textDark = Color(0xFF222222);
  static const Color textMuted = Color(0xFF7A7A7A);

  static const int _maxBytes = 5 * 1024 * 1024; // 5 MB
  static const String _bucketName = 'merchant-logos';

  final _formKey = GlobalKey<FormState>();
  final _supabaseService = SupabaseService();
  final _picker = ImagePicker();
  final MapController _mapController = MapController();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  final List<String> _categories = const [
    'Makanan Berat',
    'Bakery & Pastry',
    'Minuman',
    'Snack & Dessert',
  ];

  String? _selectedCategory;
  late TimeOfDay _openTime;
  late TimeOfDay _closeTime;
  late double _latitude;
  late double _longitude;

  String? _existingLogoUrl;
  XFile? _pickedLogo;
  Uint8List? _pickedLogoBytes;
  bool _isSaving = false;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;

    _nameController = TextEditingController(
      text: data['restaurant_name']?.toString() ?? '',
    );

    _descriptionController = TextEditingController(
      text: data['description']?.toString() ?? '',
    );

    final rawPhone = data['phone']?.toString() ?? '';
    final cleanPhone = rawPhone
        .replaceFirst(RegExp(r'^\+62'), '')
        .replaceFirst(RegExp(r'^0+'), '');
    _phoneController = TextEditingController(text: cleanPhone);

    _addressController = TextEditingController(
      text: data['address']?.toString() ?? '',
    );

    final initCategory = data['category']?.toString();
    _selectedCategory =
        _categories.contains(initCategory) ? initCategory : _categories.first;

    _openTime = _parseTime(
      data['open_time']?.toString(),
      const TimeOfDay(hour: 9, minute: 0),
    );
    _closeTime = _parseTime(
      data['close_time']?.toString(),
      const TimeOfDay(hour: 21, minute: 0),
    );

    _latitude = (data['latitude'] as num?)?.toDouble() ?? -6.9175;
    _longitude = (data['longitude'] as num?)?.toDouble() ?? 107.6191;
    _existingLogoUrl = data['logo_url']?.toString();
  }

  TimeOfDay _parseTime(String? raw, TimeOfDay fallback) {
    if (raw == null || !raw.contains(':')) return fallback;
    final parts = raw.split(':');
    final h = int.tryParse(parts[0]) ?? fallback.hour;
    final m = int.tryParse(parts[1]) ?? fallback.minute;
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool isOpen) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpen ? _openTime : _closeTime,
    );
    if (picked == null) return;
    setState(() {
      if (isOpen) {
        _openTime = picked;
      } else {
        _closeTime = picked;
      }
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _snack('Aktifkan GPS / Layanan Lokasi perangkat terlebih dahulu.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _snack('Izin lokasi ditolak.');
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _snack('Izin lokasi diblokir permanen di pengaturan HP.');
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
      });
      _mapController.move(LatLng(_latitude, _longitude), 16.0);
    } catch (e) {
      _snack('Gagal mengambil lokasi GPS: $e');
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _pickLogo() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > _maxBytes) {
        _snack('Ukuran foto melebihi 5 MB.');
        return;
      }

      if (!mounted) return;
      setState(() {
        _pickedLogo = file;
        _pickedLogoBytes = bytes;
      });
    } catch (e) {
      _snack('Gagal memilih foto: $e');
    }
  }

  Future<String?> _uploadNewLogo(User user) async {
    if (_pickedLogo == null || _pickedLogoBytes == null) {
      return _existingLogoUrl;
    }
    final ext = _pickedLogo!.name.split('.').last.toLowerCase();
    final safeExt = (ext == 'png') ? 'png' : 'jpg';
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$safeExt';
    final storagePath = 'applications/${user.id}/$fileName';

    final storage = Supabase.instance.client.storage.from(_bucketName);
    await storage.uploadBinary(
      storagePath,
      _pickedLogoBytes!,
      fileOptions: FileOptions(
        contentType: safeExt == 'png' ? 'image/png' : 'image/jpeg',
        upsert: true,
      ),
    );
    return storage.getPublicUrl(storagePath);
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      _snack('Sesi login belum aktif.');
      return;
    }

    final merchantCode = widget.initialData['merchant_code']?.toString() ?? '';
    if (merchantCode.isEmpty) {
      _snack('Kode merchant tidak ditemukan.');
      return;
    }

    setState(() => _isSaving = true);
    final phoneE164 =
        '+62${_phoneController.text.trim().replaceFirst(RegExp(r'^0+'), '')}';

    try {
      final finalLogoUrl = await _uploadNewLogo(user);

      await _supabaseService.updateMerchantProfile(
        merchantCode: merchantCode,
        restaurantName: _nameController.text.trim(),
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        phone: phoneE164,
        openTime: _formatTime(_openTime),
        closeTime: _formatTime(_closeTime),
        address: _addressController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        logoUrl: finalLogoUrl,
      );

      if (!mounted) return;
      _snack('Profil toko berhasil diperbarui.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal menyimpan perubahan: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final currentLatLng = LatLng(_latitude, _longitude);

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: cardBorder, width: 1.5)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: textDark),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Edit Profil Restoran',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: brown,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // FORM
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // LOGO RESTORAN
                      _buildSoftCard(
                        child: Column(
                          children: [
                            Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7F0),
                                shape: BoxShape.circle,
                                border: Border.all(color: orange, width: 2),
                              ),
                              child: ClipOval(
                                child: _pickedLogoBytes != null
                                    ? Image.memory(
                                        _pickedLogoBytes!,
                                        fit: BoxFit.cover,
                                      )
                                    : (_existingLogoUrl != null &&
                                            _existingLogoUrl!.isNotEmpty)
                                        ? Image.network(
                                            _existingLogoUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                              Icons.storefront_rounded,
                                              size: 38,
                                              color: orange,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.storefront_rounded,
                                            size: 38,
                                            color: orange,
                                          ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _isSaving ? null : _pickLogo,
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                size: 18,
                                color: orange,
                              ),
                              label: const Text(
                                'Ubah Logo / Foto Toko',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: orange,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: orange),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // INFORMASI DASAR & DESKRIPSI
                      _buildSoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('NAMA RESTORAN'),
                            TextFormField(
                              controller: _nameController,
                              decoration: _inputDeco('Nama restoran Anda'),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Nama restoran wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            _buildLabel('KATEGORI MAKANAN'),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedCategory,
                              decoration: _inputDeco('Pilih kategori'),
                              items: _categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedCategory = v),
                            ),
                            const SizedBox(height: 14),
                            _buildLabel('DESKRIPSI TOKO'),
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 3,
                              decoration: _inputDeco(
                                'Ceritakan singkat tentang menu atau keunikan restoran Anda...',
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildLabel('NOMOR KONTAK (WHATSAPP)'),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7F0),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE7DDD2),
                                    ),
                                  ),
                                  child: const Text(
                                    '+62',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: brown,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    decoration: _inputDeco('812 3456 7890'),
                                    validator: (v) =>
                                        (v == null || v.trim().length < 8)
                                            ? 'Nomor tidak valid'
                                            : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // JAM OPERASIONAL, ALAMAT & PIN PETA
                      _buildSoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('JAM OPERASIONAL'),
                            Row(
                              children: [
                                Expanded(
                                  child: _timeBox(
                                    'Jam Buka',
                                    _openTime,
                                    () => _pickTime(true),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _timeBox(
                                    'Jam Tutup',
                                    _closeTime,
                                    () => _pickTime(false),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildLabel('ALAMAT LENGKAP RESTORAN'),
                            TextFormField(
                              controller: _addressController,
                              maxLines: 3,
                              decoration: _inputDeco('Alamat lengkap toko...'),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Alamat wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildLabel('TITIK LOKASI DI PETA'),
                                InkWell(
                                  onTap: _isLocating ? null : _useCurrentLocation,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.my_location_rounded,
                                        size: 14,
                                        color: _isLocating ? textMuted : orange,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _isLocating
                                            ? 'Mencari GPS...'
                                            : 'Gunakan Lokasi Saya',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              _isLocating ? textMuted : orange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 175,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE7DDD2),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    FlutterMap(
                                      mapController: _mapController,
                                      options: MapOptions(
                                        initialCenter: currentLatLng,
                                        initialZoom: 15.5,
                                        onTap: (_, latLng) {
                                          setState(() {
                                            _latitude = latLng.latitude;
                                            _longitude = latLng.longitude;
                                          });
                                        },
                                      ),
                                      children: [
                                        TileLayer(
                                          urlTemplate:
                                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                          userAgentPackageName:
                                              'com.peeklessmeals.app',
                                        ),
                                        MarkerLayer(
                                          markers: [
                                            Marker(
                                              point: currentLatLng,
                                              width: 42,
                                              height: 42,
                                              child: const Icon(
                                                Icons.location_pin,
                                                color: orange,
                                                size: 40,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Positioned(
                                      left: 8,
                                      right: 8,
                                      bottom: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.92),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(color: cardBorder),
                                        ),
                                        child: Text(
                                          'Ketuk peta untuk memindahkan pin (${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)})',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: brown,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // TOMBOL SIMPAN
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoftCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: textMuted,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _timeBox(String label, TimeOfDay time, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE7DDD2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              _formatTime(time),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: textMuted),
      filled: true,
      fillColor: const Color(0xFFFFFCF9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE7DDD2), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: orange, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.6),
      ),
    );
  }
}