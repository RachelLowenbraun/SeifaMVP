class AppSettings {
  double minDrivingSpeed; // km/h
  int initialAlertDelay; // seconds
  double walkingDistanceThreshold; // meters
  int regularStopWaitTime; // minutes
  int parkingLotWaitTime; // minutes
  int gasStationWaitTime; // minutes
  int escalationInterval; // seconds
  double childSafeAlertDistance; // meters
  int snoozeTime; // minutes
  bool callAllContactsSimultaneously;
  String emergencyMessageTemplate;
  bool useKilometers; // true = km, false = miles
  String language;

  AppSettings({
    this.minDrivingSpeed = 35.0,
    this.initialAlertDelay = 60,
    this.walkingDistanceThreshold = 50.0,
    this.regularStopWaitTime = 3,
    this.parkingLotWaitTime = 13,
    this.gasStationWaitTime = 15,
    this.escalationInterval = 90,
    this.childSafeAlertDistance = 50.0,
    this.snoozeTime = 30,
    this.callAllContactsSimultaneously = true,
    this.emergencyMessageTemplate = 
        'URGENT: Child may be left in vehicle. Location: {location}. Time: {time}. Please check immediately!',
    this.useKilometers = true,
    this.language = 'en',
  });
  
  Map<String, dynamic> toJson() => {
    'minDrivingSpeed': minDrivingSpeed,
    'initialAlertDelay': initialAlertDelay,
    'walkingDistanceThreshold': walkingDistanceThreshold,
    'regularStopWaitTime': regularStopWaitTime,
    'parkingLotWaitTime': parkingLotWaitTime,
    'gasStationWaitTime': gasStationWaitTime,
    'escalationInterval': escalationInterval,
    'childSafeAlertDistance': childSafeAlertDistance,
    'snoozeTime': snoozeTime,
    'callAllContactsSimultaneously': callAllContactsSimultaneously,
    'emergencyMessageTemplate': emergencyMessageTemplate,
    'useKilometers': useKilometers,
    'language': language,
  };
  
  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    minDrivingSpeed: json['minDrivingSpeed'] ?? 35.0,
    initialAlertDelay: json['initialAlertDelay'] ?? 60,
    walkingDistanceThreshold: json['walkingDistanceThreshold'] ?? 50.0,
    regularStopWaitTime: json['regularStopWaitTime'] ?? 3,
    parkingLotWaitTime: json['parkingLotWaitTime'] ?? 13,
    gasStationWaitTime: json['gasStationWaitTime'] ?? 15,
    escalationInterval: json['escalationInterval'] ?? 90,
    childSafeAlertDistance: json['childSafeAlertDistance'] ?? 50.0,
    snoozeTime: json['snoozeTime'] ?? 30,
    callAllContactsSimultaneously: json['callAllContactsSimultaneously'] ?? true,
    emergencyMessageTemplate: json['emergencyMessageTemplate'] ?? 
        'URGENT: Child may be left in vehicle. Location: {location}. Time: {time}. Please check immediately!',
    useKilometers: json['useKilometers'] ?? true,
    language: json['language'] ?? 'en',
  );
}
