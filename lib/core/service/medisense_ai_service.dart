import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/alert.dart';
import '../models/device.dart';
import '../models/measurement.dart';

/// Wraps Firebase AI Logic (Gemini) for contextual health insights in MediSense.
class MediSenseAiService {
  MediSenseAiService({Future<String> Function(String prompt)? generateText})
    : generateTextOverride = generateText;

  static const String _systemPrompt =
      'Kamu adalah Asisten Kesehatan MediSense yang membantu pengguna '
      'memahami data tanda vital dari sensor IoT (detak jantung/BPM, saturasi '
      'oksigen/SpO2, suhu tubuh, dan peringatan kesehatan). '
      'Jawablah dalam bahasa Indonesia yang ringkas, jelas, ramah, dan '
      'empatik. Jangan pernah membuat diagnosis medis pasti atau meresepkan '
      'obat. Selalu akhiri jawaban dengan pengingat singkat bahwa informasi '
      'ini bersifat edukatif dan bukan pengganti konsultasi dokter.';

  final Future<String> Function(String prompt)? generateTextOverride;

  GenerativeModel _createModel() {
    return FirebaseAI.googleAI().generativeModel(
      model: 'gemini-4-hydrogen',
      systemInstruction: Content.system(_systemPrompt),
    );
  }

  Future<String> _runPrompt(String prompt) async {
    final Future<String> Function(String prompt)? override =
        generateTextOverride;
    if (override != null) {
      return override(prompt);
    }
    if (Firebase.apps.isEmpty) {
      throw StateError('Layanan AI belum aktif.');
    }
    final GenerateContentResponse response = await _createModel()
        .generateContent(<Content>[Content.text(prompt)]);
    final String text = response.text?.trim() ?? '';
    if (text.isEmpty) {
      throw StateError('AI tidak mengembalikan respons.');
    }
    return text;
  }

  Future<String> summarizeVitals({
    Measurement? latest,
    List<SeriesPoint> series = const <SeriesPoint>[],
    int unreadAlerts = 0,
  }) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('Buat ringkasan singkat kondisi tanda vital pengguna saat ini:')
      ..writeln('- Detak jantung terbaru: ${latest?.heartRate ?? '--'} BPM')
      ..writeln('- Saturasi oksigen (SpO2): ${latest?.spo2 ?? '--'}%')
      ..writeln(
        '- Suhu tubuh: ${latest?.temperature?.toStringAsFixed(1) ?? '--'} °C',
      )
      ..writeln('- Kualitas sinyal: ${latest?.signalQuality.label ?? '--'}')
      ..writeln('- Peringatan belum dibaca: $unreadAlerts');

    if (series.isNotEmpty) {
      final List<double> hrs = series
          .map((SeriesPoint p) => p.heartRate)
          .whereType<double>()
          .toList();
      if (hrs.isNotEmpty) {
        final double avg =
            hrs.reduce((double a, double b) => a + b) / hrs.length;
        buffer.writeln(
          '- Rata-rata detak jantung pada rentang grafik: ${avg.toStringAsFixed(0)} BPM (${hrs.length} titik data)',
        );
      }
    }

    buffer.writeln('Berikan ringkasan dalam 2-3 poin singkat.');
    return _runPrompt(buffer.toString());
  }

  Future<String> explainAlert(AlertModel alert) {
    final String prompt =
        'Jelaskan peringatan kesehatan berikut dengan bahasa yang mudah dipahami:\n'
        '- Parameter: ${alert.parameter.label}\n'
        '- Pesan: ${alert.message}\n'
        '- Nilai terukur: ${alert.value ?? '--'}\n'
        '- Arah: ${alert.direction?.label ?? '--'}\n'
        'Sertakan kemungkinan penyebab umum non-darurat dan langkah awal yang aman.';
    return _runPrompt(prompt);
  }

  Future<String> askAssistant({
    required String question,
    Measurement? latest,
    Device? device,
    int unreadAlerts = 0,
  }) {
    final String prompt =
        'Konteks pengguna MediSense saat ini:\n'
        '- Perangkat: ${device?.name ?? 'Belum dipilih'} (${device?.status.label ?? 'Offline'})\n'
        '- Detak jantung: ${latest?.heartRate ?? '--'} BPM\n'
        '- SpO2: ${latest?.spo2 ?? '--'}%\n'
        '- Suhu: ${latest?.temperature?.toStringAsFixed(1) ?? '--'} °C\n'
        '- Peringatan belum dibaca: $unreadAlerts\n\n'
        'Pertanyaan pengguna: $question';
    return _runPrompt(prompt);
  }

  /// Generates a 1-tap structured trend analysis for the telemetry chart.
  Future<String> analyzeTelemetryTrend({
    required List<SeriesPoint> series,
    Measurement? latest,
    String rangeLabel = '24 jam terakhir',
  }) {
    final List<double> hrs = series
        .map((SeriesPoint p) => p.heartRate)
        .whereType<double>()
        .toList();
    final List<double> spo2s = series
        .map((SeriesPoint p) => p.spo2)
        .whereType<double>()
        .toList();
    final List<double> temps = series
        .map((SeriesPoint p) => p.temperature)
        .whereType<double>()
        .toList();

    final StringBuffer buffer = StringBuffer()
      ..writeln('Analisis tren grafik telemetri ($rangeLabel):')
      ..writeln('- Jumlah titik data: ${series.length}')
      ..writeln('- Detak jantung terbaru: ${latest?.heartRate ?? '--'} BPM');

    if (hrs.isNotEmpty) {
      final double minHr = hrs.reduce((double a, double b) => a < b ? a : b);
      final double maxHr = hrs.reduce((double a, double b) => a > b ? a : b);
      final double avgHr =
          hrs.reduce((double a, double b) => a + b) / hrs.length;
      buffer.writeln(
        '- HR min/rata-rata/maks: ${minHr.toStringAsFixed(0)}/${avgHr.toStringAsFixed(0)}/${maxHr.toStringAsFixed(0)} BPM',
      );
    }
    if (spo2s.isNotEmpty) {
      final double minSpo2 = spo2s.reduce(
        (double a, double b) => a < b ? a : b,
      );
      final double avgSpo2 =
          spo2s.reduce((double a, double b) => a + b) / spo2s.length;
      buffer.writeln(
        '- SpO2 min/rata-rata: ${minSpo2.toStringAsFixed(0)}/${avgSpo2.toStringAsFixed(0)}%',
      );
    }
    if (temps.isNotEmpty) {
      final double avgTemp =
          temps.reduce((double a, double b) => a + b) / temps.length;
      buffer.writeln('- Suhu rata-rata: ${avgTemp.toStringAsFixed(1)} °C');
    }

    buffer.writeln(
      'Berikan analisis tren terstruktur dalam 3 poin singkat: '
      '(1) Pola utama, (2) Variabilitas/anomali, (3) Saran praktis.',
    );
    return _runPrompt(buffer.toString());
  }

  /// Generates a clinical-style consultation summary ready to share with a doctor.
  Future<String> generateDoctorReport({
    Measurement? latest,
    List<SeriesPoint> series = const <SeriesPoint>[],
    List<AlertModel> alerts = const <AlertModel>[],
    Device? device,
  }) {
    final List<double> hrs = series
        .map((SeriesPoint p) => p.heartRate)
        .whereType<double>()
        .toList();
    final String avgHrText = hrs.isNotEmpty
        ? '${(hrs.reduce((double a, double b) => a + b) / hrs.length).toStringAsFixed(0)} BPM'
        : '--';
    final int unreadCount = alerts
        .where((AlertModel a) => a.readAt == null)
        .length;

    final StringBuffer buffer = StringBuffer()
      ..writeln(
        'Buat ringkasan laporan kesehatan terstruktur untuk dibawa konsultasi ke dokter:',
      )
      ..writeln(
        '- Perangkat: ${device?.name ?? 'Sensor MediSense'} (${device?.status.label ?? 'Aktif'})',
      )
      ..writeln(
        '- Vital terbaru: HR ${latest?.heartRate ?? '--'} BPM, SpO2 ${latest?.spo2 ?? '--'}%, Suhu ${latest?.temperature?.toStringAsFixed(1) ?? '--'} °C',
      )
      ..writeln(
        '- Rata-rata HR pada riwayat (${series.length} titik): $avgHrText',
      )
      ..writeln(
        '- Total peringatan: ${alerts.length} ($unreadCount belum dibaca)',
      );

    if (alerts.isNotEmpty) {
      buffer.writeln(
        '- Contoh peringatan terbaru: ${alerts.first.parameter.label} - ${alerts.first.message}',
      );
    }

    buffer.writeln(
      'Formatkan dengan bagian singkat: Ringkasan Kondisi, Data Vital Utama, Catatan Peringatan, dan Poin Diskusi untuk Dokter.',
    );
    return _runPrompt(buffer.toString());
  }

  /// Proactively checks subtle vital trends and returns an AI early-warning note.
  Future<String> detectEarlyWarnings({
    Measurement? latest,
    List<SeriesPoint> series = const <SeriesPoint>[],
    List<AlertModel> alerts = const <AlertModel>[],
  }) {
    final List<double> hrs = series
        .map((SeriesPoint p) => p.heartRate)
        .whereType<double>()
        .toList();
    String trendHint = 'stabil';
    if (hrs.length >= 4) {
      final int mid = hrs.length ~/ 2;
      final double firstHalf =
          hrs.sublist(0, mid).reduce((double a, double b) => a + b) / mid;
      final double secondHalf =
          hrs.sublist(mid).reduce((double a, double b) => a + b) /
          (hrs.length - mid);
      if (secondHalf - firstHalf >= 6) {
        trendHint =
            'cenderung naik (+${(secondHalf - firstHalf).toStringAsFixed(0)} BPM)';
      } else if (firstHalf - secondHalf >= 6) {
        trendHint =
            'cenderung turun (-${(firstHalf - secondHalf).toStringAsFixed(0)} BPM)';
      }
    }

    final String prompt =
        'Lakukan pemeriksaan dini (early warning) terhadap pola halus tanda vital berikut:\n'
        '- HR terbaru: ${latest?.heartRate ?? '--'} BPM, tren paruh akhir: $trendHint\n'
        '- SpO2 terbaru: ${latest?.spo2 ?? '--'}%\n'
        '- Suhu terbaru: ${latest?.temperature?.toStringAsFixed(1) ?? '--'} °C\n'
        '- Peringatan aktif: ${alerts.where((AlertModel a) => a.readAt == null).length}\n'
        'Berikan 1-2 kalimat peringatan dini yang tenang dan preventif jika ada pola yang perlu diperhatikan, atau konfirmasi jika pola terlihat stabil.';
    return _runPrompt(prompt);
  }
}
