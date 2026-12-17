import 'package:material_ui/material_ui.dart';

const Color settingsOrange = Color(0xFFF47B20);
const Color settingsBrown = Color(0xFFB8753F);
const Color settingsRed = Color(0xFFD32F2F);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'Indonesia';
  bool _notifEnabled = true;

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _chooseLanguage() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
        title: const Text(
          'Pilih Bahasa',
          style: TextStyle(fontWeight: FontWeight.bold, color: settingsBrown),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Indonesia'),
              trailing: _selectedLanguage == 'Indonesia'
                  ? const Icon(Icons.check, color: settingsOrange)
                  : null,
              onTap: () {
                setState(() => _selectedLanguage = 'Indonesia');
                Navigator.pop(context);
                _showSnack('Bahasa diubah ke Indonesia');
              },
            ),
            ListTile(
              title: const Text('English'),
              trailing: _selectedLanguage == 'English'
                  ? const Icon(Icons.check, color: settingsOrange)
                  : null,
              onTap: () {
                setState(() => _selectedLanguage = 'English');
                Navigator.pop(context);
                _showSnack('Language changed to English');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
        title: const Text(
          'Keluar Akun',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun Peekless Meals?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF666666)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnack('Anda telah keluar dari akun.');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: settingsRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // =================================
            // HEADER
            // =================================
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
                    icon: const Icon(Icons.arrow_back, color: settingsBrown),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Pengaturan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: settingsBrown,
                    ),
                  ),
                ],
              ),
            ),

            // =================================
            // DAFTAR MENU PENGATURAN
            // =================================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // AKUN & KEAMANAN
                    _buildSectionTitle('AKUN & KEAMANAN'),
                    _buildSettingTile(
                      icon: Icons.lock_outline,
                      title: 'Keamanan Akun',
                      onTap: () => _showSnack(
                        'Pengaturan keamanan akun dan verifikasi OTP.',
                      ),
                    ),
                    _buildSettingTile(
                      icon: Icons.language,
                      title: 'Bahasa',
                      subtitle: _selectedLanguage,
                      onTap: _chooseLanguage,
                    ),

                    const SizedBox(height: 12),

                    // PREFERENSI
                    _buildSectionTitle('PREFERENSI'),
                    _buildSettingTile(
                      icon: Icons.notifications_none,
                      title: 'Notifikasi',
                      onTap: () {
                        setState(() => _notifEnabled = !_notifEnabled);
                        _showSnack(
                          _notifEnabled
                              ? 'Notifikasi promo & pesanan diaktifkan.'
                              : 'Notifikasi dimatikan.',
                        );
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.visibility_outlined,
                      title: 'Privasi',
                      onTap: () => _showSnack(
                        'Kelola izin lokasi dan preferensi privasi akun.',
                      ),
                    ),

                    const SizedBox(height: 12),

                    // INFORMASI
                    _buildSectionTitle('INFORMASI'),
                    _buildSettingTile(
                      icon: Icons.info_outline,
                      title: 'Tentang Aplikasi',
                      subtitle: 'Versi 1.4.2',
                      onTap: () => _showSnack(
                        'Peekless Meals Customer App • Versi 1.4.2',
                      ),
                    ),

                    const SizedBox(height: 22),

                    // TOMBOL KELUAR AKUN
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton(
                        onPressed: _confirmLogout,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: settingsRed,
                          side: const BorderSide(
                            color: settingsRed,
                            width: 1.8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout, color: settingsRed, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Keluar Akun',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: settingsRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // FOOTER
                    const Center(
                      child: Text(
                        '© 2026 Peekless Meals',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF777777),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: Color(0xFF666666),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Icon(icon, color: settingsOrange, size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF666666),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF444444),
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
