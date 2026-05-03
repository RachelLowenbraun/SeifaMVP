import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/emergency_contact.dart';

class AddContactDialog extends StatefulWidget {
  final Function(EmergencyContact) onSave;
  final int contactCount;

  const AddContactDialog({
    super.key,
    required this.onSave,
    required this.contactCount,
  });

  @override
  State<AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends State<AddContactDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _hasWhatsApp = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Contact ${widget.contactCount + 1}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
                hintText: '0501234567',
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: _hasWhatsApp,
              onChanged: (value) => setState(() => _hasWhatsApp = value),
              title: const Text('Has WhatsApp'),
              subtitle: const Text('Enable WhatsApp emergency messages'),
              secondary: Icon(
                Icons.chat,
                color: _hasWhatsApp ? Colors.green : Colors.grey,
              ),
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
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save Contact'),
        ),
      ],
    );
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a phone number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final contact = EmergencyContact(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      hasWhatsApp: _hasWhatsApp,
      priority: widget.contactCount + 1,
    );

    widget.onSave(contact);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${contact.name} added successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
