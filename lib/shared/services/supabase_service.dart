import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:notestack/core/models/circular.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize(String url, String anonKey) async {
    try {
      print('[Supabase] Initializing with URL: $url');
      print('[Supabase] Key length: ${anonKey.length}');
      print('[Supabase] Anon key provided: ${anonKey.isNotEmpty ? "yes" : "no"}');
      
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );
      
      print('[Supabase] ✅ Initialization completed');
    } catch (e) {
      print('[Supabase] ❌ Initialization error: $e');
      print('[Supabase] Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  Future<List<Circular>> fetchCirculars() async {
    try {
      print('[Supabase] Starting to fetch circulars...');
      
      final response = await client
          .from('circulars')
          .select()
          .order('issue_date', ascending: false);

      print('[Supabase] ✅ Fetch successful');
      print('[Supabase] Response type: ${response.runtimeType}');
      print('[Supabase] Response length: ${(response as List).length}');
      print('[Supabase] First item: ${response.isNotEmpty ? response.first : 'No data'}');
      
      return (response as List)
          .map((circular) => Circular.fromJson(circular))
          .toList();
    } on PostgrestException catch (e) {
      print('[Supabase] ❌ PostgrestException occurred');
      print('[Supabase] Message: ${e.message}');
      print('[Supabase] Code: ${e.code}');
      print('[Supabase] Details: ${e.details}');
      print('[Supabase] Hint: ${e.hint}');
      return [];
    } catch (e) {
      print('[Supabase] ❌ Unexpected error: $e');
      print('[Supabase] Error type: ${e.runtimeType}');
      print('[Supabase] Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  Future<Circular?> fetchCircularById(int id) async {
    try {
      print('[Supabase] Fetching circular by ID: $id');
      
      final response = await client
          .from('circulars')
          .select()
          .eq('id', id)
          .single();

      print('[Supabase] ✅ Circular fetched: $response');
      return Circular.fromJson(response);
    } on PostgrestException catch (e) {
      print('[Supabase] ❌ PostgrestException: ${e.message}');
      return null;
    } catch (e) {
      print('[Supabase] ❌ Error fetching circular: $e');
      return null;
    }
  }

  Future<List<Circular>> searchCirculars(String query) async {
    try {
      print('[Supabase] Searching circulars with query: $query');
      
      final response = await client
          .from('circulars')
          .select()
          .ilike('title', '%$query%')
          .order('issue_date', ascending: false);

      print('[Supabase] ✅ Search completed, found ${(response as List).length} results');
      
      return (response as List)
          .map((circular) => Circular.fromJson(circular))
          .toList();
    } on PostgrestException catch (e) {
      print('[Supabase] ❌ PostgrestException: ${e.message}');
      return [];
    } catch (e) {
      print('[Supabase] ❌ Error searching circulars: $e');
      return [];
    }
  }

  Future<bool> createCircular(Circular circular) async {
    try {
      print('[Supabase] Creating new circular: ${circular.title}');
      
      await client.from('circulars').insert(circular.toJson());
      
      print('[Supabase] ✅ Circular created successfully');
      return true;
    } on PostgrestException catch (e) {
      print('[Supabase] ❌ PostgrestException: ${e.message}');
      return false;
    } catch (e) {
      print('[Supabase] ❌ Error creating circular: $e');
      return false;
    }
  }

  Future<bool> updateCircular(int id, Circular circular) async {
    try {
      print('[Supabase] Updating circular ID: $id');
      
      await client
          .from('circulars')
          .update(circular.toJson())
          .eq('id', id);
      
      print('[Supabase] ✅ Circular updated successfully');
      return true;
    } on PostgrestException catch (e) {
      print('[Supabase] ❌ PostgrestException: ${e.message}');
      return false;
    } catch (e) {
      print('[Supabase] ❌ Error updating circular: $e');
      return false;
    }
  }

  Future<bool> deleteCircular(int id) async {
    try {
      print('[Supabase] Deleting circular ID: $id');
      
      await client.from('circulars').delete().eq('id', id);
      
      print('[Supabase] ✅ Circular deleted successfully');
      return true;
    } on PostgrestException catch (e) {
      print('[Supabase] ❌ PostgrestException: ${e.message}');
      return false;
    } catch (e) {
      print('[Supabase] ❌ Error deleting circular: $e');
      return false;
    }
  }
}
