import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MerchantMapModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String rating;
  final String distance;
  final String address;
  final String startingPrice;
  final String imageUrl;
  final LatLng location;

  const MerchantMapModel({
    required this.id,
    required this.name,
    this.description = 'Paket kejutan makanan segar akhir hari.',
    required this.category,
    this.rating = '4.8',
    required this.distance,
    this.address = 'Jl. Raya Laswi No. 45, Ciparay, Bandung',
    required this.startingPrice,
    required this.imageUrl,
    required this.location,
  });

  factory MerchantMapModel.fromJson(Map<String, dynamic> json) {
    final lat = (json['latitude'] as num?)?.toDouble() ?? -7.0226;
    final lng = (json['longitude'] as num?)?.toDouble() ?? 107.7069;

    return MerchantMapModel(
      id: json['id']?.toString() ?? '',
      name:
          json['restaurant_name']?.toString() ??
          json['name']?.toString() ??
          'Toko',
      description:
          json['description']?.toString() ??
          'Paket kejutan makanan segar akhir hari.',
      category: json['category']?.toString() ?? 'Umum',
      rating: json['rating']?.toString() ?? '4.8',
      distance: json['distance']?.toString() ?? '0.8 km',
      address:
          json['address']?.toString() ??
          'Jl. Raya Laswi No. 45, Ciparay, Bandung',
      startingPrice: json['starting_price']?.toString() ?? 'Rp 25k',
      imageUrl:
          json['logo_url']?.toString() ??
          json['image_url']?.toString() ??
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600',
      location: LatLng(lat, lng),
    );
  }

  static const List<MerchantMapModel> dummyMerchants = [
    MerchantMapModel(
      id: 'res-1',
      name: 'Bakery Enak',
      description: 'Roti sourdough, croissant, dan pastry hangat.',
      category: 'Bakery',
      rating: '4.8',
      distance: '0.8 km',
      address: 'Jl. Merdeka No. 12, Bandung',
      startingPrice: 'Rp 25k',
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600',
      location: LatLng(-6.9114, 107.6098),
    ),
    MerchantMapModel(
      id: 'res-2',
      name: 'Warteg Bahari Express',
      description: 'Lauk rumahan porsi melimpah dalam kotak misteri.',
      category: 'Makanan Berat',
      rating: '4.8',
      distance: '0.5 km',
      address: 'Jl. Buah Batu No. 88, Bandung',
      startingPrice: 'Rp 20k',
      imageUrl:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=600',
      location: LatLng(-6.9351, 107.6245),
    ),
  ];
}

class SupabaseService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<MerchantMapModel>> fetchActiveMerchants() async {
    try {
      final rows = await _client
          .from('merchants')
          .select()
          .eq('is_active', true);

      final parsed = (rows as List)
          .map(
            (e) =>
                MerchantMapModel.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();

      return parsed.isNotEmpty ? parsed : MerchantMapModel.dummyMerchants;
    } catch (_) {
      return MerchantMapModel.dummyMerchants;
    }
  }

  Future<String> submitMerchantApplication({
    required String restaurantName,
    required String category,
    required String phone,
    required String openTime,
    required String closeTime,
    required String address,
    double? latitude,
    double? longitude,
    String? logoUrl,
  }) async {
    final userId = _client.auth.currentUser?.id;
    final code = 'PM-${1000 + DateTime.now().millisecondsSinceEpoch % 9000}-ID';

    await _client.from('merchant_applications').insert({
      'merchant_code': code,
      'user_id': userId,
      'restaurant_name': restaurantName,
      'category': category,
      'phone': phone,
      'open_time': openTime,
      'close_time': closeTime,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'logo_url': logoUrl,
      'status': 'verifying',
    });

    return code;
  }

  Future<dynamic> fetchLatestMerchantApplication() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final data = await _client
        .from('merchant_applications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    return data;
  }

  Future<void> updateMerchantProfile({
    required String merchantCode,
    required String restaurantName,
    required String category,
    String? description,
    required String phone,
    required String openTime,
    required String closeTime,
    required String address,
    double? latitude,
    double? longitude,
    String? logoUrl,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final payload = <String, dynamic>{
      'restaurant_name': restaurantName,
      'category': category,
      'description': description?.trim() ?? '',
      'phone': phone,
      'open_time': openTime,
      'close_time': closeTime,
      'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (logoUrl != null && logoUrl.isNotEmpty) 'logo_url': logoUrl,
    };

    final updatedRows = await _client
        .from('merchant_applications')
        .update(payload)
        .eq('user_id', userId)
        .select();

    if ((updatedRows as List).isEmpty) {
      throw Exception(
        'Data tidak berubah. Pastikan Policy UPDATE di tabel merchant_applications sudah aktif di Supabase.',
      );
    }

    try {
      await _client
          .from('merchants')
          .update(payload)
          .eq('merchant_code', merchantCode);
    } catch (_) {
      // Abaikan jika baris belum disalin ke tabel merchants
    }
  }
}