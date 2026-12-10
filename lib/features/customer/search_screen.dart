
import 'package:material_ui/material_ui.dart';
import 'filter_screen.dart';

const Color orange = Color(0xFFF47B20);
const Color brown = Color(0xFF96500E);
const Color green = Color(0xFF26752B);

// =====================================
// MODEL SEARCH STORE
// =====================================

class SearchStore {
  final String id;
  final String name;
  final String category;
  final double rating;
  final String distance;
  final String priceRange;
  final String image;
  final String badge;
  final String buttonLabel;

  const SearchStore({
    required this.id,
    required this.name,
    this.category = 'Toko',
    this.rating = 0,
    this.distance = '-',
    this.priceRange = '-',
    this.image = '',
    this.badge = '',
    this.buttonLabel = 'LIHAT DETAIL',
  });
}

// =====================================
// SEARCH SCREEN
// =====================================

class SearchScreen extends StatefulWidget {
  final List<SearchStore> stores;
  final List<String> categories;

  const SearchScreen({
    super.key,
    this.stores = const [],
    this.categories = const [],
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {

  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';

  // FILTER
  String _selectedCategory = 'Semua';
  String _selectedDistance = 'Semua';
  double _minimumRating = 0;
  String _sortBy = 'Terdekat';

  // RIWAYAT AWAL KOSONG
  final List<String> _searchHistory = [];

  int selectedNav = 0;

  // =====================================
  // FILTER DATA TOKO
  // =====================================

  List<SearchStore> get _filteredStores {

    final query = _searchQuery.toLowerCase().trim();

    List<SearchStore> results = widget.stores.where((store) {

      final matchesSearch =
          query.isEmpty ||
          store.name.toLowerCase().contains(query) ||
          store.category.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == 'Semua' ||
          store.category.toLowerCase() ==
              _selectedCategory.toLowerCase();

      final matchesRating =
          store.rating >= _minimumRating;

      final distanceValue = _getDistance(store.distance);

      bool matchesDistance = true;

      if (_selectedDistance == '< 1km') {
        matchesDistance = distanceValue < 1;
      } else if (_selectedDistance == '1–3km') {
        matchesDistance =
            distanceValue >= 1 && distanceValue <= 3;
      } else if (_selectedDistance == '5km+') {
        matchesDistance = distanceValue >= 5;
      }

      return matchesSearch &&
          matchesCategory &&
          matchesRating &&
          matchesDistance;

    }).toList();

    // SORTING

    if (_sortBy == 'Terdekat') {
      results.sort(
        (a, b) => _getDistance(a.distance)
            .compareTo(_getDistance(b.distance)),
      );
    } else if (_sortBy == 'Rating Tertinggi') {
      results.sort(
        (a, b) => b.rating.compareTo(a.rating),
      );
    } else if (_sortBy == 'Harga Terendah') {
      results.sort(
        (a, b) => _getPrice(a.priceRange)
            .compareTo(_getPrice(b.priceRange)),
      );
    }

    return results;
  }

  // =====================================
  // CONVERT DISTANCE
  // =====================================

  double _getDistance(String distance) {
    final value = double.tryParse(
      distance.replaceAll(
        RegExp(r'[^0-9.]'),
        '',
      ),
    );

    return value ?? 999999;
  }

  // =====================================
  // CONVERT PRICE
  // =====================================

  double _getPrice(String price) {
    final value = double.tryParse(
      price.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      ),
    );

    return value ?? 999999999;
  }

  // =====================================
  // SEARCH HISTORY
  // =====================================

  void _saveSearch(String value) {
    final query = value.trim();

    if (query.isEmpty) return;

    setState(() {
      _searchHistory.remove(query);
      _searchHistory.insert(0, query);

      if (_searchHistory.length > 8) {
        _searchHistory.removeLast();
      }

      _searchQuery = query;
    });
  }

  void _selectHistory(String value) {
    _searchController.text = value;

    setState(() {
      _searchQuery = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
    });
  }

  void _deleteHistory(String value) {
    setState(() {
      _searchHistory.remove(value);
    });
  }

  void _deleteAllHistory() {
    setState(() {
      _searchHistory.clear();
    });
  }

  // =====================================
  // OPEN FILTER SCREEN
  // =====================================

  Future<void> _openFilterScreen() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FilterScreen(
          categories: widget.categories,
          selectedCategory: _selectedCategory,
          selectedDistance: _selectedDistance,
          minimumRating: _minimumRating,
          sortBy: _sortBy,
        ),
      ),
    );

    if (!mounted || result == null) return;

    if (result is Map) {
      setState(() {
        _selectedCategory =
            result['category'] as String? ?? 'Semua';

        _selectedDistance =
            result['distance'] as String? ?? 'Semua';

        _minimumRating =
            (result['minimumRating'] as num?)?.toDouble() ?? 0;

        _sortBy =
            result['sortBy'] as String? ?? 'Terdekat';
      });
    }
  }

  // =====================================
  // ACTIVE FILTER
  // =====================================

  bool get _hasActiveFilter {
    return _selectedCategory != 'Semua' ||
        _selectedDistance != 'Semua' ||
        _minimumRating > 0 ||
        _sortBy != 'Terdekat';
  }

  // =====================================
  // DISPOSE
  // =====================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // =====================================
  // BUILD
  // =====================================

  @override
  Widget build(BuildContext context) {

    final results = _filteredStores;

    final isSearching =
        _searchQuery.isNotEmpty || _hasActiveFilter;

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [

            // HEADER SEARCH
            _buildSearchHeader(),

            // CONTENT
            Expanded(
              child: isSearching
                  ? _buildSearchResults(results)
                  : _buildInitialContent(),
            ),

            // BOTTOM NAVIGATION
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // =====================================
  // HEADER
  // =====================================

  Widget _buildSearchHeader() {

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 20),

      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.black,
            width: 4,
          ),
        ),
      ),

      child: Row(
        children: [

          // BACK
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back,
              color: brown,
              size: 27,
            ),
          ),

          const SizedBox(width: 30),

          // SEARCH INPUT
          Expanded(
            child: Container(
              height: 42,

              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFF777777),
                  width: 1,
                ),
              ),

              child: Row(
                children: [

                  const SizedBox(width: 10),

                  const Icon(
                    Icons.search,
                    color: Color(0xFF444444),
                    size: 22,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: TextField(
                      controller: _searchController,

                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },

                      onSubmitted: _saveSearch,

                      decoration: const InputDecoration(
                        hintText: 'Cari makanan atau toko...',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF555555),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),

                      style: const TextStyle(
                        fontSize: 14,
                      ),
                    ),
                  ),

                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      onPressed: _clearSearch,
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 24),

          // FILTER BUTTON
          GestureDetector(
            onTap: _openFilterScreen,
            child: const Icon(
              Icons.tune,
              color: brown,
              size: 25,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // INITIAL CONTENT
  // =====================================

  Widget _buildInitialContent() {

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),

      children: [

        // SEARCH HISTORY
        if (_searchHistory.isNotEmpty) ...[

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              const Text(
                'Pencarian Terakhir',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              GestureDetector(
                onTap: _deleteAllHistory,
                child: const Text(
                  'Hapus Semua',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ..._searchHistory.map((history) {

            return Container(
              height: 65,

              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black,
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                ),
              ),

              child: Row(
                children: [

                  const Icon(
                    Icons.history,
                    color: Color(0xFF555555),
                    size: 23,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectHistory(history),
                      child: Text(
                        history,
                        style: const TextStyle(
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () => _deleteHistory(history),
                    icon: const Icon(
                      Icons.close,
                      color: Color(0xFF555555),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 35),
        ],

        // RECOMMENDATION TITLE
        const Text(
          'Rekomendasi Toko',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        // RECOMMENDATION LIST
        _buildStoreList(widget.stores),
      ],
    );
  }

  // =====================================
  // SEARCH RESULTS
  // =====================================

  Widget _buildSearchResults(List<SearchStore> results) {

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),

      children: [

        if (_hasActiveFilter) ...[
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [

              if (_selectedCategory != 'Semua')
                _filterChip(_selectedCategory),

              if (_selectedDistance != 'Semua')
                _filterChip(_selectedDistance),

              if (_minimumRating > 0)
                _filterChip(
                  '${_minimumRating.toStringAsFixed(1)}+',
                ),

              if (_sortBy != 'Terdekat')
                _filterChip(_sortBy),
            ],
          ),

          const SizedBox(height: 15),
        ],

        Text(
          '${results.length} toko ditemukan',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        if (results.isEmpty)
          _buildEmptyState()
        else
          _buildStoreList(results),
      ],
    );
  }

  // =====================================
  // FILTER CHIP
  // =====================================

  Widget _filterChip(String label) {

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),

      decoration: BoxDecoration(
        color: const Color(0xFFFFE5CC),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        label,
        style: const TextStyle(
          color: brown,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // =====================================
  // STORE LIST
  // =====================================

  Widget _buildStoreList(List<SearchStore> stores) {

    if (stores.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: stores.map((store) {

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 24),

          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Colors.black,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black,
                offset: Offset(3, 5),
                blurRadius: 0,
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // IMAGE
              SizedBox(
                height: 194,
                width: double.infinity,

                child: Stack(
                  fit: StackFit.expand,
                  children: [

                    store.image.isNotEmpty
                        ? Image.network(
                            store.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, error, stackTrace) {
                              return _buildImagePlaceholder();
                            },
                          )
                        : _buildImagePlaceholder(),

                    if (store.badge.isNotEmpty)
                      Positioned(
                        top: 16,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),

                          decoration: BoxDecoration(
                            color: store.badge.toUpperCase() ==
                                    'SURPRISE DEAL'
                                ? orange
                                : const Color(0xFF222222),

                            border: Border.all(
                              color: Colors.black,
                              width: 1.5,
                            ),

                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black,
                                offset: Offset(2, 2),
                                blurRadius: 0,
                              ),
                            ],
                          ),

                          child: Text(
                            store.badge.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // STORE INFORMATION
              Padding(
                padding: const EdgeInsets.all(15),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // NAME AND RATING
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Expanded(
                          child: Text(
                            store.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),

                          decoration: BoxDecoration(
                            color: green,
                            border: Border.all(
                              color: Colors.black,
                              width: 1.5,
                            ),
                          ),

                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.white,
                                size: 13,
                              ),

                              const SizedBox(width: 3),

                              Text(
                                store.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 3),

                    // CATEGORY
                    Text(
                      store.category,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF777777),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // DISTANCE
                    Row(
                      children: [

                        const Icon(
                          Icons.navigation_outlined,
                          size: 14,
                          color: Color(0xFF555555),
                        ),

                        const SizedBox(width: 5),

                        Text(
                          store.distance,
                          style: const TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // PRICE AND BUTTON
                    Row(
                      children: [

                        Expanded(
                          child: Text(
                            store.priceRange,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        _buildStoreButton(store),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // =====================================
  // STORE BUTTON
  // =====================================

  Widget _buildStoreButton(SearchStore store) {

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Memilih ${store.name}'),
          ),
        );
      },

      child: Container(
        constraints: const BoxConstraints(
          minWidth: 120,
        ),

        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),

        decoration: BoxDecoration(
          color: orange,
          border: Border.all(
            color: Colors.black,
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(3, 4),
              blurRadius: 0,
            ),
          ],
        ),

        child: Text(
          store.buttonLabel,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // =====================================
  // IMAGE PLACEHOLDER
  // =====================================

  Widget _buildImagePlaceholder() {

    return Container(
      color: const Color(0xFFEEEEEE),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 55,
          color: Colors.grey,
        ),
      ),
    );
  }

  // =====================================
  // EMPTY STATE
  // =====================================

  Widget _buildEmptyState() {

    return Padding(
      padding: const EdgeInsets.only(top: 65),

      child: Center(
        child: Column(
          children: [

            Icon(
              Icons.search_off,
              size: 65,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 15),

            const Text(
              'Toko tidak ditemukan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Coba kata kunci atau filter lainnya.',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // BOTTOM NAVIGATION
  // =====================================

  Widget _buildBottomNavigation() {

    final items = [
      {
        'icon': Icons.explore,
        'label': 'Explore',
      },
      {
        'icon': Icons.map_outlined,
        'label': 'Map',
      },
      {
        'icon': Icons.receipt_long_outlined,
        'label': 'Orders',
      },
      {
        'icon': Icons.person_outline,
        'label': 'Profile',
      },
    ];

    return Container(
      height: 65,

      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFDDDDDD),
            width: 1,
          ),
        ),
      ),

      child: Row(
        children: List.generate(items.length, (index) {

          final selected = selectedNav == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedNav = index;
                });

                if (index != 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${items[index]['label']} akan dibuat berikutnya',
                      ),
                    ),
                  );
                } else {
                  Navigator.pop(context);
                }
              },

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  Icon(
                    items[index]['icon'] as IconData,
                    size: 22,
                    color: selected
                        ? orange
                        : const Color(0xFF555B60),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    items[index]['label'] as String,
                    style: TextStyle(
                      fontSize: 10,
                      color: selected
                          ? orange
                          : const Color(0xFF777777),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
