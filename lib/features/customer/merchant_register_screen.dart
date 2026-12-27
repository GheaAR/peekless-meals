import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shared/services/supabase_service.dart';
import 'merchant_verification_screen.dart';

class MerchantRegisterScreen extends StatefulWidget {
  const MerchantRegisterScreen({super.key});

  @override
  State<MerchantRegisterScreen> createState() => _MerchantRegisterScreenState();
}

class _MerchantRegisterScreenState extends State<MerchantRegisterScreen> {
  static const Color orange = Color(0xFFF47B20);
  static const Color brown = Color(0xFF96500E);
  static const int _maxBytes = 5 * 1024 * 1024; // 5 MB
  static const String _bucketName = 'merchant-logos';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _supabaseService = SupabaseService();
  final _picker = ImagePicker();

  final List<String> _categories = const [
    'Makanan Berat',
    'Bakery & Pastry',
    'Minuman',
    'Snack & Dessert',
  ];

  String? _selectedCategory;
  TimeOfDay _openTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 21, minute: 0);
  double? _latitude;
  double? _longitude;

  XFile? _pickedLogo;
  Uint8List? _pickedLogoBytes;
  bool _agreed = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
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
    // Koordinat default Bandung/Ciparay sebagai fallback bila geolocator belum dikonfigurasi
    setState(() {
      _latitude = -7.0226;
      _longitude = 107.7069;
      if (_addressController.text.trim().isEmpty) {
        _addressController.text = 'Jl. Raya Laswi No. 45, Ciparay, Bandung';
      }
    });
    _snack('Lokasi saat ini berhasil disematkan.');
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
        _snack('Ukuran foto melebihi 5 MB. Pilih file yang lebih kecil.');
        return;
      }

      final ext = _resolveExtension(file);
      if (ext != 'png' && ext != 'jpg' && ext != 'jpeg') {
        _snack('Gunakan format JPG atau PNG.');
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

  String _resolveExtension(XFile file) {
    final fromName = file.name.split('.').last.toLowerCase();
    if (fromName == 'jpg' || fromName == 'jpeg' || fromName == 'png') {
      return fromName;
    }
    final mime = (file.mimeType ?? '').toLowerCase();
    if (mime.contains('png')) return 'png';
    if (mime.contains('jpeg') || mime.contains('jpg')) return 'jpg';
    return 'jpg';
  }

  String _resolveContentType(String ext) {
    return ext == 'png' ? 'image/png' : 'image/jpeg';
  }

  Future<String?> _uploadLogoToSupabase(User user) async {
    if (_pickedLogo == null || _pickedLogoBytes == null) return null;

    final ext = _resolveExtension(_pickedLogo!);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final storagePath = 'applications/${user.id}/$fileName';

    final storage = Supabase.instance.client.storage.from(_bucketName);
    await storage.uploadBinary(
      storagePath,
      _pickedLogoBytes!,
      fileOptions: FileOptions(
        contentType: _resolveContentType(ext),
        upsert: true,
      ),
    );

    return storage.getPublicUrl(storagePath);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      _snack('Pilih kategori makanan terlebih dahulu.');
      return;
    }
    if (!_agreed) {
      _snack('Centang persetujuan Syarat & Ketentuan Merchant.');
      return;
    }

    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      _snack(
        'Sesi login Supabase belum aktif. Silakan login dulu sebelum daftar merchant.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final phoneE164 =
        '+62${_phoneController.text.trim().replaceFirst(RegExp(r'^0+'), '')}';

    try {
      final logoUrl = await _uploadLogoToSupabase(currentUser);
      final code = await _supabaseService.submitMerchantApplication(
        restaurantName: _nameController.text.trim(),
        category: _selectedCategory!,
        phone: phoneE164,
        openTime: _formatTime(_openTime),
        closeTime: _formatTime(_closeTime),
        address: _addressController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        logoUrl: logoUrl,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MerchantVerificationScreen(
            merchantCode: code,
            restaurantName: _nameController.text.trim(),
            status: 'verifying',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal mengirim pendaftaran: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  BoxDecoration _neoCard() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.black, width: 2),
    boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 4))],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2.5),
                ),
              ),
              child: Row(
                children: [
                  Image.asset('assets/images/logo.png', width: 34, height: 34),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'PEEKLESS MEALS',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: brown,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.black),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DAFTAR RESTORAN',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Lengkapi data di bawah untuk mengajukan upgrade akun menjadi merchant & diverifikasi admin.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF555555),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: _neoCard(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NAMA RESTORAN',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameController,
                              decoration: _inputDeco('Contoh: Warung Sketchy'),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'KATEGORI MAKANAN',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedCategory,
                              decoration: _inputDeco('Pilih Kategori'),
                              items: _categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Wajib dipilih'
                                  : null,
                              onChanged: (v) =>
                                  setState(() => _selectedCategory = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: _neoCard(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NOMOR KONTAK',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF6F6F6),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.black,
                                      width: 1.8,
                                    ),
                                  ),
                                  child: const Text(
                                    '+62',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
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
                            const SizedBox(height: 16),
                            const Text(
                              'JAM OPERASIONAL',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _timeBox(
                                    'Buka',
                                    _openTime,
                                    () => _pickTime(true),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _timeBox(
                                    'Tutup',
                                    _closeTime,
                                    () => _pickTime(false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: _neoCard(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ALAMAT RESTORAN',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _addressController,
                              maxLines: 3,
                              decoration: _inputDeco(
                                'Jl. Raya Kemerdekaan No. 123...',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: _useCurrentLocation,
                                icon: const Icon(
                                  Icons.my_location,
                                  color: brown,
                                ),
                                label: const Text(
                                  'GUNAKAN LOKASI SAAT INI',
                                  style: TextStyle(
                                    color: brown,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Colors.black,
                                    width: 2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: _neoCard(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'UPLOAD LOGO/FOTO',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                                if (_pickedLogoBytes != null)
                                  TextButton.icon(
                                    onPressed: () => setState(() {
                                      _pickedLogo = null;
                                      _pickedLogoBytes = null;
                                    }),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.red,
                                    ),
                                    label: const Text(
                                      'Hapus',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            InkWell(
                              onTap: _isSubmitting ? null : _pickLogo,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7F0),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: brown, width: 1.5),
                                ),
                                child: _pickedLogoBytes != null
                                    ? Column(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: Image.memory(
                                              _pickedLogoBytes!,
                                              height: 140,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _pickedLogo!.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const Text(
                                            'Ketuk untuk mengganti foto',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      )
                                    : const Column(
                                        children: [
                                          Icon(
                                            Icons.add_a_photo_outlined,
                                            color: orange,
                                            size: 32,
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'Ambil atau Upload Foto',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            'Format JPG/PNG, Maks. 5MB',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: _agreed,
                            activeColor: orange,
                            onChanged: (v) =>
                                setState(() => _agreed = v ?? false),
                          ),
                          const Expanded(
                            child: Text(
                              'Saya menyetujui Syarat & Ketentuan Merchant Peekless Meals',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brown,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(
                                color: Colors.black,
                                width: 2,
                              ),
                            ),
                          ),
                          child: _isSubmitting
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'DAFTAR SEKARANG',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward),
                                  ],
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

  Widget _timeBox(String label, TimeOfDay time, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 1.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label:',
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
            Text(
              time.format(context),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.black, width: 1.8),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: orange, width: 2.2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 1.8),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    ),
  );
}
