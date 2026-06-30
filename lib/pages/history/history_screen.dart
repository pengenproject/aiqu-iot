import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../dashboard/dashboard_screen.dart';
import '../scan/scan_screen.dart';
import '../statistic/statistic_screen.dart';
import '../education/education_screen.dart';

// ─────────────────────────────────────────────────────────────
// HistoryScreen — sekarang baca langsung dari Firebase
// ─────────────────────────────────────────────────────────────
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Map<String, dynamic>>> _futureHistory;

  @override
  void initState() {
    super.initState();
    _futureHistory = FirebaseService.getHistory();
  }

  Future<void> _refresh() async {
    setState(() {
      _futureHistory = FirebaseService.getHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ── AppBar ──────────────────────────────────────────────
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 10),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          child: AppBar(
            backgroundColor: AppColors.primary,
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DashboardScreen()),
                  ),
                ),
                const Text(
                  'History',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // ── FAB ─────────────────────────────────────────────────
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ScanScreen())),
        child: const Icon(Icons.crop_free,
            color: Colors.white, size: 28),
      ),

      // ── Bottom Nav ───────────────────────────────────────────
      bottomNavigationBar: _buildBottomNav(context),

      // ── Body ─────────────────────────────────────────────────
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _futureHistory,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                    color: AppColors.primary),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Gagal memuat: ${snapshot.error}',
                    style:
                        const TextStyle(color: AppColors.textGrey)),
              );
            }

            final items = snapshot.data ?? [];

            if (items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text('Belum ada history scan',
                        style: TextStyle(
                            color: AppColors.textGrey)),
                  ),
                ],
              );
            }

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(
                  height: 1, indent: 20, endIndent: 20),
              itemBuilder: (_, i) {
                final item = items[i];
                final room = item['lokasi'] ?? '-';
                final time = item['jam'] ?? '';
                final date = item['tanggal'] ?? '';

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 4),
                  title: Text(
                    room,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDark,
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(time,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          )),
                      Text(date,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          )),
                    ],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StatisticScreen(roomName: room),
                    ),
                  ),
                );
              },
            );
          },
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
          const Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history,
                    color: AppColors.primary, size: 24),
                SizedBox(height: 2),
                Text('History',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(width: 48),
          InkWell(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(
                    builder: (_) => const EducationScreen())),
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: 20, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book,
                      color: AppColors.textGrey, size: 24),
                  SizedBox(height: 2),
                  Text('Edukasi',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}