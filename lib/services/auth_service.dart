import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        if (phone != null) 'phone': phone,
      },
    );
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  Future<bool> checkEmailExists(String email) async {
    try {
      final response = await _supabase.rpc(
        'check_email_exists',
        params: {'email_to_check': email},
      );
      if (response == null) return false;
      if (response is bool) return response;
      if (response is int) return response != 0;
      return response.toString().toLowerCase() == 'true';
    } catch (e) {
      return false;
    }
  }

  Future<bool> resetPasswordDirectly({required String email, required String newPassword}) async {
    final response = await _supabase.rpc(
      'reset_user_password',
      params: {
        'user_email': email,
        'new_password': newPassword,
      },
    );
    if (response == null) return false;
    if (response is bool) return response;
    if (response is int) return response != 0;
    return response.toString().toLowerCase() == 'true';
  }

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<void> updateProfile({String? fullName, String? phone}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Not logged in');
    final Map<String, dynamic> data = Map.from(user.userMetadata ?? {});
    if (fullName != null) data['full_name'] = fullName;
    if (phone != null) data['phone'] = phone;
    await _supabase.auth.updateUser(UserAttributes(data: data));
  }

  Future<void> uploadAvatar(Uint8List imageBytes, String fileName) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Пользователь не авторизован');

    final filePath = '${user.id}/$fileName';

    await _supabase.storage.from('avatars').uploadBinary(
          filePath,
          imageBytes,
          fileOptions: const FileOptions(upsert: true),
        );

    final String publicUrl =
        _supabase.storage.from('avatars').getPublicUrl(filePath);

    await _supabase.auth.updateUser(UserAttributes(data: {
      'avatar_url': publicUrl,
    }));
  }
}
