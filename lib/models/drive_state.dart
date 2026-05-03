enum DriveState {
  idle,           // Not driving
  detecting,      // Speed detected, waiting for confirmation
  drivingWithChild,
  drivingAlone,
  snoozed,
  stopped,        // Vehicle stopped, checking for walking
  walkingAway,    // User walking away from vehicle
  alerting,       // Showing child safe alert
  escalating,     // Escalating alerts (vibration, alarm, etc.)
}

enum LocationType {
  unknown,
  gasStation,
  parkingLot,
  shoppingMall,
  hospital,
  regular,
}

class DriveStateModel {
  DriveState currentState;
  LocationType currentLocationType;
  DateTime? stateStartTime;
  DateTime? lastSpeedCheck;
  double? currentSpeed;
  double? lastLatitude;
  double? lastLongitude;
  double? stopLatitude;
  double? stopLongitude;
  String? currentDriveId;
  
  DriveStateModel({
    this.currentState = DriveState.idle,
    this.currentLocationType = LocationType.unknown,
    this.stateStartTime,
    this.lastSpeedCheck,
    this.currentSpeed,
    this.lastLatitude,
    this.lastLongitude,
    this.stopLatitude,
    this.stopLongitude,
    this.currentDriveId,
  });
}
