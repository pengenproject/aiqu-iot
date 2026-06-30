import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../history/history_screen.dart';
import '../scan/scan_screen.dart';
import '../statistic/statistic_screen.dart';
import '../education/education_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ── Banner carousel ───────────────────────────────────────
  final PageController _bannerCtrl = PageController();
  int _bannerIndex = 0;

  final List<Color> _bannerColors = [
    const Color(0xFF4DC9F0),
    const Color(0xFFFF9A2E),
    const Color(0xFF42C200),
  ];

  @override
  void dispose() {
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ScanScreen())),
        child: const Icon(Icons.crop_free, color: Colors.white, size: 28),
      ),
      bottomNavigationBar: _buildBottomNav(context),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildWelcome()),
          SliverToBoxAdapter(child: _buildBanner()),
          SliverToBoxAdapter(child: _buildRecentCard(context)),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('AIQU',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              )),
          const SizedBox(width: 8),
          Text('Breath Easy, Life Healthy',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.85), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark)),
          SizedBox(height: 4),
          Text('Have you checked your air quality today?',
              style: TextStyle(fontSize: 14, color: AppColors.textGrey)),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: SizedBox(
        height: 170,
        child: Stack(
          children: [
            PageView.builder(
              controller: _bannerCtrl,
              onPageChanged: (i) => setState(() => _bannerIndex = i),
              itemCount: _bannerColors.length,
              itemBuilder: (_, i) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _bannerColors[i],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary, width: 4),
                  ),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/dashboard${i + 1}.jpeg',
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_bannerColors.length, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _bannerIndex == i ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _bannerIndex == i
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Recent Scanning — sekarang pakai StreamBuilder ────────
  Widget _buildRecentCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Card(
        elevation: 3,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: StreamBuilder<Map<String, dynamic>?>(
            stream: FirebaseService.latestHistoryStream(),
            builder: (context, snapshot) {
              print('🔍 connectionState: ${snapshot.connectionState}');
              print('🔍 hasData: ${snapshot.hasData}');
              print('🔍 data: ${snapshot.data}');
              if (snapshot.hasError) print('❌ error: ${snapshot.error}');
              // ── Loading ──────────────────────────────────
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary)),
                );
              }

              final item = snapshot.data;

              // ── Belum ada history sama sekali ───────────
              if (item == null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Recent Scanning',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum ada riwayat scan. Tekan tombol scan untuk mulai.',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 8),
                  ],
                );
              }

              // ── Ada data — tampilkan 4 sensor ────────────
              final lokasi     = item['lokasi'] ?? '-';
              final jam        = item['jam'] ?? '';
              final suhu       = (item['suhu'] ?? 0).toDouble();
              final kelembapan = (item['kelembapan'] ?? 0).toDouble();
              final tekanan    = (item['tekanan'] ?? 0).toDouble();
              final co2        = (item['co2'] ?? 0).toDouble();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Recent Scanning',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  Text(lokasi,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textGrey)),
                  const Divider(height: 20),

                  _SensorRow(
                    icon: Icons.thermostat,
                    label: 'Suhu',
                    time: jam,
                    value: '${suhu.toStringAsFixed(1)} °C',
                  ),
                  _SensorRow(
                    icon: Icons.water_drop,
                    label: 'Kelembapan',
                    time: jam,
                    value: '${kelembapan.toStringAsFixed(1)} %',
                  ),
                  _SensorRow(
                    icon: Icons.compress,
                    label: 'Tekanan',
                    time: jam,
                    value: '${tekanan.toStringAsFixed(1)} hPa',
                  ),
                  _SensorRow(
                    icon: Icons.air,
                    label: 'Carbon Dioksida',
                    time: jam,
                    value: '${co2.toStringAsFixed(0)} ppm',
                  ),

                  const Divider(height: 16),

                  // ── View More → StatisticScreen dengan data ini ──
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StatisticScreen(roomName: lokasi),
                      ),
                    ),
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Text('View More',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.textGrey)),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: Colors.white,
      elevation: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavItem(
            icon: Icons.history,
            label: 'History',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
          const SizedBox(width: 48),
          _NavItem(
            icon: Icons.menu_book,
            label: 'Edukasi',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EducationScreen())),
          ),
        ],
      ),
    );
  }
}

// ── Widget _SensorRow ─────────────────────────────────────────
class _SensorRow extends StatelessWidget {
  final IconData icon;
  final String label, time, value;
  const _SensorRow(
      {required this.icon,
      required this.label,
      required this.time,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark)),
                Text(time,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey)),
              ],
            ),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark)),
        ],
      ),
    );
  }
}

// ── Widget _NavItem ───────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _NavItem(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textGrey, size: 24),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textGrey)),
          ],
        ),
      ),
    );
  }
}