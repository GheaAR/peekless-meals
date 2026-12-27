import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../../shared/services/supabase_service.dart';
import 'restaurant_detail_screen.dart';

const Color mapOrange = Color(0xFFF47B20);
const Color mapBrown = Color(0xFF96500E);
const Color mapGreen = Color(0xFF26752B);
const Color userBlue = Color(0xFF1A73E8);

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final SupabaseService _supabaseService = SupabaseService();
  final Distance _distanceCalc = const Distance();

  static const LatLng _fallbackLocation = LatLng(-7.3274, 108.2207);

  List<MerchantMapModel> _allStores = [];
  List<MerchantMapModel> _filteredStores = [];
  LatLng? _userLocation;
  bool _isLoading = true;
  bool _isLocating = false;
  String? _errorMessage;

  double _zoom = 14;
  int _selectedStoreIndex = 0;

  @override
  void initState() {
    super.initState();
    _initMapData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initMapData() async {
    await Future.wait([
      _loadMerchants(),
      _detectUserLocation(moveCamera: false),
    ]);

    if (!mounted) return;
    if (_filteredStores.isNotEmpty) {
      _mapController.move(_filteredStores.first.location, 14);
    } else if (_userLocation != null) {
      _mapController.move(_userLocation!, 14.5);
    }
  }

  Future<void> _loadMerchants() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final stores = await _supabaseService.fetchActiveMerchants();
      if (!mounted) return;

      setState(() {
        _allStores = stores;
        _filteredStores = stores;
        _selectedStoreIndex = 0;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data toko dari Supabase: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _detectUserLocation({bool moveCamera = true}) async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackBar('Layanan lokasi (GPS) perangkat belum aktif.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnackBar('Izin akses lokasi ditolak.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnackBar('Izin lokasi diblokir permanen. Aktifkan di pengaturan.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (!mounted) return;
      final currentLatLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _userLocation = currentLatLng;
      });

      if (moveCamera) {
        _mapController.move(currentLatLng, 15);
        setState(() => _zoom = 15);
      }
    } catch (e) {
      _showSnackBar('Tidak dapat mengambil lokasi GPS saat ini.');
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _showSnackBar(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
  }

  String _formatShortDistance(MerchantMapModel store) {
    if (_userLocation == null) return store.distance;

    final meters = _distanceCalc.as(
      LengthUnit.Meter,
      _userLocation!,
      store.location,
    );

    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = meters / 1000;
    return '${km.toStringAsFixed(1)} km';
  }

  void _filterStores(String query) {
    final keyword = query.trim().toLowerCase();
    setState(() {
      if (keyword.isEmpty) {
        _filteredStores = _allStores;
      } else {
        _filteredStores = _allStores.where((store) {
          return store.name.toLowerCase().contains(keyword) ||
              store.category.toLowerCase().contains(keyword);
        }).toList();
      }
      _selectedStoreIndex = 0;
    });

    if (_filteredStores.isNotEmpty) {
      _mapController.move(_filteredStores.first.location, 15);
    }
  }

  void _changeZoom(double amount) {
    final nextZoom = (_zoom + amount).clamp(5.0, 18.0).toDouble();
    _mapController.move(_mapController.camera.center, nextZoom);
    setState(() {
      _zoom = nextZoom;
    });
  }

  void _selectStore(int index) {
    final store = _filteredStores[index];
    _mapController.move(store.location, _zoom < 15 ? 15 : _zoom);
    setState(() {
      _selectedStoreIndex = index;
    });
  }

  Future<void> _openStoreDetail(MerchantMapModel store) async {
    final result = await Navigator.push<MerchantMapModel>(
      context,
      MaterialPageRoute(
        builder: (context) => RestaurantDetailScreen(
          store: store,
          formattedDistance: _formatShortDistance(store),
        ),
      ),
    );

    // Jika user menekan "BUKA DI PETA" dari halaman detail, fokuskan peta ke toko tersebut
    if (result != null && mounted) {
      final idx = _filteredStores.indexWhere((s) => s.id == result.id);
      setState(() {
        if (idx != -1) _selectedStoreIndex = idx;
        _zoom = 16;
      });
      _mapController.move(result.location, 16);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasStores = _filteredStores.isNotEmpty;
    final selectedStore = hasStores
        ? _filteredStores[_selectedStoreIndex.clamp(
            0,
            _filteredStores.length - 1,
          )]
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF8),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: mapOrange, size: 27),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Explore Map',
                      style: TextStyle(
                        color: mapBrown,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Muat ulang data toko',
                    onPressed: _loadMerchants,
                    icon: const Icon(Icons.refresh, color: mapBrown),
                  ),
                  IconButton(
                    tooltip: 'Lokasi GPS saya',
                    onPressed: () => _detectUserLocation(moveCamera: true),
                    icon: _isLocating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: mapOrange,
                            ),
                          )
                        : const Icon(Icons.my_location, color: mapBrown),
                  ),
                ],
              ),
            ),

            // SEARCH BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 14, 17, 12),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.black, width: 1.5),
                  boxShadow: const [
                    BoxShadow(color: Colors.black, offset: Offset(3, 3)),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: _filterStores,
                  decoration: const InputDecoration(
                    hintText: 'Cari nama toko atau kategori...',
                    prefixIcon: Icon(Icons.search, color: mapBrown),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            // INTERACTIVE MAP + FLOATING STORE PREVIEW CARD
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _userLocation ?? _fallbackLocation,
                      initialZoom: 14,
                      minZoom: 5,
                      maxZoom: 18,
                      onPositionChanged: (camera, hasGesture) {
                        if (camera.zoom != _zoom) {
                          _zoom = camera.zoom;
                        }
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.peekless.meals',
                      ),
                      MarkerLayer(
                        markers: [
                          // Marker Merchant dari Supabase
                          ...List.generate(_filteredStores.length, (index) {
                            final store = _filteredStores[index];
                            final isSelected = index == _selectedStoreIndex;

                            return Marker(
                              point: store.location,
                              width: 46,
                              height: 46,
                              child: GestureDetector(
                                onTap: () => _selectStore(index),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected ? mapOrange : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.black,
                                      width: 2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black,
                                        offset: Offset(2, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.storefront,
                                    size: 22,
                                    color: isSelected ? Colors.white : mapBrown,
                                  ),
                                ),
                              ),
                            );
                          }),

                          // Marker Posisi GPS User
                          if (_userLocation != null)
                            Marker(
                              point: _userLocation!,
                              width: 42,
                              height: 42,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: userBlue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black45,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.person_pin_circle,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  if (_isLoading)
                    const Center(
                      child: CircularProgressIndicator(color: mapOrange),
                    ),

                  // ZOOM IN
                  Positioned(
                    top: 16,
                    right: 15,
                    child: _MapControl(
                      icon: Icons.add,
                      onTap: () => _changeZoom(1),
                    ),
                  ),

                  // ZOOM OUT
                  Positioned(
                    top: 68,
                    right: 15,
                    child: _MapControl(
                      icon: Icons.remove,
                      onTap: () => _changeZoom(-1),
                    ),
                  ),

                  // TOMBOL GPS SAYA
                  Positioned(
                    top: 120,
                    right: 15,
                    child: _MapControl(
                      icon: Icons.my_location,
                      onTap: () => _detectUserLocation(moveCamera: true),
                    ),
                  ),

                  // FLOATING STORE CARD (SESUAI MOCKUP + TOMBOL LIHAT DETAIL)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                        ],
                      ),
                      child: _errorMessage != null
                          ? Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                              ),
                            )
                          : selectedStore == null
                              ? const Text(
                                  'Tidak ada toko ditemukan di peta.',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.network(
                                            selectedStore.imageUrl,
                                            width: 68,
                                            height: 68,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    Container(
                                              width: 68,
                                              height: 68,
                                              color: const Color(0xFFFFF3E8),
                                              child: const Icon(
                                                Icons.storefront,
                                                color: mapOrange,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      selectedStore.name,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 17,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFFEAF7EB,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                        color: mapGreen,
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      'OPEN NOW',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: mapGreen,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    size: 14,
                                                    color: Color(0xFF666666),
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    '${_formatShortDistance(selectedStore)} dari lokasimu',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Color(0xFF666666),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 7),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFF222222),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  selectedStore.category,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 11),
                                      child: Divider(
                                        height: 1,
                                        color: Color(0xFFDDDDDD),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Mulai dari',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF777777),
                                              ),
                                            ),
                                            Text(
                                              selectedStore.startingPrice,
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.w800,
                                                color: mapOrange,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Spacer(),
                                        SizedBox(
                                          height: 44,
                                          child: ElevatedButton(
                                            onPressed: () =>
                                                _openStoreDetail(selectedStore),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: mapOrange,
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                              side: const BorderSide(
                                                color: Colors.black,
                                                width: 1.5,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  11,
                                                ),
                                              ),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'LIHAT DETAIL',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                                SizedBox(width: 6),
                                                Icon(
                                                  Icons.arrow_forward,
                                                  size: 17,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapControl extends StatelessWidget {
  const _MapControl({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 1.4),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: mapBrown),
        ),
      ),
    );
  }
}
