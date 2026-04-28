import 'package:supabase_flutter/supabase_flutter.dart';

class VehicleService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addVehicle({required String make, required String plate}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('User is not logged in');
    }
    await _supabase.from('vehicles').insert({
      'user_id': user.id,
      'make': make,
      'plate': plate,
    });
  }

  Future<List<Map<String, dynamic>>> getVehicles() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      return [];
    }
    final response = await _supabase
        .from('vehicles')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> deleteVehicles(List<dynamic> ids) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Пользователь не авторизован');
    }

    for (var id in ids) {
      // user_id обязателен — чтобы нельзя было удалить чужую машину по id
      await _supabase
          .from('vehicles')
          .delete()
          .eq('id', id)
          .eq('user_id', user.id);
    }
  }
}
