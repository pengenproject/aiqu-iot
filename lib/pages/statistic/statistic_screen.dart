import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../scan/scan_screen.dart';
import '../education/education_screen.dart';

class StatisticScreen extends StatefulWidget {
  final String roomName;

  const StatisticScreen({
    super.key,
    this.roomName = 'Ruang Tamu',
  });

  @override
  State<StatisticScreen> createState() => _StatisticScreenState();
}

class _StatisticScreenState extends State<StatisticScreen> {
  StreamSubscription? _subscription;
  SensorData? _data;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _listenData();
  }

  void _listenData() {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    _subscription = FirebaseService.sensorStream().listen(
      (data) {
        if (mounted) {
          setState(() {
            _data = data;
            _isLoading = false;
          });
        }
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            _error = 'Gagal memuat data: $e';
            _isLoading = false;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  // ── Status tiap parameter ─────────────────────────────────
  String _statusSuhu(double v) {
    if (v < 10)  return 'Sangat Rendah';
    if (v < 18)  return 'Rendah';
    if (v < 28)  return 'Stabil';
    if (v < 35)  return 'Tinggi';
    return 'Sangat Tinggi';
  }

  String _statusKelembapan(double v) {
    if (v < 20)  return 'Sangat Rendah';
    if (v < 40)  return 'Rendah';
    if (v < 65)  return 'Stabil';
    if (v < 80)  return 'Tinggi';
    return 'Sangat Tinggi';
  }

  String _statusTekanan(double v) {
    if (v < 960)  return 'Sangat Rendah';
    if (v < 990)  return 'Rendah';
    if (v < 1030) return 'Stabil';
    if (v < 1060) return 'Tinggi';
    return 'Sangat Tinggi';
  }

  String _statusCo2(double v) {
    if (v < 400)  return 'Sangat Rendah';
    if (v < 600)  return 'Rendah';
    if (v < 1000) return 'Stabil';
    if (v < 1500) return 'Tinggi';
    return 'Sangat Tinggi';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  widget.roomName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ScanScreen())),
        child: const Icon(Icons.crop_free, color: Colors.white, size: 28),
      ),
      bottomNavigationBar: _buildBottomNav(context),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // ── Loading ─────────────────────────────────────────────
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text('Mengambil data sensor...',
                style: TextStyle(color: AppColors.textGrey)),
          ],
        ),
      );
    }

    // ── Error ───────────────────────────────────────────────
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 60, color: AppColors.textGrey),
            const SizedBox(height: 12),
            Text(_error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textGrey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _subscription?.cancel();
                _listenData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    // ── Data ────────────────────────────────────────────────
    final data = _data!;
    final sSuhu       = _statusSuhu(data.suhu);
    final sKelembapan = _statusKelembapan(data.kelembapan);
    final sTekanan    = _statusTekanan(data.tekanan);
    final sCo2        = _statusCo2(data.co2);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        children: [
          // Grid 2x2 gauge
          Row(
            children: [
              Expanded(
                child: _GaugeCard(
                  label: 'Suhu',
                  value: data.suhu,
                  min: -40, max: 80,
                  unit: '°C',
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _GaugeCard(
                  label: 'Kelembapan',
                  value: data.kelembapan,
                  min: 0, max: 100,
                  unit: '%',
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _GaugeCard(
                  label: 'Tekanan',
                  value: data.tekanan,
                  min: 900, max: 1100,
                  unit: 'hPa',
                  color: Colors.pinkAccent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _GaugeCard(
                  label: 'CO2',
                  value: data.co2,
                  min: 0, max: 2000,
                  unit: 'ppm',
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Hasil Analisa
          const Text('Hasil Analisa',
              style: TextStyle(fontSize: 15, color: AppColors.textGrey)),
          const Divider(height: 16),
          _AnalisaRow(label: 'Suhu',       status: sSuhu),
          _AnalisaRow(label: 'Kelembapan', status: sKelembapan),
          _AnalisaRow(label: 'Tekanan',    status: sTekanan),
          _AnalisaRow(label: 'CO2',        status: sCo2),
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
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, color: AppColors.textGrey, size: 24),
                  SizedBox(height: 2),
                  Text('History',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 48),
          InkWell(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EducationScreen())),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book, color: AppColors.textGrey, size: 24),
                  SizedBox(height: 2),
                  Text('Edukasi',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Gauge Card ────────────────────────────────────────────────
class _GaugeCard extends StatelessWidget {
  final String label;
  final double value;
  final double min, max;
  final String unit;
  final Color color;

  const _GaugeCard({
    required this.label, required this.value,
    required this.min,   required this.max,
    required this.unit,  required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final display = value == value.truncateToDouble()
        ? '${value.toInt()} $unit'
        : '${value.toStringAsFixed(1)} $unit';

    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity, height: 72,
          child: CustomPaint(
              painter: _GaugePainter(ratio: ratio, color: color)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(min.toInt().toString(),
                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              Text(max.toInt().toString(),
                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
            ],
          ),
        ),
        const Divider(height: 12),
        Text(display,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold,
                color: AppColors.textDark)),
      ],
    );
  }
}

// ── Gauge Painter ─────────────────────────────────────────────
class _GaugePainter extends CustomPainter {
  final double ratio;
  final Color color;
  const _GaugePainter({required this.ratio, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height - 4;
    final r  = size.width / 2 - 10;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);

    canvas.drawArc(rect, math.pi, math.pi, false,
        Paint()..color = Colors.grey.shade200
               ..style = PaintingStyle.stroke
               ..strokeWidth = 14
               ..strokeCap = StrokeCap.round);

    if (ratio > 0) {
      canvas.drawArc(rect, math.pi, math.pi * ratio, false,
          Paint()..color = color
                 ..style = PaintingStyle.stroke
                 ..strokeWidth = 14
                 ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.ratio != ratio || old.color != color;
}

// ── Analisa Row ───────────────────────────────────────────────
class _AnalisaRow extends StatelessWidget {
  final String label, status;
  const _AnalisaRow({required this.label, required this.status});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 15, color: AppColors.textDark)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.statusColor(status),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(status,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ),
        ],
      ),
    );
  }
}