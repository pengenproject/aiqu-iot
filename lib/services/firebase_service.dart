import 'package:firebase_database/firebase_database.dart';

// ─────────────────────────────────────────────────────────────
// Model data sensor dari Firebase
// ─────────────────────────────────────────────────────────────
class SensorData {
  final double suhu;
  final double kelembapan;
  final double tekanan;
  final double co2;
  final String lokasi;
  final int timestamp;

  const SensorData({
    required this.suhu,
    required this.kelembapan,
    required this.tekanan,
    required this.co2,
    required this.lokasi,
    required this.timestamp,
  });

  factory SensorData.fromMap(Map<dynamic, dynamic> data) {
    return SensorData(
      suhu:       (data['suhu']       ?? 0).toDouble(),
      kelembapan: (data['kelembapan'] ?? 0).toDouble(),
      tekanan:    (data['tekanan']    ?? 0).toDouble(),
      co2:        (data['co2']        ?? 0).toDouble(),
      lokasi:     (data['lokasi']     ?? '').toString(),
      timestamp:  (data['timestamp']  ?? 0).toInt(),
    );
  }

  factory SensorData.fromSnapshot(DataSnapshot snapshot) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return SensorData.fromMap(data);
  }

  factory SensorData.empty() => const SensorData(
    suhu: 0, kelembapan: 0, tekanan: 0,
    co2: 0, lokasi: '', timestamp: 0,
  );
}

// ─────────────────────────────────────────────────────────────
// FirebaseService
// ─────────────────────────────────────────────────────────────
class FirebaseService {
  FirebaseService._();

  static final _db = FirebaseDatabase.instance;

  static const _sensorPath  = 'sensor';
  static const _historyPath = 'history';

  // ── Stream realtime sensor (live, untuk ScanScreen) ───────
  static Stream<SensorData> sensorStream() {
    return _db
        .ref(_sensorPath)
        .onValue
        .map((event) {
          if (event.snapshot.value == null) return SensorData.empty();
          return SensorData.fromSnapshot(event.snapshot);
        });
  }

  // ── Ambil data sensor sekali ──────────────────────────────
  static Future<SensorData> getSensorOnce() async {
    final snapshot = await _db.ref(_sensorPath).get();
    if (!snapshot.exists || snapshot.value == null) {
      return SensorData.empty();
    }
    return SensorData.fromSnapshot(snapshot);
  }

  // ── Simpan history ke Firebase ────────────────────────────
  static Future<String> saveHistory({
    required String lokasi,
    required SensorData data,
  }) async {
    final now = DateTime.now();
    final ref = _db.ref(_historyPath).push();
    final key = ref.key!;

    await ref.set({
      'lokasi':     lokasi,
      'suhu':       data.suhu,
      'kelembapan': data.kelembapan,
      'tekanan':    data.tekanan,
      'co2':        data.co2,
      'jam':        '${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')}',
      'tanggal':    '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
      'timestamp':  now.millisecondsSinceEpoch,
    });

    return key;
  }

  // ── Ambil semua history (terbaru di atas) ─────────────────
  static Future<List<Map<String, dynamic>>> getHistory() async {
    final snapshot = await _db.ref(_historyPath).get();

    if (!snapshot.exists || snapshot.value == null) return [];

    final raw = Map<String, dynamic>.from(snapshot.value as Map);
    final list = raw.entries.map((e) {
      final item = Map<String, dynamic>.from(e.value as Map);
      item['id'] = e.key;
      return item;
    }).toList();

    list.sort((a, b) =>
        ((b['timestamp'] ?? 0) as int).compareTo((a['timestamp'] ?? 0) as int));

    return list;
  }

  // ── Ambil 1 history paling terakhir (untuk Dashboard) ─────
  /// Versi disederhanakan: ambil SEMUA history, sort manual di Dart.
  /// Lebih lambat dari orderByChild, tapi tidak butuh index Firebase
  /// dan tidak gagal kalau ada data lama tanpa field timestamp.
  static Stream<Map<String, dynamic>?> latestHistoryStream() {
    return _db.ref(_historyPath).onValue.map((event) {
      print('🔥 latestHistoryStream - snapshot.exists: ${event.snapshot.exists}');
      print('🔥 latestHistoryStream - snapshot.value: ${event.snapshot.value}');

      if (!event.snapshot.exists || event.snapshot.value == null) {
        return null;
      }

      final rawValue = event.snapshot.value;
      if (rawValue is! Map) {
        print('🔥 latestHistoryStream - bukan Map, tipe: ${rawValue.runtimeType}');
        return null;
      }

      final raw = Map<String, dynamic>.from(rawValue);
      if (raw.isEmpty) return null;

      // Convert semua entry, urutkan berdasarkan timestamp (manual)
      final entries = raw.entries.map((e) {
        final item = Map<String, dynamic>.from(e.value as Map);
        item['id'] = e.key;
        return item;
      }).toList();

      entries.sort((a, b) =>
          ((b['timestamp'] ?? 0) as int).compareTo((a['timestamp'] ?? 0) as int));

      print('🔥 latestHistoryStream - hasil terbaru: ${entries.first}');
      return entries.first;
    });
  }

  // Kirim perintah scan ke IoT
  static Future<void> sendScanCommand({required String lokasi}) async {
    await _db.ref('command').set({
      'scan':   true,
      'lokasi': lokasi,
      'status': 'waiting',
    });
  }

  // Stream status scan dari IoT tes
  static Stream<String> scanStatusStream() {
    return _db
        .ref('command/status')
        .onValue
        .map((event) => event.snapshot.value?.toString() ?? 'idle');
  }

}