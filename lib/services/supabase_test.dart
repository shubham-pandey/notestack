import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseTest {
  static Future<void> testConnection() async {
    try {
      final supabase = Supabase.instance.client;
      
      // Test 1: Get table info
      print('Testing Supabase connection...');
      
      // Test 2: Try to fetch data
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
