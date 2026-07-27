import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _keyPhone = 'farmer_phone';
  static const _keyNotifications = 'notifications_enabled';
  static const _keyDisplayName = 'farmer_display_name';
  static const _keyHelpSeen = 'help_seen';

  String phone = '+263 77 123 4567';
  String displayName = 'Smallholder Farmer';
  bool notificationsEnabled = true;
  bool isLoaded = false;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    phone = prefs.getString(_keyPhone) ?? phone;
    displayName = prefs.getString(_keyDisplayName) ?? displayName;
    notificationsEnabled = prefs.getBool(_keyNotifications) ?? true;
    isLoaded = true;
    notifyListeners();
  }

  Future<void> setPhone(String value) async {
    phone = value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPhone, phone);
    notifyListeners();
  }

  Future<void> setDisplayName(String value) async {
    displayName = value.trim().isEmpty ? 'Smallholder Farmer' : value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDisplayName, displayName);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifications, value);
    notifyListeners();
  }

  Future<void> signOut() async {
    // Keep farm/crop data; clear session-ish prefs and reset to defaults for display.
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHelpSeen);
    notifyListeners();
  }
}
