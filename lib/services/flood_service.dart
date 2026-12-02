import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/flood_report.dart';

class FloodService {
  final _db = Supabase.instance.client;
  static const _table = 'flood_reports';

  Future<List<FloodReport>> getAll() async {
    final data = await _db
        .from(_table)
        .select()
        .order('tanggal', ascending: false)
        .order('created_at', ascending: false);
    return (data as List).map((e) => FloodReport.fromMap(e)).toList();
  }

  Future<void> create(FloodReport r) async {
    await _db.from(_table).insert({
      ...r.toMap(),
      'user_id': _db.auth.currentUser!.id,
    });
  }

  Future<void> update(FloodReport r) async {
    await _db.from(_table).update(r.toMap()).eq('id', r.id!);
  }

  Future<void> delete(String id) async {
    await _db.from(_table).delete().eq('id', id);
  }
}