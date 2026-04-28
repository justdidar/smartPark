import 'package:supabase_flutter/supabase_flutter.dart';

class CardService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addCard({
    required String cardholderName,
    required String cardNumber,
    required String expiry,
    required String cvv,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('User applies to be logged in');
    }
    String cleanNumber = cardNumber.replaceAll(' ', '');
    String masked = '.... .... .... ';
    if (cleanNumber.length >= 4) {
      masked += cleanNumber.substring(cleanNumber.length - 4);
    } else {
      masked += cleanNumber;
    }
    await _supabase.from('user_cards').insert({
      'user_id': user.id,
      'cardholder_name': cardholderName,
      'masked_number': masked,
    });
  }

  Future<List<Map<String, dynamic>>> getUserCards() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];
    final response = await _supabase
        .from('user_cards')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> deleteCards(List<dynamic> ids) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('User is not logged in');
    }
    if (ids.isEmpty) return;
    await _supabase
        .from('user_cards')
        .delete()
        .inFilter('id', ids)
        .eq('user_id', user.id);
  }
}
