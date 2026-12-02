import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/flood_report.dart';
import '../services/flood_service.dart';
import '../utils/ui_helper.dart';

class ReportFormPage extends StatefulWidget {
  final FloodReport? report;
  const ReportFormPage({super.key, this.report});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _lokasiC = TextEditingController();
  final _tinggiC = TextEditingController();
  final _tanggalC = TextEditingController();
  final _ketC = TextEditingController();
  String? _drainase;
  DateTime _tanggal = DateTime.now();
  bool _saving = false;

  bool get _isEdit => widget.report != null;

  @override
  void initState() {
    super.initState();
    final r = widget.report;
    if (r != null) {
      _lokasiC.text = r.lokasi;
      _tinggiC.text = r.ketinggianAir.toString();
      _drainase = r.kondisiDrainase;
      _tanggal = r.tanggal;
      _ketC.text = r.keterangan;
    }
    _setTanggalText();
  }

  void _setTanggalText() {
    _tanggalC.text = DateFormat('dd MMMM yyyy', 'id_ID').format(_tanggal);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _tanggal = picked;
        _setTanggalText();
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      showSnack(context, 'Periksa kembali input yang belum valid', error: true);
      return;
    }
    setState(() => _saving = true);
    final report = FloodReport(
      id: widget.report?.id,
      lokasi: _lokasiC.text.trim(),
      ketinggianAir: int.parse(_tinggiC.text),
      kondisiDrainase: _drainase!,
      tanggal: _tanggal,
      keterangan: _ketC.text.trim(),
    );
    try {
      if (_isEdit) {
        await FloodService().update(report);
      } else {
        await FloodService().create(report);
      }
      if (!mounted) return;
      showSnack(context, _isEdit ? 'Laporan berhasil diperbarui' : 'Laporan berhasil ditambahkan');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menyimpan: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _lokasiC.dispose();
    _tinggiC.dispose();
    _tanggalC.dispose();
    _ketC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tinggi = int.tryParse(_tinggiC.text);
    final status = tinggi == null ? null : FloodReport.statusOf(tinggi);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Laporan' : 'Tambah Laporan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _lokasiC,
              decoration: const InputDecoration(
                labelText: 'Lokasi',
                hintText: 'Contoh: Jl. Merdeka depan Pasar Baru',
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Lokasi wajib diisi';
                if (v.trim().length < 5) return 'Lokasi minimal 5 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tinggiC,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Ketinggian Air',
                suffixText: 'cm',
                prefixIcon: Icon(Icons.height),
                helperText: 'Aman ≤10 • Siaga ≤30 • Waspada ≤50 • Bahaya >50 cm',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Ketinggian air wajib diisi';
                final n = int.tryParse(v);
                if (n == null) return 'Harus berupa angka';
                if (n > 300) return 'Ketinggian maksimal 300 cm';
                return null;
              },
            ),
            if (status != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Status: $status',
                    style: TextStyle(
                        color: FloodReport.colorOf(status), fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _drainase,
              decoration: const InputDecoration(
                  labelText: 'Kondisi Drainase', prefixIcon: Icon(Icons.plumbing)),
              items: FloodReport.kondisiList
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _drainase = v),
              validator: (v) => v == null ? 'Pilih kondisi drainase' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tanggalC,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Tanggal Kejadian',
                prefixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ketC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                hintText: 'Contoh: Air menggenang setelah hujan deras 2 jam',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Keterangan wajib diisi' : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.save),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Laporan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}