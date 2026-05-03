import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/google_photos_service.dart';
import '../models/app_settings.dart';
import '../models/emergency_contact.dart';
import 'package:uuid/uuid.dart';
import 'google_photos_setup_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;
  
  @override
  void initState() {
    super.initState();
    _settings = DatabaseService.getSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader(context, 'Detection Settings'),
          _buildSliderSetting(
            context,
            'Minimum Driving Speed',
            '${_settings.minDrivingSpeed.toInt()} km/h',
            _settings.minDrivingSpeed,
            20.0,
            80.0,
            (value) => setState(() => _settings.minDrivingSpeed = value),
          ),
          _buildSliderSetting(
            context,
            'Initial Alert Delay',
            '${_settings.initialAlertDelay} seconds',
            _settings.initialAlertDelay.toDouble(),
            30.0,
            120.0,
            (value) => setState(() => _settings.initialAlertDelay = value.toInt()),
          ),
          _buildSliderSetting(
            context,
            'Walking Distance Threshold',
            '${_settings.walkingDistanceThreshold.toInt()} meters',
            _settings.walkingDistanceThreshold,
            20.0,
            100.0,
            (value) => setState(() => _settings.walkingDistanceThreshold = value),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Stop Wait Times'),
          _buildSliderSetting(
            context,
            'Regular Stop',
            '${_settings.regularStopWaitTime} minutes',
            _settings.regularStopWaitTime.toDouble(),
            1.0,
            10.0,
            (value) => setState(() => _settings.regularStopWaitTime = value.toInt()),
          ),
          _buildSliderSetting(
            context,
            'Parking Lot / Shopping Mall',
            '${_settings.parkingLotWaitTime} minutes',
            _settings.parkingLotWaitTime.toDouble(),
            5.0,
            30.0,
            (value) => setState(() => _settings.parkingLotWaitTime = value.toInt()),
          ),
          _buildSliderSetting(
            context,
            'Gas Station',
            '${_settings.gasStationWaitTime} minutes',
            _settings.gasStationWaitTime.toDouble(),
            5.0,
            30.0,
            (value) => setState(() => _settings.gasStationWaitTime = value.toInt()),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Alert Settings'),
          _buildSliderSetting(
            context,
            'Escalation Interval',
            '${_settings.escalationInterval} seconds',
            _settings.escalationInterval.toDouble(),
            30.0,
            180.0,
            (value) => setState(() => _settings.escalationInterval = value.toInt()),
          ),
          _buildSliderSetting(
            context,
            'Child Safe Alert Distance',
            '${_settings.childSafeAlertDistance.toInt()} meters',
            _settings.childSafeAlertDistance,
            20.0,
            100.0,
            (value) => setState(() => _settings.childSafeAlertDistance = value),
          ),
          _buildSliderSetting(
            context,
            'Snooze Time',
            '${_settings.snoozeTime} minutes',
            _settings.snoozeTime.toDouble(),
            15.0,
            120.0,
            (value) => setState(() => _settings.snoozeTime = value.toInt()),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Emergency Contacts'),
          _buildSwitchSetting(
            context,
            'Call All Contacts Simultaneously',
            _settings.callAllContactsSimultaneously,
            (value) => setState(() => _settings.callAllContactsSimultaneously = value),
          ),
          _buildEmergencyContactsList(),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _addEmergencyContact,
            icon: const Icon(Icons.add),
            label: const Text('Add Emergency Contact'),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Google Photos'),
          _buildGooglePhotosSection(),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Emergency Message'),
          _buildMessageTemplate(),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Preferences'),
          _buildSwitchSetting(
            context,
            'Use Kilometers',
            _settings.useKilometers,
            (value) => setState(() => _settings.useKilometers = value),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildSliderSetting(
    BuildContext context,
    String label,
    String value,
    double currentValue,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
            Slider(
              value: currentValue,
              min: min,
              max: max,
              divisions: (max - min).toInt(),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchSetting(
    BuildContext context,
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: SwitchListTile(
        title: Text(label),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildGooglePhotosSection() {
    return Consumer<GooglePhotosService>(
      builder: (context, photosService, child) {
        final isConnected = photosService.isConnected;
        final selectedCount = photosService.selectedPhotos.length;

        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isConnected ? Icons.check_circle : Icons.photo_library_outlined,
                      color: isConnected ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isConnected ? 'Connected' : 'Not Connected',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (isConnected && selectedCount > 0)
                            Text(
                              '$selectedCount photo${selectedCount != 1 ? 's' : ''} selected',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          if (!isConnected)
                            Text(
                              'Show your child\'s photos in alerts',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GooglePhotosSetupScreen(),
                        ),
                      ).then((_) => setState(() {}));
                    },
                    icon: Icon(isConnected ? Icons.settings : Icons.login),
                    label: Text(isConnected ? 'Manage Photos' : 'Connect Google Photos'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isConnected
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmergencyContactsList() {
    final contacts = DatabaseService.getContacts();
    
    if (contacts.isEmpty) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'No emergency contacts added\nMinimum 2 contacts required',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    
    return Column(
      children: contacts.map((contact) => _buildContactCard(contact)).toList(),
    );
  }

  Widget _buildContactCard(EmergencyContact contact) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          child: Text(
            contact.priority.toString(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(contact.name),
        subtitle: Text(contact.phoneNumber),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (contact.hasWhatsApp)
              const Icon(Icons.chat, color: Colors.green, size: 20),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editEmergencyContact(contact),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteEmergencyContact(contact),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageTemplate() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Message Template',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: _settings.emergencyMessageTemplate),
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter emergency message template',
                helperText: 'Use {location} and {time} as placeholders',
              ),
              onChanged: (value) => _settings.emergencyMessageTemplate = value,
            ),
          ],
        ),
      ),
    );
  }

  void _addEmergencyContact() {
    final contacts = DatabaseService.getContacts();
    
    if (contacts.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 5 emergency contacts allowed'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => EmergencyContactDialog(
        onSave: (contact) {
          DatabaseService.addContact(contact);
          setState(() {});
        },
        existingContacts: contacts.length,
      ),
    );
  }

  void _editEmergencyContact(EmergencyContact contact) {
    showDialog(
      context: context,
      builder: (context) => EmergencyContactDialog(
        contact: contact,
        onSave: (updatedContact) {
          DatabaseService.addContact(updatedContact);
          setState(() {});
        },
        existingContacts: DatabaseService.getContacts().length,
      ),
    );
  }

  void _deleteEmergencyContact(EmergencyContact contact) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to delete ${contact.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              DatabaseService.deleteContact(contact.id);
              Navigator.pop(context);
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _saveSettings() {
    final contacts = DatabaseService.getContacts();
    
    if (contacts.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least 2 emergency contacts'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    DatabaseService.saveSettings(_settings);
    context.read<LocationService>().refreshSettings();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

class EmergencyContactDialog extends StatefulWidget {
  final EmergencyContact? contact;
  final Function(EmergencyContact) onSave;
  final int existingContacts;

  const EmergencyContactDialog({
    super.key,
    this.contact,
    required this.onSave,
    required this.existingContacts,
  });

  @override
  State<EmergencyContactDialog> createState() => _EmergencyContactDialogState();
}

class _EmergencyContactDialogState extends State<EmergencyContactDialog> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late bool _hasWhatsApp;
  late int _priority;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.contact?.name ?? '');
    _phoneController = TextEditingController(text: widget.contact?.phoneNumber ?? '');
    _hasWhatsApp = widget.contact?.hasWhatsApp ?? true;
    _priority = widget.contact?.priority ?? widget.existingContacts + 1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.contact == null ? 'Add Contact' : 'Edit Contact'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                hintText: '+1234567890',
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Has WhatsApp'),
              value: _hasWhatsApp,
              onChanged: (value) => setState(() => _hasWhatsApp = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _priority,
              decoration: const InputDecoration(
                labelText: 'Priority (1 = highest)',
                border: OutlineInputBorder(),
              ),
              items: List.generate(5, (index) => index + 1)
                  .map((i) => DropdownMenuItem(
                        value: i,
                        child: Text('Priority $i'),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _priority = value ?? 1),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _save() {
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final contact = EmergencyContact(
      id: widget.contact?.id ?? const Uuid().v4(),
      name: _nameController.text,
      phoneNumber: _phoneController.text,
      hasWhatsApp: _hasWhatsApp,
      priority: _priority,
    );
    
    widget.onSave(contact);
    Navigator.pop(context);
  }
}
