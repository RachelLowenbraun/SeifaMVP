import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/drive_state.dart';
import '../models/app_settings.dart';
import 'database_service.dart';

class LocationService extends ChangeNotifier {
  Position? _currentPosition;
  DriveStateModel _driveState = DriveStateModel();
  AppSettings _settings = DatabaseService.getSettings();
  
  Position? get currentPosition => _currentPosition;
  DriveStateModel get driveState => _driveState;
  
  // Initialize location services
  Future<bool> initialize() async {
    // Request location permission
    final permission = await Permission.location.request();
    if (!permission.isGranted) {
      return false;
    }
    
    // Request activity recognition permission (for motion detection)
    await Permission.activityRecognition.request();
    
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }
    
    return true;
  }
  
  // Start monitoring location and speed
  Future<void> startMonitoring() async {
    // Get initial position immediately
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _processLocation(_currentPosition!);
      notifyListeners();
      
      if (kDebugMode) {
        debugPrint('Initial position obtained: ${_currentPosition?.latitude}, ${_currentPosition?.longitude}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to get initial position: $e');
      }
    }
    
    // Then start continuous monitoring
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );
    
    Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (Position position) {
        _currentPosition = position;
        _processLocation(position);
        notifyListeners();
      },
      onError: (error) {
        if (kDebugMode) {
          debugPrint('Location error: $error');
        }
      },
    );
  }
  
  // Process location updates
  void _processLocation(Position position) {
    _driveState.currentSpeed = position.speed * 3.6; // Convert m/s to km/h
    _driveState.lastLatitude = position.latitude;
    _driveState.lastLongitude = position.longitude;
    _driveState.lastSpeedCheck = DateTime.now();
    
    if (kDebugMode) {
      debugPrint('Location update: Speed = ${_driveState.currentSpeed?.toStringAsFixed(1)} km/h, Threshold = ${_settings.minDrivingSpeed} km/h, State = ${_driveState.currentState}');
    }
    
    // Check if driving speed threshold is met
    if (_driveState.currentState == DriveState.idle) {
      if (_driveState.currentSpeed! >= _settings.minDrivingSpeed) {
        _driveState.currentState = DriveState.detecting;
        _driveState.stateStartTime = DateTime.now();
        if (kDebugMode) {
          debugPrint('⚠️ SPEED ALERT: Driving detected! Speed ${_driveState.currentSpeed?.toStringAsFixed(1)} km/h exceeds threshold ${_settings.minDrivingSpeed} km/h');
        }
        notifyListeners();
      }
    } else if (_driveState.currentState == DriveState.detecting) {
      // Continue detecting - check if speed drops below threshold
      if (_driveState.currentSpeed! < _settings.minDrivingSpeed) {
        if (kDebugMode) {
          debugPrint('Speed dropped below threshold - returning to idle state');
        }
        _driveState.currentState = DriveState.idle;
        _driveState.stateStartTime = null;
        notifyListeners();
      }
    }
  }
  
  // Calculate distance between two points
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
  
  // Check if user is walking away from stopped location
  bool isWalkingAway() {
    if (_driveState.stopLatitude == null || _driveState.stopLongitude == null) {
      return false;
    }
    
    if (_currentPosition == null) {
      return false;
    }
    
    double distance = calculateDistance(
      _driveState.stopLatitude!,
      _driveState.stopLongitude!,
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );
    
    // Check if walking speed (< 10 km/h) and moved more than threshold
    bool isWalkingSpeed = (_driveState.currentSpeed ?? 0) < 10;
    bool movedEnough = distance >= _settings.walkingDistanceThreshold;
    
    return isWalkingSpeed && movedEnough;
  }
  
  // Update drive state
  void updateDriveState(DriveState newState) {
    _driveState.currentState = newState;
    _driveState.stateStartTime = DateTime.now();
    notifyListeners();
  }
  
  // Save stop location
  void saveStopLocation() {
    if (_currentPosition != null) {
      _driveState.stopLatitude = _currentPosition!.latitude;
      _driveState.stopLongitude = _currentPosition!.longitude;
      notifyListeners();
    }
  }
  
  // Get current location as string
  String getCurrentLocationString() {
    if (_currentPosition == null) {
      return 'Unknown location';
    }
    return '${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}';
  }
  
  // Refresh settings
  void refreshSettings() {
    _settings = DatabaseService.getSettings();
    notifyListeners();
  }
}
