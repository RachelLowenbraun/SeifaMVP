import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/app_settings.dart';
import '../models/emergency_contact.dart';
import '../models/drive_history.dart';

class DatabaseService {
  static SharedPreferences? _prefs;
  static const String settingsKey = 'app_settings';
  static const String contactsKey = 'emergency_contacts';
  static const String historyKey = 'drive_history';
  
  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('DatabaseService not initialized');
    }
    return _prefs!;
  }
  
  // Settings
  static AppSettings getSettings() {
    final jsonString = prefs.getString(settingsKey);
    if (jsonString == null) {
      final defaultSettings = AppSettings();
      saveSettings(defaultSettings);
      return defaultSettings;
    }
    
    try {
      final Map<String, dynamic> json = jsonDecode(jsonString);
      return AppSettings.fromJson(json);
    } catch (e) {
      return AppSettings();
    }
  }
  
  static Future<void> saveSettings(AppSettings settings) async {
    final jsonString = jsonEncode(settings.toJson());
    await prefs.setString(settingsKey, jsonString);
  }
  
  // Emergency Contacts
  static List<EmergencyContact> getContacts() {
    final jsonString = prefs.getString(contactsKey);
    if (jsonString == null) return [];
    
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => EmergencyContact.fromJson(json))
          .toList()
        ..sort((a, b) => a.priority.compareTo(b.priority));
    } catch (e) {
      return [];
    }
  }
  
  static Future<void> addContact(EmergencyContact contact) async {
    final contacts = getContacts();
    final index = contacts.indexWhere((c) => c.id == contact.id);
    
    if (index >= 0) {
      contacts[index] = contact;
    } else {
      contacts.add(contact);
    }
    
    final jsonString = jsonEncode(contacts.map((c) => c.toJson()).toList());
    await prefs.setString(contactsKey, jsonString);
  }
  
  static Future<void> deleteContact(String id) async {
    final contacts = getContacts();
    contacts.removeWhere((c) => c.id == id);
    
    final jsonString = jsonEncode(contacts.map((c) => c.toJson()).toList());
    await prefs.setString(contactsKey, jsonString);
  }
  
  // Drive History
  static List<DriveHistory> getHistory({int? limit}) {
    final jsonString = prefs.getString(historyKey);
    if (jsonString == null) return [];
    
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final allHistory = jsonList
          .map((json) => DriveHistory.fromJson(json))
          .toList()
        ..sort((a, b) => b.startTime.compareTo(a.startTime));
      
      if (limit != null && allHistory.length > limit) {
        return allHistory.sublist(0, limit);
      }
      return allHistory;
    } catch (e) {
      return [];
    }
  }
  
  static Future<void> saveDrive(DriveHistory drive) async {
    final history = getHistory();
    final index = history.indexWhere((d) => d.id == drive.id);
    
    if (index >= 0) {
      history[index] = drive;
    } else {
      history.add(drive);
    }
    
    final jsonString = jsonEncode(history.map((d) => d.toJson()).toList());
    await prefs.setString(historyKey, jsonString);
  }
  
  static DriveHistory? getCurrentDrive(String driveId) {
    final history = getHistory();
    try {
      return history.firstWhere((d) => d.id == driveId);
    } catch (e) {
      return null;
    }
  }
  
  static Future<void> updateDrive(DriveHistory drive) async {
    await saveDrive(drive);
  }
}
