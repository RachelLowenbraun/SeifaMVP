class DriveHistory {
  String id;
  DateTime startTime;
  DateTime? endTime;
  double startLatitude;
  double startLongitude;
  double? endLatitude;
  double? endLongitude;
  bool hadChild;
  bool wasChildSafe;
  bool hadAlert;
  bool hadEmergency;
  int? durationMinutes;
  String? notes;

  DriveHistory({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.startLatitude,
    required this.startLongitude,
    this.endLatitude,
    this.endLongitude,
    required this.hadChild,
    this.wasChildSafe = false,
    this.hadAlert = false,
    this.hadEmergency = false,
    this.durationMinutes,
    this.notes,
  });
  
  // Calculate duration if endTime exists
  int? calculateDuration() {
    if (endTime != null) {
      return endTime!.difference(startTime).inMinutes;
    }
    return null;
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'startLatitude': startLatitude,
    'startLongitude': startLongitude,
    'endLatitude': endLatitude,
    'endLongitude': endLongitude,
    'hadChild': hadChild,
    'wasChildSafe': wasChildSafe,
    'hadAlert': hadAlert,
    'hadEmergency': hadEmergency,
    'durationMinutes': durationMinutes,
    'notes': notes,
  };
  
  factory DriveHistory.fromJson(Map<String, dynamic> json) => DriveHistory(
    id: json['id'],
    startTime: DateTime.parse(json['startTime']),
    endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    startLatitude: json['startLatitude'],
    startLongitude: json['startLongitude'],
    endLatitude: json['endLatitude'],
    endLongitude: json['endLongitude'],
    hadChild: json['hadChild'],
    wasChildSafe: json['wasChildSafe'] ?? false,
    hadAlert: json['hadAlert'] ?? false,
    hadEmergency: json['hadEmergency'] ?? false,
    durationMinutes: json['durationMinutes'],
    notes: json['notes'],
  );
}
