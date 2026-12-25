import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'search_screen.dart';
import 'notification_screen.dart';

const Color orange = Color(0xFFF47B20);
const Color brown = Color(0xFF96500E);
const Color green = Color(0xFF26752B);

// =====================================
// MODEL KATEGORI
// =====================================

class FoodCategory {
  final String id;
  final String name;

  const FoodCategory({required this.id, required this.name});

  static const List<FoodCategory> dummyList = [
    FoodCategory(id: 'cat-1', name: 'Makanan Berat'),
    FoodCategory(id: 'cat-2', name: 'Minuman'),
    FoodCategory(id: 'cat-3', name: 'Bakery'),
  ];
}

// =====================================
// MODEL RESTORAN / TOKO
// =====================================

class Restaurant {
  final String id;
  final String name;
  final String category;
  final String rating;
  final String distance;
  final String image;
  final int availableDeals;

  const Restaurant({
    required this.id,
    required this.name,
    this.category = 'Toko',
    required this.rating,
    required this.distance,
    required this.image,
    required this.availableDeals,
  });

  static const List<Restaurant> dummyList = [
    Restaurant(
      id: 'res-1',
      name: 'Bakery Enak',
      category: 'Bakery',
      rating: '4.8',
      distance: '0.8 km',
      image:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600',
      availableDeals: 2,
    ),
    Restaurant(
      id: 'res-2',
      name: 'Warteg Bahari Express',
      category: 'Makanan Berat',
      rating: '4.8',
      distance: '0.5 km',
      image:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=600',
      availableDeals: 3,
    ),
    Restaurant(
      id: 'res-3',
      name: 'Ayam Bakar Mas Mono',
      category: 'Makanan Berat',
      rating: '4.6',
      distance: '1.2 km',
      image:
          'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=600',
      availableDeals: 1,
    ),
    Restaurant(
      id: 'res-4',
      name: 'Kopi Kenanga Senja',
      category: 'Minuman',
      rating: '4.9',
      distance: '0.8 km',
      image:
          'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600',
      availableDeals: 5,
    ),
  ];
}

// =====================================
// MODEL SPECIAL DEAL
// =====================================

class SpecialDeal {
  final String id;
  final String title;
  final String description;
  final String price;
  final String originalPrice;
  final String image;

  const SpecialDeal({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.image,
  });

  static const List<SpecialDeal> dummyList = [
    SpecialDeal(
      id: 'deal-1',
      title: 'Special Deals',
      description:
          'Isi kotak ini benar-benar rahasia, tapi dijamin mengenyangkan!',
      price: 'Rp 25k',
      originalPrice: 'Rp 65k',
      image: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600',
    ),
    SpecialDeal(
      id: 'deal-2',
      title: 'Mystery Pastry Box',
      description:
          'Aneka roti dan kue segar pilihan akhir hari dengan harga hemat.',
      price: 'Rp 20k',
      originalPrice: 'Rp 50k',
      image: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=600',
    ),
  ];
}

// =====================================
// HOME SCREEN
// =====================================

class HomeScreen extends StatefulWidget {
  final List<FoodCategory> categories;
  final List<Restaurant> restaurants;
  final List<SpecialDeal> deals;

  const HomeScreen({
    super.key,
    this.categories = FoodCategory.dummyList,
    this.restaurants = Restaurant.dummyList,
    this.deals = SpecialDeal.dummyList,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedCategory = 0;

  Duration remaining = const Duration(hours: 2, minutes: 45);

  Timer? countdownTimer;

  List<FoodCategory> get _categories =>
      widget.categories.isNotEmpty ? widget.categories : FoodCategory.dummyList;

  List<SpecialDeal> get _deals =>
      widget.deals.isNotEmpty ? widget.deals : SpecialDeal.dummyList;

  List<Restaurant> get _restaurants =>
      widget.restaurants.isNotEmpty ? widget.restaurants : Restaurant.dummyList;

  List<Restaurant> get _filteredRestaurants {
    if (selectedCategory == 0) return _restaurants;
    final categoryName = _categories[selectedCategory - 1].name.toLowerCase();
    return _restaurants
        .where((r) => r.category.toLowerCase() == categoryName)
        .toList();
  }

  @override
  void initState() {
    super.initState();

    if (_deals.isNotEmpty) {
      countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || remaining.inSeconds <= 0) {
          timer.cancel();
          return;
        }

        setState(() {
          remaining -= const Duration(seconds: 1);
        });
      });
    }
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }

  // =====================================
  // TIMER
  // =====================================

  String get timerText {
    final hours = remaining.inHours.toString().padLeft(2, '0');

    final minutes = (remaining.inMinutes % 60).toString().padLeft(2, '0');

    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  // =====================================
  // MESSAGE
  // =====================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  // =====================================
  // NAVIGASI SEARCH SCREEN
  // =====================================

  void openSearchScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchScreen(
          stores: _restaurants.map((restaurant) {
            return SearchStore(
              id: restaurant.id,
              name: restaurant.name,
              category: restaurant.category,
              rating: double.tryParse(restaurant.rating) ?? 0,
              distance: restaurant.distance,
              image: restaurant.image,
              priceRange: '-',
            );
          }).toList(),
          categories: _categories.map((category) => category.name).toList(),
        ),
      ),
    );
  }

  // =====================================
  // BUILD
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 28),

                    _buildSearchBar(),

                    const SizedBox(height: 40),

                    _buildCategories(),

                    if (_deals.isNotEmpty) ...[
                      const SizedBox(height: 38),
                      _buildDealTitle(),
                      const SizedBox(height: 16),
                      _buildDealList(),
                    ],

                    if (_restaurants.isNotEmpty) ...[
                      const SizedBox(height: 36),
                      _buildRestaurantTitle(),
                      const SizedBox(height: 16),
                      _buildRestaurantList(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // HEADER
  // =====================================

  Widget _buildHeader() {
    return Container(
      height: 69,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.black, width: 5)),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo.png',
            width: 38,
            height: 38,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.restaurant, color: orange, size: 30);
            },
          ),

          const SizedBox(width: 14),

          const Expanded(
            child: Text(
              'Peekless Meals',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB8753F),
              ),
            ),
          ),

          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationScreen(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none, color: brown, size: 25),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SEARCH BAR
  // =====================================

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: GestureDetector(
        onTap: openSearchScreen,
        child: Container(
          height: 59,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.black, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black,
                offset: Offset(4, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.search, color: Color(0xFF555555), size: 23),

              SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Mau makan misteri apa hari ini?',
                  style: TextStyle(fontSize: 15, color: Color(0xFF888888)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // CATEGORIES
  // DATA DARI ADMIN
  // =====================================

  Widget _buildCategories() {
    return SizedBox(
      height: 43,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            ...List.generate(_categories.length + 1, (index) {
              final isAll = index == 0;
              final selected = selectedCategory == index;

              final label = isAll ? 'Semua' : _categories[index - 1].name;

              final width = isAll
                  ? 94.0
                  : (label.length * 8.0 + 35).clamp(100.0, 180.0).toDouble();

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategory = index;
                  });
                },
                child: Container(
                  width: width,
                  height: 37,
                  margin: const EdgeInsets.only(right: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? orange : Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.black, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(2, 4),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // =====================================
  // SPECIAL DEAL TITLE
  // =====================================

  Widget _buildDealTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Surprise Deal Hari Ini',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: orange,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt, color: Colors.white, size: 14),
                const SizedBox(width: 3),
                Text(
                  'BERAKHIR DALAM $timerText',
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SPECIAL DEAL LIST
  // DATA DARI MERCHANT / ADMIN
  // =====================================

  Widget _buildDealList() {
    return SizedBox(
      height: 270,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 17),
        itemCount: _deals.length,
        separatorBuilder: (_, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final deal = _deals[index];

          return Container(
            width: 340,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Colors.black, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  offset: Offset(0, 5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FLASH SALE',
                        style: TextStyle(
                          color: orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        deal.title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        deal.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),

                      const Spacer(),

                      Text(
                        deal.price,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),

                      Text(
                        deal.originalPrice,
                        style: const TextStyle(
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            showMessage('Memilih ${deal.title}');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('PESAN SEKARANG'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                SizedBox(
                  width: 105,
                  height: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      deal.image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const ColoredBox(
                          color: Color(0xFFEEEEEE),
                          child: Icon(Icons.image),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =====================================
  // RESTAURANT TITLE
  // =====================================

  Widget _buildRestaurantTitle() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 17),
      child: Text(
        'Restoran Terdekat',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
    );
  }

  // =====================================
  // RESTAURANT LIST
  // DATA DARI MERCHANT
  // =====================================

  Widget _buildRestaurantList() {
    final visibleRestaurants = _filteredRestaurants;

    if (visibleRestaurants.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 17, vertical: 16),
        child: Text(
          'Belum ada restoran pada kategori ini.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Column(
        children: visibleRestaurants.map((restaurant) {
          return Container(
            height: 110,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Colors.black, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  offset: Offset(0, 3),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    restaurant.image,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 80,
                        height: 80,
                        color: const Color(0xFFEEEEEE),
                        child: const Icon(Icons.restaurant),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),

                      const SizedBox(height: 4),

                      Row(
                        children: [
                          const Icon(Icons.star, color: orange, size: 15),

                          const SizedBox(width: 3),

                          Text(
                            restaurant.rating,
                            style: const TextStyle(fontSize: 12, color: orange),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              '• ${restaurant.distance}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '${restaurant.availableDeals} Surprise Deal tersedia',
                        style: const TextStyle(fontSize: 10, color: green),
                      ),
                    ],
                  ),
                ),

                const Icon(Icons.chevron_right, color: Color(0xFF555555)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
