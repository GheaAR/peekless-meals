import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color favOrange = Color(0xFFF47B20);
const Color favBrown = Color(0xFFB8753F);
const Color favGreen = Color(0xFF1DB954);

class FavoriteDealItem {
  final String id;
  final String storeName;
  final String title;
  final String discountLabel;
  final String rating;
  final String promoPrice;
  final String originalPrice;
  final String imageUrl;
  final bool isRestaurant;
  bool isFavorite;

  FavoriteDealItem({
    required this.id,
    required this.storeName,
    required this.title,
    required this.discountLabel,
    required this.rating,
    required this.promoPrice,
    required this.originalPrice,
    required this.imageUrl,
    this.isRestaurant = false,
    this.isFavorite = true,
  });
}

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilter = 0; // 0: Deals Favorit, 1: Restoran Favorit
  String _query = '';
  bool _isLoading = true;

  List<FavoriteDealItem> _items = [];

  final List<FavoriteDealItem> _defaultItems = [
    FavoriteDealItem(
      id: '1',
      storeName: 'Bakery Enak',
      title: 'Bakery Mix Box',
      discountLabel: '60% OFF',
      rating: '4.8',
      promoPrice: 'Rp 35.000',
      originalPrice: 'Rp 85.000',
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800',
      isRestaurant: false,
    ),
    FavoriteDealItem(
      id: '2',
      storeName: 'Dinner Mystery',
      title: 'Sunda Feast Box',
      discountLabel: '62% OFF',
      rating: '4.9',
      promoPrice: 'Rp 45.000',
      originalPrice: 'Rp 120.000',
      imageUrl:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=800',
      isRestaurant: false,
    ),
    FavoriteDealItem(
      id: '3',
      storeName: 'Afternoon Snack',
      title: 'Caffeine & Cake Mix',
      discountLabel: '61% OFF',
      rating: '4.7',
      promoPrice: 'Rp 25.000',
      originalPrice: 'Rp 65.000',
      imageUrl:
          'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800',
      isRestaurant: false,
    ),
    FavoriteDealItem(
      id: '4',
      storeName: 'Bakery Enak',
      title: 'Bakery Enak • Roti & Pastry',
      discountLabel: 'BUKA',
      rating: '4.8',
      promoPrice: 'Mulai Rp 25.000',
      originalPrice: 'Rp 65.000',
      imageUrl:
          'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800',
      isRestaurant: true,
    ),
    FavoriteDealItem(
      id: '5',
      storeName: 'Warteg Bahagia',
      title: 'Warteg Bahagia • Masakan Rumahan',
      discountLabel: 'BUKA',
      rating: '4.9',
      promoPrice: 'Mulai Rp 15.000',
      originalPrice: 'Rp 35.000',
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
      isRestaurant: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user != null) {
        final rows = await supabase
            .from('user_favorites')
            .select('*')
            .eq('user_id', user.id);

        if (rows is List && rows.isNotEmpty) {
          _items = rows.map((raw) {
            final map = Map<String, dynamic>.from(raw as Map);
            return FavoriteDealItem(
              id: map['item_id']?.toString() ?? map['id'].toString(),
              storeName: map['store_name']?.toString() ?? 'Mitra Peekless',
              title: map['title']?.toString() ?? 'Mystery Box',
              discountLabel: map['discount_label']?.toString() ?? '50% OFF',
              rating: map['rating']?.toString() ?? '4.8',
              promoPrice: map['promo_price']?.toString() ?? 'Rp 25.000',
              originalPrice: map['original_price']?.toString() ?? 'Rp 60.000',
              imageUrl: map['image_url']?.toString() ?? '',
              isRestaurant: map['is_restaurant'] == true,
            );
          }).toList();
        } else {
          _items = List<FavoriteDealItem>.from(_defaultItems);
        }
      } else {
        _items = List<FavoriteDealItem>.from(_defaultItems);
      }
    } catch (_) {
      _items = List<FavoriteDealItem>.from(_defaultItems);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<FavoriteDealItem> get _filteredItems {
    return _items.where((item) {
      if (!item.isFavorite) return false;
      final matchesTab =
          _selectedFilter == 0 ? !item.isRestaurant : item.isRestaurant;
      if (!matchesTab) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return item.title.toLowerCase().contains(q) ||
          item.storeName.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _toggleFavorite(FavoriteDealItem item) async {
    setState(() {
      item.isFavorite = !item.isFavorite;
    });

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user != null) {
        if (!item.isFavorite) {
          await supabase
              .from('user_favorites')
              .delete()
              .eq('user_id', user.id)
              .eq('item_id', item.id);
        } else {
          await supabase.from('user_favorites').upsert({
            'user_id': user.id,
            'item_id': item.id,
            'store_name': item.storeName,
            'title': item.title,
            'discount_label': item.discountLabel,
            'rating': item.rating,
            'promo_price': item.promoPrice,
            'original_price': item.originalPrice,
            'image_url': item.imageUrl,
            'is_restaurant': item.isRestaurant,
          });
        }
      }
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          item.isFavorite
              ? '${item.title} ditambahkan ke favorit.'
              : '${item.title} dihapus dari daftar favorit.',
        ),
        action: SnackBarAction(
          label: 'Urungkan',
          textColor: favOrange,
          onPressed: () => _toggleFavorite(item),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredItems;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2.5),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: favBrown),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Favorite',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: favBrown,
                    ),
                  ),
                ],
              ),
            ),

            // SEARCH BAR + FILTER TABS
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 16, 17, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.black, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: const InputDecoration(
                        hintText: 'Cari favorit...',
                        hintStyle: TextStyle(
                          color: Color(0xFF777777),
                          fontSize: 15,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF555555),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildFilterChip(label: 'Deals Favorit', index: 0),
                      const SizedBox(width: 10),
                      _buildFilterChip(label: 'Restoran Favorit', index: 1),
                    ],
                  ),
                ],
              ),
            ),

            // DAFTAR KARTU FAVORIT
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: favOrange),
                    )
                  : visibleItems.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada item favorit yang cocok.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(17, 6, 17, 24),
                          itemCount: visibleItems.length,
                          itemBuilder: (context, index) {
                            return _buildFavoriteCard(visibleItems[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({required String label, required int index}) {
    final isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? favOrange : Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black, offset: Offset(2, 3)),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(FavoriteDealItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
                child: Image.network(
                  item.imageUrl,
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 190,
                    color: const Color(0xFFFFF3E8),
                    child: const Center(
                      child: Icon(Icons.fastfood, size: 52, color: favOrange),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: favGreen,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    item.discountLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => _toggleFavorite(item),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.black, width: 1.8),
                      boxShadow: const [
                        BoxShadow(color: Colors.black, offset: Offset(2, 2)),
                      ],
                    ),
                    child: Icon(
                      item.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: const Color(0xFFE91E63),
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.storeName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF777777),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(Icons.star, size: 16, color: Color(0xFFFBC02D)),
                    const SizedBox(width: 4),
                    Text(
                      item.rating,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      item.promoPrice,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: favOrange,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      item.originalPrice,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF888888),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}