import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MerchantMapModel {
  final String id;
  final String name;
  final String category;
  final String distance;
  final String startingPrice;
  final String address;
  final String description;
  final String rating;
  final String imageUrl;
  final LatLng location;

  const MerchantMapModel({
    required this.id,
    required this.name,
    required this.category,
    required this.distance,
    required this.startingPrice,
    required this.address,
    required this.description,
    required this.rating,
    required this.imageUrl,
    required this.location,
  });

  factory MerchantMapModel.fromMap(Map<String, dynamic> map) {
    final lat = (map['latitude'] as num?)?.toDouble() ?? -7.3274;
    final lng = (map['longitude'] as num?)?.toDouble() ?? 108.2207;
    final name = map['name']?.toString() ?? 'Toko Tanpa Nama';
    final category = map['category']?.toString() ?? 'Kuliner';

    return MerchantMapModel(
      id: map['id']?.toString() ?? '',
      name: name,
      category: category,
      distance: map['distance_label']?.toString() ?? '0.8 km',
      startingPrice: map['starting_price']?.toString() ?? 'Rp 15.000',
      address:
          (map['address'] != null &&
              map['address'].toString().trim().isNotEmpty)
          ? map['address'].toString()
          : 'Jl. Raya Utama No. 12 (Area Terdekat)',
      description:
          map['description']?.toString() ??
          'Pilihan paket hemat & surprise box segar dari $name',
      rating: map['rating']?.toString() ?? '4.8',
      imageUrl:
          map['image_url']?.toString() ??
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800',
      location: LatLng(lat, lng),
    );
  }
}

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<MerchantMapModel>> fetchActiveMerchants() async {
    final response = await _client
        .from('merchants')
        .select(
          'id, name, category, distance_label, starting_price, address, latitude, longitude',
        )
        .eq('is_active', true);

    final List<dynamic> data = response as List<dynamic>;
    return data
        .map((item) => MerchantMapModel.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
