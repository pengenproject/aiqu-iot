import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../services/firebase_service.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../statistic/statistic_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final Map<String, bool?> _status = {
    'Temperature': null,
    'Humidity':    null,
    'Pressure':    null,
    'CO2':         null,
  };

  final Map<String, IconData> _icons = {
    'Temperature': Icons.thermostat,
    'Humidity':    Icons.water_drop,
    'Pressure':    Icons.compress,
    'CO2':         Icons.air,
  };

  bool _isScanning = false;
  bool _isDone     = false;
  String _roomName = '';
  SensorData? _scannedData; // data sensor hasil scan

  // ── Popup input nama ruangan ──────────────────────────────
  Future<void> _showRoomDialog() async {
    if (_isScanning || _isDone) return;

    final TextEditingController ctrl = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Nama Ruangan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'Contoh: Ruang Tamu',
            hintStyle: const TextStyle(color: AppColors.textGrey),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(ctx, name);
            },
            child: const Text('Mulai Scan'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() => _roomName = result);
      await _startScan();
    }
  }

  // ── Proses scan ───────────────────────────────────────────
  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      for (final key in _status.keys) {
        _status[key] = false;
      }
    });

    // Ambil data sensor LIVE dari Firebase /sensor
    SensorData liveData;
    try {
      liveData = await FirebaseService.getSensorOnce();
    } catch (e) {
      liveData = SensorData.empty();
    }

    // Animasi loading tiap sensor (UI saja, datanya sudah didapat di atas)
    const delays = [1200, 2000, 2800, 3600];
    final keys = _status.keys.toList();
    for (var i = 0; i < keys.length; i++) {
      await Future.delayed(Duration(milliseconds: delays[i]));
      if (!mounted) return;
      setState(() => _status[keys[i]] = true);
    }

    _scannedData = liveData;

    // Simpan ke Firebase /history
    try {
      await FirebaseService.saveHistory(
        lokasi: _roomName,
        data: liveData,
      );
    } catch (e) {
      debugPrint('Gagal simpan history: $e');
    }

    if (mounted) {
      setState(() {
        _isScanning = false;
        _isDone     = true;
      });
    }
  }

  void _reset() {
    setState(() {
      _isScanning  = false;
      _isDone      = false;
      _roomName    = '';
      _scannedData = null;
      for (final key in _status.keys) {
        _status[key] = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 80, 20, 24),
              child: Column(
                children: [
                  if (_roomName.isNotEmpty) ...[
                    Text(
                      _roomName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  ..._status.keys.map((name) => _buildSensorRow(name)),

                  const SizedBox(height: 16),

                  if (_isDone)
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              StatisticScreen(roomName: _roomName),
                        ),
                      ),
                      child: const Text(
                        'View More',
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 15,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 200,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 8, left: 4,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 26),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DashboardScreen()),
                  ),
                ),
              ),
              const Positioned(
                top: 16, left: 0, right: 0,
                child: Center(
                  child: Text(
                    'Scanning',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8, right: 4,
                child: IconButton(
                  icon: const Icon(Icons.history,
                      color: Colors.white, size: 26),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HistoryScreen()),
                  ),
                ),
              ),
              Positioned(
                bottom: -52, left: 0, right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _isDone ? _reset : _showRoomDialog,
                    child: _buildPowerButton(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPowerButton() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 136,
          height: 136,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withOpacity(0.3),
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
        Container(
          width: 100,
          height: 100,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Icon(
            _isDone ? Icons.refresh : Icons.power_settings_new,
            color: AppColors.primary,
            size: 44,
          ),
        ),
      ],
    );
  }

  Widget _buildSensorRow(String name) {
    final status   = _status[name];
    final iconData = _icons[name]!;

    Widget trailing;
    if (status == null) {
      trailing = const SizedBox(width: 28);
    } else if (status == false) {
      trailing = SizedBox(
        width: 28, height: 28,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor:
              AlwaysStoppedAnimation<Color>(Colors.green.shade300),
        ),
      );
    } else {
      trailing = const Icon(Icons.check,
          color: Color(0xFF2979FF), size: 28);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(iconData, color: AppColors.textDark, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(name,
                style: const TextStyle(
                    fontSize: 17, color: AppColors.textDark)),
          ),
          trailing,
        ],
      ),
    );
  }
}