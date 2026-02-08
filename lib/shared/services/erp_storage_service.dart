import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/models/erp_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ErpStorageService {
  static const String _credentialsKey = 'erp_credentials';
  static const String _userProfileKey = 'erp_user_profile';
  static const String _rememberMeKey = 'erp_remember_me';
  
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;

  ErpStorageService(this._secureStorage, this._prefs);

  /// Save ERP credentials securely
  Future<void> saveCredentials(ErpCredentials credentials, {bool rememberMe = false}) async {
    final jsonString = jsonEncode(credentials.toJson());
    await _secureStorage.write(key: _credentialsKey, value: jsonString);
    await _prefs.setBool(_rememberMeKey, rememberMe);
  }

  /// Get saved ERP credentials
  Future<ErpCredentials?> getCredentials() async {
    try {
      final jsonString = await _secureStorage.read(key: _credentialsKey);
      if (jsonString != null) {
        final json = jsonDecode(jsonString);
        return ErpCredentials.fromJson(json);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Save user profile
  Future<void> saveUserProfile(ErpUser user) async {
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('💾 SAVING to SharedPreferences:');
    print('   User: ${user.fullName}');
    print('   Batch/Section: ${user.sectionName ?? "NULL"}');
    print('   Semester: ${user.semester ?? "NULL"}');
    print('   Subjects: ${user.subjects?.length ?? "NULL"}');
    final jsonString = jsonEncode(user.toJson());
    print('   JSON size: ${jsonString.length} chars');
    await _prefs.setString(_userProfileKey, jsonString);
    print('✅ Saved to storage');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  /// Get saved user profile
  Future<ErpUser?> getUserProfile() async {
    try {
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('💾 LOADING from SharedPreferences...');
      final jsonString = _prefs.getString(_userProfileKey);
      if (jsonString != null) {
        print('   Found stored data (${jsonString.length} chars)');
        final json = jsonDecode(jsonString);
        final user = ErpUser.fromJson(json);
        print('✅ Loaded from storage');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        return user;
      }
      print('   No stored profile found');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      return null;
    } catch (e) {
      print('❌ Error loading user profile: $e');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      return null;
    }
  }

  /// Check if user wants to stay logged in
  Future<bool> shouldRememberUser() async {
    return _prefs.getBool(_rememberMeKey) ?? false;
  }

  /// Clear all saved data
  Future<void> clearAll() async {
    await _secureStorage.delete(key: _credentialsKey);
    await _prefs.remove(_userProfileKey);
    await _prefs.remove(_rememberMeKey);
  }

  /// Update bearer token in saved credentials
  Future<void> updateTokens({
    String? bearerToken,
    String? xToken,
    String? sessionId,
    int? userId,
  }) async {
    final credentials = await getCredentials();
    if (credentials != null) {
      final updated = credentials.copyWith(
        bearerToken: bearerToken ?? credentials.bearerToken,
        xToken: xToken ?? credentials.xToken,
        sessionId: sessionId ?? credentials.sessionId,
        userId: userId ?? credentials.userId,
        lastLogin: DateTime.now(),
      );
      await saveCredentials(updated, rememberMe: await shouldRememberUser());
    }
  }
}

// Providers
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
});

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

final erpStorageServiceProvider = FutureProvider<ErpStorageService>((ref) async {
  final secureStorage = ref.watch(secureStorageProvider);
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return ErpStorageService(secureStorage, prefs);
});
