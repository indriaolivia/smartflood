import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _auth = Supabase.instance.client.auth;

  Session? get session => _auth.currentSession;
  User? get user => _auth.currentUser;
  String get nama => (user?.userMetadata?['nama'] as String?) ?? 'Pengguna';

  Future<void> register(String nama, String email, String password) async {
    await _auth.signUp(email: email, password: password, data: {'nama': nama});
    await _auth.signOut(); // setelah daftar, user diarahkan login manual
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}