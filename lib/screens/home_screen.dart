import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/location_service.dart';
import '../services/alert_service.dart';
import '../services/database_service.dart';
import '../services/google_photos_service.dart';
import '../models/drive_state.dart';
import '../models/drive_history.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showInitialAlert = false;
  DateTime? _alertStartTime;
  bool _timerStarted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer2<LocationService, AlertService>(
          builder: (context, locationService, alertService, child) {
            final driveState = locationService.driveState;
            
            // Check if we need to show initial alert (after 60 seconds of driving)
            if (driveState.currentState == DriveState.detecting) {
              if (!_timerStarted && _alertStartTime == null) {
                _alertStartTime = driveState.stateStartTime;
                _timerStarted = true;
                
                if (kDebugMode) {
                  debugPrint('Speed alert: Started 60-second timer. Speed: ${driveState.currentSpeed?.toStringAsFixed(1)} km/h');
                }
                
                Future.delayed(const Duration(seconds: 60), () {
                  if (mounted && driveState.currentState == DriveState.detecting) {
                    setState(() {
                      _showInitialAlert = true;
                    });
                    if (kDebugMode) {
                      debugPrint('Speed alert: 60 seconds elapsed - showing alert dialog');
                    }
                  }
                });
              }
            } else {
              // Reset timer when state changes from detecting
              if (_timerStarted && driveState.currentState != DriveState.detecting) {
                _alertStartTime = null;
                _timerStarted = false;
                _showInitialAlert = false;
                if (kDebugMode) {
                  debugPrint('Speed alert: Timer reset - state changed to ${driveState.currentState}');
                }
              }
            }
            
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    _buildHeader(context),
                    const SizedBox(height: 24),
                    
                    // Status Card
                    _buildStatusCard(context, driveState),
                    const SizedBox(height: 24),
                    
                    // Main Action Buttons
                    if (_showInitialAlert)
                      _buildInitialAlertDialog(context, locationService)
                    else if (driveState.currentState == DriveState.idle ||
                        driveState.currentState == DriveState.snoozed)
                      _buildIdleState(context, locationService)
                    else if (driveState.currentState == DriveState.detecting)
                      _buildDetectingState(context, locationService)
                    else if (driveState.currentState == DriveState.drivingWithChild ||
                        driveState.currentState == DriveState.drivingAlone)
                      _buildDrivingState(context, driveState)
                    else if (driveState.currentState == DriveState.alerting ||
                        driveState.currentState == DriveState.escalating)
                      _buildAlertingState(context, alertService, locationService),
                    
                    const SizedBox(height: 24),
                    
                    // Quick Stats
                    _buildQuickStats(context),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.shield,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Seifa',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusCard(BuildContext context, DriveStateModel driveState) {
    String statusText;
    IconData statusIcon;
    Color statusColor;
    
    switch (driveState.currentState) {
      case DriveState.idle:
        statusText = 'Monitoring Active';
        statusIcon = Icons.radar;
        statusColor = Colors.green;
        break;
      case DriveState.detecting:
        statusText = 'Driving Detected';
        statusIcon = Icons.directions_car;
        statusColor = Colors.orange;
        break;
      case DriveState.drivingWithChild:
        statusText = 'Driving with Child';
        statusIcon = Icons.child_care;
        statusColor = Colors.blue;
        break;
      case DriveState.drivingAlone:
        statusText = 'Driving Alone';
        statusIcon = Icons.person;
        statusColor = Colors.green;
        break;
      case DriveState.snoozed:
        statusText = 'Snoozed';
        statusIcon = Icons.snooze;
        statusColor = Colors.grey;
        break;
      case DriveState.alerting:
        statusText = 'Alert Active';
        statusIcon = Icons.warning;
        statusColor = Colors.red;
        break;
      default:
        statusText = 'Ready';
        statusIcon = Icons.check_circle;
        statusColor = Colors.green;
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(statusIcon, color: statusColor, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusText,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Speed: ${(driveState.currentSpeed ?? 0).toStringAsFixed(1)} km/h',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialAlertDialog(BuildContext context, LocationService locationService) {
    return Consumer<GooglePhotosService>(
      builder: (context, photosService, child) {
        final randomPhoto = photosService.getRandomPhoto();
        
        return Card(
          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Display random child photo if available
                if (randomPhoto != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: randomPhoto.url,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.error, color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Is your child safe?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                  ),
                  const SizedBox(height: 8),
                ],
                Icon(
                  Icons.notification_important,
                  size: randomPhoto != null ? 40 : 48,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Are you driving?',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _onDrivingWithChild(context, locationService),
                  icon: const Icon(Icons.child_care),
                  label: const Text('Driving with Child'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _onDrivingAlone(context, locationService),
                  icon: const Icon(Icons.person),
                  label: const Text('Driving Alone'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _onNotDriving(context, locationService),
                  icon: const Icon(Icons.close),
                  label: const Text('Not Driving (Snooze)'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIdleState(BuildContext context, LocationService locationService) {
    // Check if location service is ready
    final bool isLocationReady = locationService.currentPosition != null;
    
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Icon(
                  Icons.directions_car,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Manual Start',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  isLocationReady
                      ? 'Start a drive manually or wait for automatic detection'
                      : 'Getting your location...',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (!isLocationReady) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Please ensure location permissions are enabled',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.orange,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const CircularProgressIndicator(),
                ],
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: isLocationReady
                      ? () {
                          setState(() {
                            _showInitialAlert = true;
                          });
                        }
                      : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Drive'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    disabledBackgroundColor: Colors.grey,
                    disabledForegroundColor: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetectingState(BuildContext context, LocationService locationService) {
    return Card(
      color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(
              Icons.directions_car,
              size: 64,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Driving Detected',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Waiting for confirmation...',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Alert will show in 60 seconds',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.orange,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrivingState(BuildContext context, DriveStateModel driveState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(
              driveState.currentState == DriveState.drivingWithChild
                  ? Icons.child_care
                  : Icons.person,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              driveState.currentState == DriveState.drivingWithChild
                  ? 'Driving with Child'
                  : 'Driving Alone',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Monitoring your drive...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _onEndDrive(context),
              icon: const Icon(Icons.stop),
              label: const Text('End Drive Manually'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertingState(
    BuildContext context,
    AlertService alertService,
    LocationService locationService,
  ) {
    return Card(
      color: Colors.red.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(
              Icons.warning,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Child Safety Check',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please confirm the child is safe',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Escalation Level: ${alertService.escalationLevel + 1}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _onChildSafe(context, alertService, locationService),
              icon: const Icon(Icons.check_circle),
              label: const Text('Child Safe'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _onEndDriveFromAlert(context, alertService, locationService),
              icon: const Icon(Icons.close),
              label: const Text('End Drive'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    final history = DatabaseService.getHistory(limit: 10);
    final totalDrives = history.length;
    final drivesWithChild = history.where((d) => d.hadChild).length;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Stats',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  Icons.directions_car,
                  totalDrives.toString(),
                  'Total Drives',
                ),
                _buildStatItem(
                  context,
                  Icons.child_care,
                  drivesWithChild.toString(),
                  'With Child',
                ),
                _buildStatItem(
                  context,
                  Icons.check_circle,
                  (totalDrives - history.where((d) => d.hadAlert).length).toString(),
                  'No Alerts',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  // Action handlers
  void _onDrivingWithChild(BuildContext context, LocationService locationService) {
    final position = locationService.currentPosition;
    
    // Verify location is available
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location not available. Please wait and try again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }
    
    setState(() {
      _showInitialAlert = false;
      _alertStartTime = null;
    });
    
    locationService.updateDriveState(DriveState.drivingWithChild);
    
    // Create new drive history entry
    final driveId = const Uuid().v4();
    final drive = DriveHistory(
      id: driveId,
      startTime: DateTime.now(),
      startLatitude: position.latitude,
      startLongitude: position.longitude,
      hadChild: true,
    );
    
    DatabaseService.saveDrive(drive);
    locationService.driveState.currentDriveId = driveId;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Drive started - Monitoring for child safety'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onDrivingAlone(BuildContext context, LocationService locationService) {
    final position = locationService.currentPosition;
    
    // Verify location is available
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location not available. Please wait and try again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }
    
    setState(() {
      _showInitialAlert = false;
      _alertStartTime = null;
    });
    
    locationService.updateDriveState(DriveState.drivingAlone);
    
    // Create drive history entry
    final driveId = const Uuid().v4();
    final drive = DriveHistory(
      id: driveId,
      startTime: DateTime.now(),
      startLatitude: position.latitude,
      startLongitude: position.longitude,
      hadChild: false,
    );
    
    DatabaseService.saveDrive(drive);
    locationService.driveState.currentDriveId = driveId;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Drive started - No child monitoring'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onNotDriving(BuildContext context, LocationService locationService) {
    setState(() {
      _showInitialAlert = false;
      _alertStartTime = null;
    });
    
    locationService.updateDriveState(DriveState.snoozed);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('App snoozed - Will reactivate automatically'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onEndDrive(BuildContext context) {
    final locationService = context.read<LocationService>();
    
    // Update drive history
    final driveId = locationService.driveState.currentDriveId;
    if (driveId != null) {
      final drive = DatabaseService.getCurrentDrive(driveId);
      if (drive != null) {
        drive.endTime = DateTime.now();
        if (locationService.currentPosition != null) {
          drive.endLatitude = locationService.currentPosition!.latitude;
          drive.endLongitude = locationService.currentPosition!.longitude;
        }
        drive.durationMinutes = drive.calculateDuration();
        DatabaseService.updateDrive(drive);
      }
    }
    
    locationService.updateDriveState(DriveState.idle);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Drive ended'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onChildSafe(
    BuildContext context,
    AlertService alertService,
    LocationService locationService,
  ) {
    alertService.stopEscalation();
    
    // Update drive history
    final driveId = locationService.driveState.currentDriveId;
    if (driveId != null) {
      final drive = DatabaseService.getCurrentDrive(driveId);
      if (drive != null) {
        drive.wasChildSafe = true;
        drive.endTime = DateTime.now();
        if (locationService.currentPosition != null) {
          drive.endLatitude = locationService.currentPosition!.latitude;
          drive.endLongitude = locationService.currentPosition!.longitude;
        }
        drive.durationMinutes = drive.calculateDuration();
        DatabaseService.updateDrive(drive);
      }
    }
    
    locationService.updateDriveState(DriveState.idle);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you! Child is safe'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onEndDriveFromAlert(
    BuildContext context,
    AlertService alertService,
    LocationService locationService,
  ) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm End Drive'),
        content: const Text(
          'Are you sure the drive ended without checking for child?\n\n'
          'This will escalate to emergency contacts if not cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              
              // Mark as potential emergency
              final driveId = locationService.driveState.currentDriveId;
              if (driveId != null) {
                final drive = DatabaseService.getCurrentDrive(driveId);
                if (drive != null) {
                  drive.hadAlert = true;
                  drive.hadEmergency = true;
                  drive.endTime = DateTime.now();
                  DatabaseService.updateDrive(drive);
                }
              }
              
              // Continue escalation
              if (!alertService.isEscalating) {
                alertService.startEscalation();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
