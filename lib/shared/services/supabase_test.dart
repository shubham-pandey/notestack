import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseTest {
  static Future<void> testConnection() async {
    try {
      final supabase = Supabase.instance.client;
      
      print('Testing Supabase connection...');
      
      final response = await supabase
          .from('circulars')
          .select()
          .limit(1);
      
      print('✅ Connection successful!');
      print('Response: $response');
    } catch (e) {
      print('❌ Connection failed: $e');
    }
  }
}
