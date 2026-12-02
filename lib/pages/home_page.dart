import 'package:flutter/material.dart';
import '../models/flood_report.dart';
import '../services/auth_service.dart';
import '../services/flood_service.dart';
import '../utils/ui_helper.dart';
import '../widgets/report_tile.dart';
import 'report_form_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onSeeAll;
  const HomePage({super.key, required this.onSeeAll});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<FloodReport> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _items = await FloodService().getAll();
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal memuat data: $e', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([FloodReport? r]) async {
    final ok = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => ReportFormPage(report: r)));
    if (ok == true) _load();
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _items.length;
    final avg = total == 0 ? 0.0 : _items.map((e) => e.ketinggianAir).reduce((a, b) => a + b) / total;
    final rawan = _items.where((e) => e.status == 'Waspada' || e.status == 'Bahaya').length;
    final drainaseBermasalah = _items.where((e) => e.kondisiDrainase != 'Lancar').length;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SmartFlood')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Lapor'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: scheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, ${AuthService().nama} 👋',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          const Text('Pantau genangan air dan kondisi drainase di sekitarmu.'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    children: [
                      _stat('Total Laporan', '$total', Icons.assignment, Colors.blue),
                      _stat('Rata-rata Tinggi Air', '${avg.toStringAsFixed(1)} cm', Icons.water, Colors.teal),
                      _stat('Waspada / Bahaya', '$rawan', Icons.warning_amber, Colors.red),
                      _stat('Drainase Bermasalah', '$drainaseBermasalah', Icons.plumbing, Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Laporan Terbaru',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: widget.onSeeAll, child: const Text('Lihat semua')),
                    ],
                  ),
                  if (_items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Belum ada laporan. Tekan "Lapor" untuk menambah.')),
                    )
                  else
                    ..._items.take(3).map((r) => ReportTile(report: r, onTap: () => _openForm(r))),
                  const SizedBox(height: 70),
                ],
              ),
            ),
    );
  }
}