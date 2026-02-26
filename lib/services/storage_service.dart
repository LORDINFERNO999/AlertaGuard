import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  // ========== INICIALIZACIÓN CRÍTICA (CORREGIDO) ==========
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Método helper que asegura que _prefs esté inicializado
  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ==================== USUARIO ====================
  
  Future<void> saveUser(Map<String, dynamic> userData) async {
    final p = await prefs;
    await p.setString('user_data', jsonEncode(userData));
    await p.setBool('is_logged_in', true);
  }

  Future<Map<String, dynamic>?> getUser() async {
    final p = await prefs;
    final data = p.getString('user_data');
    if (data != null) {
      return jsonDecode(data);
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final p = await prefs;
    return p.getBool('is_logged_in') ?? false;
  }

  Future<void> logout() async {
    final p = await prefs;
    await p.remove('user_data');
    await p.setBool('is_logged_in', false);
  }

  // ==================== TURNOS (CORREGIDO) ====================
  
  Future<void> saveShifts(List<Map<String, dynamic>> shifts) async {
    final p = await prefs;
    await p.setString('shifts', jsonEncode(shifts));
  }

  Future<List<Map<String, dynamic>>> getShifts() async {
    final p = await prefs;
    final data = p.getString('shifts');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((e) => e as Map<String, dynamic>).toList();
    }
    return [];
  }

  Future<void> addShift(Map<String, dynamic> shift) async {
    final shifts = await getShifts();
    shifts.add(shift);
    await saveShifts(shifts);
  }

  Future<void> deleteShift(String shiftId) async {
    final shifts = await getShifts();
    shifts.removeWhere((s) => s['id'] == shiftId);
    await saveShifts(shifts);
  }

  // ==================== COMPARACIONES DE PAGO ====================
  
  Future<void> saveComparisons(List<Map<String, dynamic>> comparisons) async {
    final p = await prefs;
    await p.setString('comparisons', jsonEncode(comparisons));
  }

  Future<List<Map<String, dynamic>>> getComparisons() async {
    final p = await prefs;
    final data = p.getString('comparisons');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((e) => e as Map<String, dynamic>).toList();
    }
    return [];
  }

  Future<void> addComparison(Map<String, dynamic> comparison) async {
    final comparisons = await getComparisons();
    comparisons.add(comparison);
    await saveComparisons(comparisons);
  }

  Future<void> deleteComparison(String comparisonId) async {
    final comparisons = await getComparisons();
    comparisons.removeWhere((c) => c['id'] == comparisonId);
    await saveComparisons(comparisons);
  }

  Future<void> clearComparisons() async {
    final p = await prefs;
    await p.remove('comparisons');
  }

  // ==================== CONFIGURACIÓN ====================
  
  Future<void> setDarkMode(bool value) async {
    final p = await prefs;
    await p.setBool('dark_mode', value);
  }

  Future<bool> getDarkMode() async {
    final p = await prefs;
    return p.getBool('dark_mode') ?? false;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final p = await prefs;
    await p.setBool('notifications', value);
  }

  Future<bool> getNotificationsEnabled() async {
    final p = await prefs;
    return p.getBool('notifications') ?? true;
  }

  // ==================== PREFERENCIAS ADICIONALES ====================
  
  Future<void> setFirstTimeUser(bool value) async {
    final p = await prefs;
    await p.setBool('first_time', value);
  }

  Future<bool> isFirstTimeUser() async {
    final p = await prefs;
    return p.getBool('first_time') ?? true;
  }

  Future<void> setLastSyncDate(DateTime date) async {
    final p = await prefs;
    await p.setString('last_sync', date.toIso8601String());
  }

  Future<DateTime?> getLastSyncDate() async {
    final p = await prefs;
    final data = p.getString('last_sync');
    if (data != null) {
      return DateTime.parse(data);
    }
    return null;
  }
}