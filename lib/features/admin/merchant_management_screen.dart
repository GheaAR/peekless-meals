import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'merchant_detail_admin_screen.dart';

class MerchantManagementScreen extends StatefulWidget {
  const MerchantManagementScreen({super.key});

  @override
  State<MerchantManagementScreen> createState() =>
      _MerchantManagementScreenState();
}

class _MerchantManagementScreenState extends State<MerchantManagementScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _softGreenBg = Color(0xFFEAF6EA);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String _selectedFilter = 'Semua';
  String _searchQuery = '';

  List _allMerchants = [];

  @override
  void initState() {
    super.initState();
    _fetchMerchants();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchMerchants() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      final List normalized = [];

      // 1. Cek dari tabel merchant_applications
      try {
        final appRes = await _supabase
            .from('merchant_applications')
            .select('*')
            .order('created_at', ascending: false);

        for (final item in List.from(appRes)) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            map['_source_table'] = 'merchant_applications';
            map['restaurant_name'] = map['restaurant_name'] ??
                map['store_name'] ??
                map['merchant_name'] ??
                map['name'] ??
                'Restoran Mitra';
            normalized.add(map);
          }
        }
      } catch (_) {}

      // 2. Jika kosong atau ada data tambahan di tabel merchants
      if (normalized.isEmpty) {
        try {
          final merchantRes = await _supabase
              .from('merchants')
              .select('*')
              .order('created_at', ascending: false);

          for (final item in List.from(merchantRes)) {
            if (item is Map) {
              final map = Map<String, dynamic>.from(item);
              map['_source_table'] = 'merchants';
              map['restaurant_name'] = map['restaurant_name'] ??
                  map['store_name'] ??
                  map['merchant_name'] ??
                  map['name'] ??
                  'Restoran Mitra';
              map['status'] = map['status'] ?? 'approved';
              normalized.add(map);
            }
          }
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() {
        _allMerchants = normalized;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data merchant: $e')),
      );
    }
  }

  List get _filteredMerchants {
    return _allMerchants.where((rawItem) {
      final item = Map<String, dynamic>.from(rawItem as Map);
      final name = (item['restaurant_name']?.toString() ?? '').toLowerCase();
      final category = (item['category']?.toString() ?? '').toLowerCase();
      final address = (item['address']?.toString() ?? '').toLowerCase();
      final status = (item['status']?.toString() ?? 'pending').toLowerCase();

      final matchesQuery = _searchQuery.isEmpty ||
          name.contains(_searchQuery) ||
          category.contains(_searchQuery) ||
          address.contains(_searchQuery);

      if (!matchesQuery) return false;

      if (_selectedFilter == 'Pending') {
        return status == 'pending';
      } else if (_selectedFilter == 'Aktif') {
        return status == 'approved' || status == 'active';
      } else if (_selectedFilter == 'Ditolak') {
        return status == 'rejected' || status == 'suspended';
      }
      return true;
    }).toList();
  }

  int _countByStatus(String filterKey) {
    if (filterKey == 'Semua') return _allMerchants.length;
    return _allMerchants.where((rawItem) {
      final item = Map<String, dynamic>.from(rawItem as Map);
      final status = (item['status']?.toString() ?? 'pending').toLowerCase();
      if (filterKey == 'Pending') return status == 'pending';
      if (filterKey == 'Aktif') return status == 'approved' || status == 'active';
      if (filterKey == 'Ditolak') {
        return status == 'rejected' || status == 'suspended';
      }
      return false;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredMerchants;
    final pendingCount = _countByStatus('Pending');
    final activeCount = _countByStatus('Aktif');

    return Scaffold(
      backgroundColor: _scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(pendingCount, activeCount),
            _buildSearchAndFilterBar(),
            Expanded(
              child: RefreshIndicator(
                color: _primaryOrange,
                onRefresh: _fetchMerchants,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: _primaryOrange),
                      )
                    : filteredList.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: _softOrangeBg,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.store_mall_directory_outlined,
                                        size: 36,
                                        color: _primaryOrange,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'Tidak ada data merchant ditemukan',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: _textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Coba ubah filter status atau kata kunci pencarian',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: _textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: filteredList.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final merchant = Map<String, dynamic>.from(
                                filteredList[index] as Map,
                              );
                              return _buildMerchantCard(merchant);
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int pendingCount, int activeCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _primaryOrange,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manajemen Merchant',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Verifikasi mitra & kelola status toko',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: _textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _softOrangeBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _primaryOrange.withValues(alpha: 0.3)),
            ),
            child: Text(
              '$pendingCount Pending • $activeCount Aktif',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: _secondaryBrown,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    final filters = ['Semua', 'Pending', 'Aktif', 'Ditolak'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (val) {
              setState(() => _searchQuery = val.trim().toLowerCase());
            },
            decoration: InputDecoration(
              hintText: 'Cari nama restoran, kategori, atau lokasi...',
              hintStyle: const TextStyle(fontSize: 13, color: _textMuted),
              prefixIcon: const Icon(Icons.search_rounded, color: _secondaryBrown),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 19),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: Color(0xFFEDE6DF)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: _primaryOrange, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final label = filters[index];
                final isSelected = _selectedFilter == label;
                final count = _countByStatus(label);

                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = label),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? _primaryOrange : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? _primaryOrange
                            : const Color(0xFFE5DDD5),
                      ),
                    ),
                    child: Text(
                      '$label ($count)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : _textMuted,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMerchantCard(Map<String, dynamic> merchant) {
    final name = merchant['restaurant_name']?.toString() ?? 'Restoran Mitra';
    final category = merchant['category']?.toString() ?? 'Kuliner & Restoran';
    final address = merchant['address']?.toString() ?? 'Alamat belum diisi';
    final status = (merchant['status']?.toString() ?? 'pending').toLowerCase();
    final logoUrl =
        merchant['logo_url']?.toString() ?? merchant['image_url']?.toString();

    Color statusBg = _softOrangeBg;
    Color statusColor = _primaryOrange;
    String statusText = 'Pending';

    if (status == 'approved' || status == 'active') {
      statusBg = _softGreenBg;
      statusColor = _accentGreen;
      statusText = 'Aktif';
    } else if (status == 'rejected') {
      statusBg = const Color(0xFFFFEBEE);
      statusColor = Colors.red.shade700;
      statusText = 'Ditolak';
    } else if (status == 'suspended') {
      statusBg = const Color(0xFFEEEEEE);
      statusColor = Colors.grey.shade800;
      statusText = 'Nonaktif';
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final updated = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => MerchantDetailAdminScreen(merchant: merchant),
            ),
          );
          if (updated == true) {
            _fetchMerchants();
          }
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDE6DF)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _softOrangeBg,
                  borderRadius: BorderRadius.circular(13),
                  image: (logoUrl != null && logoUrl.isNotEmpty)
                      ? DecorationImage(
                          image: NetworkImage(logoUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: (logoUrl == null || logoUrl.isEmpty)
                    ? const Icon(
                        Icons.storefront_rounded,
                        color: _primaryOrange,
                        size: 26,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _secondaryBrown,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13.5,
                          color: _textMuted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            address,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: _secondaryBrown,
              ),
            ],
          ),
        ),
      ),
    );
  }
}