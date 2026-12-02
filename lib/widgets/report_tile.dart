import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/flood_report.dart';

class ReportTile extends StatelessWidget {
  final FloodReport report;
  final VoidCallback? onTap;
  final Widget? trailing;

  const ReportTile({super.key, required this.report, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final color = report.statusColor;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        isThreeLine: true,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(Icons.water_drop, color: color),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                report.lokasi,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
              child: Text(report.status, style: const TextStyle(color: Colors.white, fontSize: 11)),
            ),
          ],
        ),
        subtitle: Text(
          '${report.ketinggianAir} cm • Drainase: ${report.kondisiDrainase}\n'
          '${DateFormat('dd MMM yyyy', 'id_ID').format(report.tanggal)}',
        ),
        trailing: trailing,
      ),
    );
  }
}