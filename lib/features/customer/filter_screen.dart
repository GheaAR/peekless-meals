
import 'package:material_ui/material_ui.dart';

const Color orange = Color(0xFFF47B20);
const Color brown = Color(0xFF96500E);

class FilterScreen extends StatefulWidget {
  final List<String> categories;
  final String selectedCategory;
  final String selectedDistance;
  final double minimumRating;
  final String sortBy;

  const FilterScreen({
    super.key,
    required this.categories,
    this.selectedCategory = 'Semua',
    this.selectedDistance = 'Semua',
    this.minimumRating = 0,
    this.sortBy = 'Terdekat',
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late String selectedCategory;
  late String selectedDistance;
  late double minimumRating;
  late String sortBy;

  @override
  void initState() {
    super.initState();

    selectedCategory = widget.selectedCategory;
    selectedDistance = widget.selectedDistance;
    minimumRating = widget.minimumRating;
    sortBy = widget.sortBy;
  }

  void applyFilter() {
    Navigator.pop(context, {
      'category': selectedCategory,
      'distance': selectedDistance,
      'minimumRating': minimumRating,
      'sortBy': sortBy,
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories
        .where((category) => category.trim().isNotEmpty)
        .toSet()
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDistanceFilter(),
                    const SizedBox(height: 38),

                    _buildRatingFilter(),
                    const SizedBox(height: 38),

                    _buildCategoryFilter(categories),
                    const SizedBox(height: 38),

                    _buildSortFilter(),
                  ],
                ),
              ),
            ),

            _buildApplyButton(),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Container(
      height: 63,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.black,
            width: 3,
          ),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 24),

          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.close,
              color: brown,
              size: 27,
            ),
          ),

          const Expanded(
            child: Center(
              child: Text(
                'FILTER',
                style: TextStyle(
                  color: Color(0xFFB8753F),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 50),
        ],
      ),
    );
  }

  // JARAK

  Widget _buildDistanceFilter() {
    final distances = ['< 1km', '1–3km', '5km+'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('JARAK'),
        const SizedBox(height: 16),

        Row(
          children: distances.map((distance) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _selectionButton(
                  distance,
                  selectedDistance == distance,
                  () {
                    setState(() {
                      selectedDistance = distance;
                    });
                  },
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // RATING

  Widget _buildRatingFilter() {
    final ratings = [4.5, 4.0, 3.0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('RATING'),
        const SizedBox(height: 12),

        ...ratings.map((rating) {
          final selected = minimumRating == rating;

          return GestureDetector(
            onTap: () {
              setState(() {
                minimumRating = selected ? 0 : rating;
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Row(
                children: [
                  _customCheckbox(selected),
                  const SizedBox(width: 15),

                  Text(
                    '${rating.toStringAsFixed(1)}+ ☆',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // KATEGORI MAKANAN DARI DATABASE

  Widget _buildCategoryFilter(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('KATEGORI MAKANAN'),
        const SizedBox(height: 16),

        if (categories.isEmpty)
          const Text(
            'Belum ada kategori tersedia.',
            style: TextStyle(color: Colors.grey),
          ),

        ...categories.map((category) {
          final selected = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = selected ? 'Semua' : category;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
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
              child: Row(
                children: [
                  Container(
                    width: 47,
                    height: 47,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F3F3),
                      border: Border.all(color: Colors.black),
                    ),
                    child: const Icon(
                      Icons.restaurant,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Text(
                      category,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  _customCheckbox(selected),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // URUTKAN

  Widget _buildSortFilter() {
    final options = [
      'Terdekat',
      'Rating Tertinggi',
      'Harga Terendah',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('URUTKAN BERDASARKAN'),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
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
          child: Column(
            children: options.map((option) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    sortBy = option;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Icon(
                        sortBy == option
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: sortBy == option
                            ? orange
                            : Colors.black,
                        size: 25,
                      ),
                      const SizedBox(width: 14),
                      Text(
                        option,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // KOMPONEN

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: brown,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        decoration: TextDecoration.underline,
        decorationThickness: 1.5,
      ),
    );
  }

  Widget _customCheckbox(bool selected) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: selected ? orange : Colors.white,
        border: Border.all(
          color: Colors.black,
          width: 2,
        ),
      ),
      child: selected
          ? const Icon(
              Icons.check,
              color: Colors.white,
              size: 20,
            )
          : null,
    );
  }

  Widget _selectionButton(
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? orange : Colors.white,
          border: Border.all(
            color: Colors.black,
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(3, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  // TOMBOL TERAPKAN

  Widget _buildApplyButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: SizedBox(
        width: double.infinity,
        height: 72,
        child: ElevatedButton(
          onPressed: applyFilter,
          style: ElevatedButton.styleFrom(
            backgroundColor: orange,
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: BorderSide(
                color: Colors.black,
                width: 2,
              ),
            ),
            elevation: 0,
          ),
          child: const Text(
            'TERAPKAN FILTER',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
