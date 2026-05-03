import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../models/drive_history.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drive History'),
      ),
      body: _buildHistoryList(),
    );
  }

  Widget _buildHistoryList() {
    final history = DatabaseService.getHistory();
    
    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No drive history yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your drives will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final drive = history[index];
        return _buildHistoryCard(context, drive);
      },
    );
  }

  Widget _buildHistoryCard(BuildContext context, DriveHistory drive) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: () => _showDriveDetails(context, drive),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: drive.hadChild
                          ? Colors.blue.withValues(alpha: 0.1)
                          : Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      drive.hadChild ? Icons.child_care : Icons.person,
                      color: drive.hadChild ? Colors.blue : Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          drive.hadChild ? 'Driving with Child' : 'Driving Alone',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          dateFormat.format(drive.startTime),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (drive.hadAlert)
                    Icon(Icons.warning, color: Colors.orange, size: 20),
                  if (drive.hadEmergency)
                    Icon(Icons.error, color: Colors.red, size: 20),
                  if (drive.wasChildSafe)
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${timeFormat.format(drive.startTime)} - ${drive.endTime != null ? timeFormat.format(drive.endTime!) : "Ongoing"}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  if (drive.durationMinutes != null)
                    Text(
                      '${drive.durationMinutes} min',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDriveDetails(BuildContext context, DriveHistory drive) {
    final dateFormat = DateFormat('MMM dd, yyyy hh:mm a');
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: drive.hadChild
                            ? Colors.blue.withValues(alpha: 0.1)
                            : Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        drive.hadChild ? Icons.child_care : Icons.person,
                        color: drive.hadChild ? Colors.blue : Colors.green,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        drive.hadChild ? 'Drive with Child' : 'Drive Alone',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildDetailRow(
                  context,
                  Icons.calendar_today,
                  'Start Time',
                  dateFormat.format(drive.startTime),
                ),
                if (drive.endTime != null) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    context,
                    Icons.event_available,
                    'End Time',
                    dateFormat.format(drive.endTime!),
                  ),
                ],
                if (drive.durationMinutes != null) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    context,
                    Icons.timer,
                    'Duration',
                    '${drive.durationMinutes} minutes',
                  ),
                ],
                const SizedBox(height: 12),
                _buildDetailRow(
                  context,
                  Icons.location_on,
                  'Start Location',
                  '${drive.startLatitude.toStringAsFixed(6)}, ${drive.startLongitude.toStringAsFixed(6)}',
                ),
                if (drive.endLatitude != null && drive.endLongitude != null) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    context,
                    Icons.location_off,
                    'End Location',
                    '${drive.endLatitude!.toStringAsFixed(6)}, ${drive.endLongitude!.toStringAsFixed(6)}',
                  ),
                ],
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                _buildStatusChip(
                  context,
                  drive.wasChildSafe ? Icons.check_circle : Icons.help,
                  drive.wasChildSafe ? 'Child Safe' : 'Status Unknown',
                  drive.wasChildSafe ? Colors.green : Colors.grey,
                ),
                if (drive.hadAlert) ...[
                  const SizedBox(height: 8),
                  _buildStatusChip(
                    context,
                    Icons.warning,
                    'Had Alert',
                    Colors.orange,
                  ),
                ],
                if (drive.hadEmergency) ...[
                  const SizedBox(height: 8),
                  _buildStatusChip(
                    context,
                    Icons.error,
                    'Emergency Escalation',
                    Colors.red,
                  ),
                ],
                if (drive.notes != null) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Notes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    drive.notes!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
