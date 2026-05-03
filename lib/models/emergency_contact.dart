class EmergencyContact {
  String id;
  String name;
  String phoneNumber;
  bool hasWhatsApp;
  int priority; // 1-5

  EmergencyContact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.hasWhatsApp = true,
    this.priority = 1,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phoneNumber': phoneNumber,
    'hasWhatsApp': hasWhatsApp,
    'priority': priority,
  };
  
  factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
    id: json['id'],
    name: json['name'],
    phoneNumber: json['phoneNumber'],
    hasWhatsApp: json['hasWhatsApp'] ?? true,
    priority: json['priority'] ?? 1,
  );
}
