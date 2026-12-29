import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/services/supabase_service.dart';
import 'edit_merchant_profile_screen.dart';

class MerchantProfileScreen extends StatefulWidget {
  final String restaurantName;
  final String merchantCode;

  const MerchantProfileScreen({
    super.key,
    required this.restaurantName,
    required this.merchantCode,
  });

  @override
  State<MerchantProfileScreen> createState() => _MerchantProfileScreenState();
}

class _MerchantProfileScreenState extends State<MerchantProfileScreen> {
  static const Color orange = Color(0xFFF47B20);
  static const Color brown = Color(0xFF96500E);
  static const Color green = Color(0xFF2E7D32);
  static const Color cardBorder = Color(0xFFF0EAE4);
  static const Color textDark = Color(0xFF222222);
  static const Color textMuted = Color(0xFF7A7A7A);

  final SupabaseService _supabaseService = SupabaseService();

  bool _isLoading = true;
  Map<String, dynamic>? _merchantData;

  @override
  void initState() {
    super.initState();
    _loadMerchantDetail();
  }

  Future<void> _loadMerchantDetail() async {
    try {
      final latest = await _supabaseService.fetchLatestMerchantApplication();
      if (!mounted) return;
      setState(() {
        _merchantData = latest is Map
            ? Map<String, dynamic>.from(latest)
            : null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat detail toko: $e')),
      );
    }
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditMerchantProfileScreen(
          initialData: _merchantData ??
              {
                'restaurant_name': widget.restaurantName,
                'merchant_code': widget.merchantCode,
              },
        ),
      ),
    );

    if (updated == true) {
      setState(() => _isLoading = true);
      await _loadMerchantDetail();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: orange),
      );
    }

    final name =
        _merchantData?['restaurant_name']?.toString() ?? widget.restaurantName;
    final code =
        _merchantData?['merchant_code']?.toString() ?? widget.merchantCode;
    final category =
        _merchantData?['category']?.toString() ?? 'Kategori Belum Diatur';
    final description = _merchantData?['description']?.toString().trim();
    final openTime = _merchantData?['open_time']?.toString() ?? '09:00';
    final closeTime = _merchantData?['close_time']?.toString() ?? '21:00';
    final address =
        _merchantData?['address']?.toString() ?? 'Alamat belum dilengkapi.';
    final phone = _merchantData?['phone']?.toString() ?? '-';
    final logoUrl = _merchantData?['logo_url']?.toString();
    final email = Supabase.instance.client.auth.currentUser?.email ?? '-';

    final double? rawLat = (_merchantData?['latitude'] as num?)?.toDouble();
    final double? rawLng = (_merchantData?['longitude'] as num?)?.toDouble();
    final bool hasCoords = rawLat != null && rawLng != null;
    final LatLng storeLocation = LatLng(
      rawLat ?? -6.9175,
      rawLng ?? 107.6191,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. KARTU IDENTITAS TOKO
          _buildSoftCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4EC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        code,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: brown,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _openEditProfile,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4EC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: orange.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit_outlined, size: 15, color: orange),
                            SizedBox(width: 4),
                            Text(
                              'Edit Profil',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7F0),
                    shape: BoxShape.circle,
                    border: Border.all(color: orange, width: 2),
                  ),
                  child: ClipOval(
                    child: logoUrl != null && logoUrl.isNotEmpty
                        ? Image.network(
                            logoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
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
                Text(
                  name.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: green,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. STORE PERFORMANCE
          _buildSoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Store Performance',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('0', 'Store Views', Icons.visibility_outlined),
                    _buildStatItem('0.0 ★', 'Rating Toko', Icons.star_outline_rounded),
                    _buildStatItem('0', 'Ulasan', Icons.reviews_outlined),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. DESKRIPSI RESTORAN
          _buildSoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: brown),
                    SizedBox(width: 6),
                    Text(
                      'Deskripsi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  (description != null && description.isNotEmpty)
                      ? description
                      : 'Belum ada deskripsi toko. Ketuk "Edit Profil" untuk menambahkan informasi singkat tentang restoran Anda.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4. JAM OPERASIONAL
          _buildSoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 18, color: brown),
                    SizedBox(width: 6),
                    Text(
                      'Jam Operasional',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Setiap Hari',
                      style: TextStyle(fontSize: 13, color: textMuted),
                    ),
                    Text(
                      '$openTime -$closeTime WIB',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 5. ALAMAT & MINI-MAP OPENSTREETMAP
          _buildSoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: brown),
                    SizedBox(width: 6),
                    Text(
                      'Alamat',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  address,
                  style: const TextStyle(
                    fontSize: 13,
                    color: textDark,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 135,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE7DDD2)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        FlutterMap(
                          key: ValueKey('${storeLocation.latitude}_${storeLocation.longitude}'),
                          options: MapOptions(
                            initialCenter: storeLocation,
                            initialZoom: 15.5,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.peeklessmeals.app',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: storeLocation,
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_pin,
                                    color: orange,
                                    size: 38,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Text(
                              hasCoords
                                  ? '${storeLocation.latitude.toStringAsFixed(4)},${storeLocation.longitude.toStringAsFixed(4)}'
                                  : 'Pin Default • Ubah di Edit Profil',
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
          const SizedBox(height: 14),

          // 6. KONTAK
          _buildSoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.contact_phone_outlined, size: 18, color: brown),
                    SizedBox(width: 6),
                    Text(
                      'Kontak',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 16, color: textMuted),
                    const SizedBox(width: 8),
                    Text(
                      phone,
                      style: const TextStyle(fontSize: 13, color: textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.email_outlined, size: 16, color: textMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        email,
                        style: const TextStyle(fontSize: 13, color: textDark),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 7. RATING & ULASAN
          _buildSoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.star_rounded, size: 20, color: orange),
                    SizedBox(width: 6),
                    Text(
                      'Rating & Ulasan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Belum ada ulasan dari pelanggan.',
                  style: TextStyle(fontSize: 12.5, color: textMuted),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Belum ada ulasan untuk ditampilkan.'),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: brown, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'LIHAT SEMUA ULASAN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: brown,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 8. TOMBOL SWITCH KE MODE PEMBELI (USER) ALA SHOPEE
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
              label: const Text(
                'Kembali ke Akun Pembeli',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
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

  Widget _buildStatItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: brown, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: textMuted),
        ),
      ],
    );
  }
}