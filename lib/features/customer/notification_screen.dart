
import 'package:material_ui/material_ui.dart';

const Color orange = Color(0xFFF47B20);
const Color brown = Color(0xFF96500E);

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int selectedTab = 0;

  final List<String> tabs = [
    'Semua',
    'Pesanan',
    'Promo',
    'Aktivitas',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),
            Expanded(
              child: _buildEmptyContent(),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.black,
            width: 5,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back,
              color: brown,
              size: 25,
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Notifikasi',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB8753F),
            ),
          ),
        ],
      ),
    );
  }

  // TAB KATEGORI NOTIFIKASI
  Widget _buildTabs() {
    return SizedBox(
      height: 65,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 12,
        ),
        child: Row(
          children: List.generate(tabs.length, (index) {
            final selected = selectedTab == index;

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedTab = index;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? orange : Colors.white,
                  border: Border.all(
                    color: Colors.black,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: selected
                      ? const [
                          BoxShadow(
                            color: Colors.black,
                            offset: Offset(2, 3),
                            blurRadius: 0,
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    fontSize: 13,
                    color: selected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // KONTEN KOSONG
  Widget _buildEmptyContent() {
    return const Center(
      child: SizedBox.shrink(),
    );
  }

  // FOOTER
  Widget _buildFooter() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 30, top: 12),
      child: Text(
        '© Peekless Meals 2026',
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey,
        ),
      ),
    );
  }
}
