import 'package:flutter/material.dart';

class FloodReport {
  final String? id;
  final String lokasi;
  final int ketinggianAir; 
  final String kondisiDrainase;
  final DateTime tanggal;
  final String keterangan;

  static const kondisiList = ['Lancar', 'Tersumbat Sebagian', 'Tersumbat Total', 'Rusak'];
  static const statusList = ['Aman', 'Siaga', 'Waspada', 'Bahaya'];

  FloodReport({
    this.id,
    required this.lokasi,
    required this.ketinggianAir,
    required this.kondisiDrainase,
    required this.tanggal,
    required this.keterangan,
  });

  factory FloodReport.fromMap(Map<String, dynamic> m) => FloodReport(
        id: m['id'] as String,
        lokasi: m['lokasi'] as String,
        ketinggianAir: (m['ketinggian_air'] as num).toInt(),
        kondisiDrainase: m['kondisi_drainase'] as String,
        tanggal: DateTime.parse(m['tanggal'] as String),
        keterangan: (m['keterangan'] ?? '') as String,
      );

  Map<String, dynamic> toMap() => {
        'lokasi': lokasi,
        'ketinggian_air': ketinggianAir,
        'kondisi_drainase': kondisiDrainase,
        'tanggal': tanggal.toIso8601String().substring(0, 10),
        'keterangan': keterangan,
      };

  static String statusOf(int cm) {
    if (cm <= 10) return 'Aman';
    if (cm <= 30) return 'Siaga';
    if (cm <= 50) return 'Waspada';
    return 'Bahaya';
  }

  static Color colorOf(String status) {
    switch (status) {
      case 'Aman':
        return Colors.green;
      case 'Siaga':
        return Colors.amber.shade700;
      case 'Waspada':
        return Colors.orange.shade800;
      default:
        return Colors.red;
    }
  }

  String get status => statusOf(ketinggianAir);
  Color get statusColor => colorOf(status);
}