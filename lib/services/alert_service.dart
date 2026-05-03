import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'database_service.dart';

class AlertService extends ChangeNotifier {
  int _escalationLevel = 0;
  bool _isEscalating = false;
  
  int get escalationLevel => _escalationLevel;
  bool get isEscalating => _isEscalating;
  
  // Start escalation process
  void startEscalation() {
    _isEscalating = true;
    _escalationLevel = 0;
    notifyListeners();
    _escalate();
  }
  
  // Stop escalation
  void stopEscalation() {
    _isEscalating = false;
    _escalationLevel = 0;
    notifyListeners();
  }
  
  // Escalate to next level
  Future<void> _escalate() async {
    if (!_isEscalating) return;
    
    final settings = DatabaseService.getSettings();
    
    switch (_escalationLevel) {
      case 0:
        // Level 1: Vibration
        await _triggerVibration();
        break;
      case 1:
        // Level 2: Sound/Voice (handled by UI)
        if (kDebugMode) {
          debugPrint('Escalation Level 2: Sound alert');
        }
        break;
      case 2:
        // Level 3: Phone Alarm (handled by system)
        if (kDebugMode) {
          debugPrint('Escalation Level 3: Phone alarm');
        }
        break;
      case 3:
        // Level 4: Call emergency contacts
        await _callEmergencyContacts();
        await _sendWhatsAppMessages();
        _isEscalating = false;
        notifyListeners();
        return;
    }
    
    _escalationLevel++;
    notifyListeners();
    
    // Schedule next escalation
    await Future.delayed(Duration(seconds: settings.escalationInterval));
    if (_isEscalating) {
      _escalate();
    }
  }
  
  // Trigger device vibration
  Future<void> _triggerVibration() async {
    try {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 500));
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 500));
      await HapticFeedback.heavyImpact();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Vibration error: $e');
      }
    }
  }
  
  // Call emergency contacts
  Future<void> _callEmergencyContacts() async {
    final contacts = DatabaseService.getContacts();
    final settings = DatabaseService.getSettings();
    
    if (contacts.isEmpty) {
      if (kDebugMode) {
        debugPrint('No emergency contacts configured');
      }
      return;
    }
    
    if (settings.callAllContactsSimultaneously) {
      // Call first contact (most important)
      if (contacts.isNotEmpty) {
        await _makePhoneCall(contacts.first.phoneNumber);
      }
    } else {
      // Call contacts one by one
      for (var contact in contacts) {
        await _makePhoneCall(contact.phoneNumber);
        await Future.delayed(const Duration(seconds: 2));
      }
    }
  }
  
  // Make phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Phone call error: $e');
      }
    }
  }
  
  // Send WhatsApp messages
  Future<void> _sendWhatsAppMessages() async {
    final contacts = DatabaseService.getContacts();
    final settings = DatabaseService.getSettings();
    
    for (var contact in contacts) {
      if (contact.hasWhatsApp) {
        await _sendWhatsAppMessage(
          contact.phoneNumber,
          _formatEmergencyMessage(settings.emergencyMessageTemplate),
        );
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }
  
  // Send WhatsApp message
  Future<void> _sendWhatsAppMessage(String phoneNumber, String message) async {
    // Remove any non-numeric characters from phone number
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/$cleanNumber?text=${Uri.encodeComponent(message)}'
    );
    
    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('WhatsApp error: $e');
      }
    }
  }
  
  // Format emergency message with placeholders
  String _formatEmergencyMessage(String template) {
    // Get current location from LocationService
    // For now, using placeholder
    final location = 'Current location'; // TODO: Get from LocationService
    final time = DateTime.now().toString();
    
    return template
        .replaceAll('{location}', location)
        .replaceAll('{time}', time);
  }
}
