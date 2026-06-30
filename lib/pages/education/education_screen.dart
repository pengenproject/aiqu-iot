import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../scan/scan_screen.dart';

// ─────────────────────────────────────────────────────────────
// Model data level kualitas udara
// ─────────────────────────────────────────────────────────────
class _Level {
  final String label;
  final Color color;
  final String desc;
  const _Level(this.label, this.color, this.desc);
}

// ─────────────────────────────────────────────────────────────
// Data tiap tab edukasi
// ─────────────────────────────────────────────────────────────
const _suhuLevels = [
  _Level('Sangat Rendah', Color(0xFF46DEff),
      'Suhu sangat rendah dapat menyebabkan ketidaknyamanan, kedinginan, menggigil, meriang, bahkan risiko hipotermia. Pastikan untuk mengenakan pakaian tebal atau selimut untuk menjaga suhu tubuh anda tetap hangat.'),
  _Level('Rendah', Color(0xFF0085FF),
      'Suhu rendah dapat menyebabkan kedinginan bagi sebagian orang, terutama jika anda tidak menggunakan pakaian yang cukup tebal dan hangat. Gunakan pakaian yang sesuai dan gunakan pemanas tambahan jika diperlukan.'),
  _Level('Stabil', Color(0xFF42C200),
      'Suhu di ruangan berada dalam kisaran yang nyaman bagi kebanyakan orang. Ini mendukung kenyamanan dan produktivitas. Anda dapat melakukan penyesuaian berdasarkan preferensi untuk kenyamanan suhu yang optimal.'),
  _Level('Tinggi', Color(0xFFFF5C00),
      'Suhu di ruangan meningkat, melewati batas kenyamanan. Ini dapat menyebabkan kelelahan dan penurunan konsentrasi. Gunakan pakaian ringan, hindari aktivitas fisik berat, dan pastikan sirkulasi udara yang baik.'),
  _Level('Sangat Tinggi', Color(0xFFFF0000),
      'Suhu di ruangan sangat tinggi dapat menyebabkan dehidrasi, kelelahan, dan bahkan risiko kepanasan. Segera cari tempat yang lebih sejuk, minumlah air yang cukup, dan hindari paparan terus menerus terhadap suhu tinggi.'),
];

const _kelembapanLevels = [
  _Level('Sangat Rendah', Color(0xFF46DEff),
      'Kelembapan di ruangan sangat rendah dapat menyebabkan kulit kering, gangguan pernapasan, dan iritasi mata. Gunakan pelembap atau air penguap untuk meningkatkan kelembapan. Minum air yang cukup untuk mencegah dehidrasi.'),
  _Level('Rendah', Color(0xFF0085FF),
      'Kelembapan di ruangan rendah dapat menyebabkan ketidaknyamanan dan iritasi bagi beberapa orang, terutama mereka yang memiliki masalah pernapasan. Pertimbangkan penggunaan pelembap udara dan pastikan untuk tetap terhidrasi.'),
  _Level('Stabil', Color(0xFF42C200),
      'Kelembapan di ruangan berada dalam kisaran yang nyaman. Ini mendukung kesehatan dan kenyamanan. Pertahankan kelembapan dalam kisaran yang nyaman dan minumlah air yang cukup.'),
  _Level('Tinggi', Color(0xFFFF5C00),
      'Kelembapan di ruangan tinggi dapat menyebabkan rasa lengket, berkeringat berlebihan, dan pertumbuhan jamur. Pastikan ventilasi yang baik, hindari aktivitas fisik berlebihan, dan pertimbangkan penggunaan pengering udara atau AC.'),
  _Level('Sangat Tinggi', Color(0xFFFF0000),
      'Kelembapan di ruangan sangat tinggi dapat menyebabkan pertumbuhan jamur, kerusakan pada bahan bangunan, dan masalah kesehatan asma dan alergi. Pastikan ventilasi yang optimal, kurangi kegiatan yang dapat meningkatkan kelembapan.'),
];

const _tekananLevels = [
  _Level('Sangat Rendah', Color(0xFF46DEff),
      'Tekanan di ruangan sangat rendah mungkin terjadi pada ketinggian yang sangat tinggi atau dalam situasi darurat seperti kebocoran gas. Pastikan ventilasi yang baik dan hindari melakukan aktivitas fisik berlebihan.'),
  _Level('Rendah', Color(0xFF0085FF),
      'Tekanan di ruangan rendah mungkin tidak terlalu berpengaruh pada kenyamanan, tetapi dapat mempengaruhi kinerja peralatan dan kenyamanan pernapasan. Pastikan ventilasi yang baik dan hindari aktivitas fisik berlebihan.'),
  _Level('Stabil', Color(0xFF42C200),
      'Tekanan di ruangan berada dalam kisaran yang normal. Ini mendukung kesehatan dan kenyamanan. Pertahankan sirkulasi udara yang baik dan pastikan ventilasi tetap berfungsi dengan baik.'),
  _Level('Tinggi', Color(0xFFFF5C00),
      'Tekanan di ruangan tinggi dapat menyebabkan ketidaknyamanan, sakit kepala, dan tekanan telinga. Pastikan ventilasi yang baik, hindari aktivitas fisik berat, dan periksa apakah ada masalah dengan sistem ventilasi.'),
  _Level('Sangat Tinggi', Color(0xFFFF0000),
      'Tekanan di ruangan sangat tinggi dapat menyebabkan ketidaknyamanan, sakit kepala, hingga kerusakan pada struktur bangunan. Segera cari tempat dengan tekanan udara yang normal dan hindari kegiatan fisik yang berlebihan.'),
];

const _co2Levels = [
  _Level('Sangat Rendah', Color(0xFF46DEff),
      'Konsentrasi CO2 di ruangan sangat rendah menunjukkan sirkulasi udara yang baik dan lingkungan yang sehat. Tidak diperlukan tindakan khusus. Ini menunjukkan sirkulasi udara yang baik dan kualitas udara yang sehat.'),
  _Level('Rendah', Color(0xFF0085FF),
      'Konsentrasi CO2 di ruangan rendah juga menunjukkan kualitas udara yang baik. Pastikan ventilasi yang cukup, buka jendela atau pintu, dan pertimbangkan penggunaan purifier udara jika diperlukan.'),
  _Level('Stabil', Color(0xFF42C200),
      'Konsentrasi CO2 di ruangan berada dalam kisaran yang normal. Ini menunjukkan sirkulasi udara yang cukup dan lingkungan yang sehat. Pastikan ventilasi yang baik dan lakukan pemeriksaan berkala untuk memastikan kualitas udara tetap baik.'),
  _Level('Tinggi', Color(0xFFFF5C00),
      'Konsentrasi CO2 di ruangan tinggi menunjukkan kurangnya ventilasi dan mungkin mengindikasikan penumpukan polutan lain dalam udara. Tingkatkan ventilasi, buka jendela atau pintu, dan hindari kegiatan yang meningkatkan emisi CO2.'),
  _Level('Sangat Tinggi', Color(0xFFFF0000),
      'Konsentrasi CO2 di ruangan sangat tinggi dapat menyebabkan gejala sakit kepala, kelelahan, dan kesulitan berkonsentrasi. Segera cari tempat dengan kualitas udara yang lebih baik, tingkatkan ventilasi, dan identifikasi serta kurangi sumber emisi CO2.'),
];

// ─────────────────────────────────────────────────────────────
// EducationScreen — main widget dengan TabBar
// ─────────────────────────────────────────────────────────────
class EducationScreen extends StatefulWidget {
  final int initialTab;
  const EducationScreen({super.key, this.initialTab = 0});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  final _tabs = const ['Suhu', 'Kelembapan', 'Tekanan', 'CO2'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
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
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DashboardScreen()),
                  ),
                ),
                const Text(
                  'Education',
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ScanScreen())),
        child: const Icon(Icons.crop_free, color: Colors.white, size: 28),
      ),

      // ── Bottom Nav ───────────────────────────────────────────
      bottomNavigationBar: _buildBottomNav(context),

      // ── Body ─────────────────────────────────────────────────
      body: Column(
        children: [
          // Tab bar
          TabBar(
            controller: _tabCtrl,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textGrey,
            indicatorColor: AppColors.primary,
            indicatorWeight: 2.5,
            labelStyle: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelStyle: const TextStyle(fontSize: 13),
            tabs: _tabs.map((t) => Tab(text: t)).toList(),
          ),

          // Konten tab
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _LevelList(levels: _suhuLevels),
                _LevelList(levels: _kelembapanLevels),
                _LevelList(levels: _tekananLevels),
                _LevelList(levels: _co2Levels),
              ],
            ),
          ),
        ],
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
          InkWell(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const HistoryScreen())),
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, color: AppColors.textGrey, size: 24),
                  SizedBox(height: 2),
                  Text('History',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 48),
          // Edukasi — aktif (biru)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book, color: AppColors.primary, size: 24),
                SizedBox(height: 2),
                Text('Edukasi',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Widget daftar level kualitas udara
// ─────────────────────────────────────────────────────────────
class _LevelList extends StatelessWidget {
  final List<_Level> levels;
  const _LevelList({required this.levels});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE6E6E6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: levels.map((l) => _LevelItem(level: l)).toList(),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Widget satu item level
// ─────────────────────────────────────────────────────────────
class _LevelItem extends StatelessWidget {
  final _Level level;
  const _LevelItem({required this.level});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge label berwarna
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: level.color,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              level.label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Deskripsi
          Text(
            level.desc,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textDark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          const Divider(),
        ],
      ),
    );
  }
}