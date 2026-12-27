import 'package:material_ui/material_ui.dart';

import 'register_screen.dart';
import 'login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  static const Color orange = Color(0xFFF58220);
  static const Color brown = Color(0xFF67320F);
  static const Color green = Color(0xFF9CF078);
  static const Color cream = Color(0xFFFFFCF8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // LOGO
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 38,
                  height: 38,
                  fit: BoxFit.contain,
                ),
              ),

              // HERO IMAGE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Image.asset(
                          'assets/images/hero.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),

                    Positioned(
                      right: -8,
                      top: -12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: green,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: Color(0xFF376D27),
                              size: 14,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'PILIHAN TERBAIK',
                              style: TextStyle(
                                color: Color(0xFF376D27),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // TITLE AND DESCRIPTION
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      'PeekLess Meals',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: brown,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Makan enak gak perlu mahal dan gak '
                      'perlu bingung. Rasakan sensasi kejutan '
                      'setiap harinya!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.55,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 27),

              // LOGIN BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: brown,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: orange,
                          side: const BorderSide(color: orange, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Daftar Akun',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 80),

              // BENEFIT CARDS
              _buildBenefitCard(
                icon: Icons.payments_outlined,
                title: 'HEMAT',
                description:
                    'Harga spesial khusus buat kantong '
                    'mahasiswa. Makan kenyang, dompet '
                    'tetap tenang.',
                iconColor: const Color(0xFFFFD9B5),
                iconForeground: const Color(0xFF9A4D12),
              ),

              _buildBenefitCard(
                icon: Icons.restaurant,
                title: 'ENAK',
                description:
                    'Kualitas rasa terjamin dari mitra '
                    'pilihan. Tidak ada kompromi untuk '
                    'lidahmu.',
                iconColor: green,
                iconForeground: const Color(0xFF315D22),
              ),

              _buildBenefitCard(
                icon: Icons.auto_awesome,
                title: 'SURPRISE',
                description:
                    'Sensasi menebak menu hari ini bikin '
                    'waktu makan jadi momen yang paling '
                    'ditunggu.',
                iconColor: const Color(0xFFFFE3A5),
                iconForeground: const Color(0xFF96600A),
              ),

              const SizedBox(height: 55),

              // BOTTOM SECTION
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 28, 18, 24),
                decoration: const BoxDecoration(
                  color: Color(0xFFECEBED),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Siap Mulai Petualangan\nRasa?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Bergabunglah dengan ribuan mahasiswa '
                      'lainnya yang sudah beralih ke PeekLess Meals.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Color(0xFF666666),
                      ),
                    ),

                    const SizedBox(height: 25),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        'assets/images/students.png',
                        width: double.infinity,
                        height: 165,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(height: 35),

                    const Icon(
                      Icons.receipt_long,
                      color: Colors.white,
                      size: 27,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      '© 2026 PeekLess Meals.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF555555)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // BENEFIT CARD WIDGET
  Widget _buildBenefitCard({
    required IconData icon,
    required String title,
    required String description,
    required Color iconColor,
    required Color iconForeground,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(17, 0, 17, 18),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: iconColor,
            child: Icon(icon, color: iconForeground, size: 29),
          ),

          const SizedBox(height: 17),

          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }
}
