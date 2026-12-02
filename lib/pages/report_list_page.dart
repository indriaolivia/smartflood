import 'package:flutter/material.dart';
import '../models/flood_report.dart';
import '../services/flood_service.dart';
import '../utils/ui_helper.dart';
import '../widgets/report_tile.dart';
import 'report_form_page.dart';

class ReportListPage extends StatefulWidget {
  const ReportListPage({super.key});

  @override
  State<ReportListPage> createState() => _ReportListPageState();
}

class _ReportListPageState extends State<ReportListPage> {
  final _service = FloodService();
  List<FloodReport> _all = [];
  bool _loading = true;
  String _query = '';
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _all = await _service.getAll();
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal memuat data: $e', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<FloodReport> get _filtered => _all.where((r) {
        final cocokCari = r.lokasi.toLowerCase().contains(_query.toLowerCase());
        final cocokFilter = _filter == 'Semua' || r.status == _filter;
        return cocokCari && cocokFilter;
      }).toList();

  Future<void> _openForm([FloodReport? r]) async {
    final ok = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => ReportFormPage(report: r)));
    if (ok == true) _load();
  }

  Future<void> _confirmDelete(FloodReport r) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Laporan'),
        content: Text('Yakin ingin menghapus laporan di "${r.lokasi}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await _service.delete(r.id!);
      if (mounted) showSnack(context, 'Laporan berhasil dihapus');
      _load();
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menghapus: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('Data Laporan Banjir')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari lokasi...',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: ['Semua', ...FloodReport.statusList].map((s) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(s),
                    selected: _filter == s,
                    onSelected: (_) => setState(() => _filter = s),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: data.isEmpty
                        ? ListView(children: const [
                            SizedBox(height: 150),
                            Center(child: Text('Tidak ada data laporan')),
                          ])
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                            itemCount: data.length,
                            itemBuilder: (context, i) {
                              final r = data[i];
                              return ReportTile(
                                report: r,
                                onTap: () => _openForm(r),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _confirmDelete(r),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}