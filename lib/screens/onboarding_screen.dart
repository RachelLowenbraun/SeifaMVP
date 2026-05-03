import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import '../services/database_service.dart';
import '../widgets/add_contact_dialog.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  bool _locationGranted = false;
  bool _activityGranted = false;
  bool _phoneGranted = false;
  bool _notificationGranted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildWelcomePage(),
                  _buildPermissionsPage(),
                  _buildEmergencyContactsPage(),
                  _buildReadyPage(),
                ],
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shield,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Welcome to GoTether',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Keep your children safe in vehicles with intelligent monitoring and automatic alerts',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          _buildFeatureItem(
            Icons.location_on,
            'Automatic Drive Detection',
            'Detects when you start driving automatically',
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            Icons.notifications_active,
            'Smart Alerts',
            'Escalating notifications if child is left in car',
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            Icons.contacts,
            'Emergency Contacts',
            'Automatically calls your emergency contacts',
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Theme.of(context).colorScheme.secondary),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionsPage() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Icon(
              Icons.security,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 32),
            Text(
              'Grant Permissions',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'GoTether needs these permissions to protect your child',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            _buildPermissionItem(
              Icons.location_on,
              'Location',
              'Track your location and detect driving',
              _locationGranted,
              _requestLocationPermission,
            ),
            const SizedBox(height: 16),
            _buildPermissionItem(
              Icons.directions_walk,
              'Activity Recognition',
              'Detect when you stop driving and start walking',
              _activityGranted,
              _requestActivityPermission,
            ),
            const SizedBox(height: 16),
            _buildPermissionItem(
              Icons.phone,
              'Phone',
              'Call emergency contacts automatically',
              _phoneGranted,
              _requestPhonePermission,
            ),
            const SizedBox(height: 16),
            _buildPermissionItem(
              Icons.notifications,
              'Notifications',
              'Show critical safety alerts',
              _notificationGranted,
              _requestNotificationPermission,
            ),
            const SizedBox(height: 32),
            if (!_allPermissionsGranted())
              ElevatedButton.icon(
                onPressed: _requestAllPermissions,
                icon: const Icon(Icons.check_circle),
                label: const Text('Grant All Permissions'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            const SizedBox(height: 100), // Extra space to ensure content is above bottom bar
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionItem(
    IconData icon,
    String title,
    String description,
    bool granted,
    VoidCallback onRequest,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(
              icon,
              color: granted ? Colors.green : Colors.grey,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            granted
                ? const Icon(Icons.check_circle, color: Colors.green, size: 32)
                : ElevatedButton(
                    onPressed: onRequest,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Grant'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContactsPage() {
    final contacts = DatabaseService.getContacts();
    
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.contact_phone,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            'Add Emergency Contacts',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Add at least 2 emergency contacts who will be notified if something goes wrong',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          
          // Contact list or empty state
          Expanded(
            child: contacts.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Card(
                        color: Colors.orange.withValues(alpha: 0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              const Icon(Icons.warning, color: Colors.orange, size: 48),
                              const SizedBox(height: 16),
                              Text(
                                'No emergency contacts added yet',
                                style: TextStyle(
                                  color: Colors.orange[800],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Minimum 2 required',
                                style: TextStyle(color: Colors.orange[700]),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: contacts.length,
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            child: Text(
                              contact.name[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(contact.name),
                          subtitle: Text(contact.phoneNumber),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  DatabaseService.deleteContact(contact.id);
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          const SizedBox(height: 24),
          
          // Add contact button
          ElevatedButton.icon(
            onPressed: _addContactInline,
            icon: const Icon(Icons.add),
            label: Text(contacts.isEmpty ? 'Add First Contact' : 'Add Another Contact'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              minimumSize: const Size(double.infinity, 56),
            ),
          ),
          
          if (contacts.length >= 2) ...[
            const SizedBox(height: 12),
            Text(
              '✅ ${contacts.length} contacts added - Ready to continue!',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  
  void _addContactInline() {
    showDialog(
      context: context,
      builder: (context) => AddContactDialog(
        onSave: (contact) {
          DatabaseService.addContact(contact);
          setState(() {});
        },
        contactCount: DatabaseService.getContacts().length,
      ),
    );
  }

  Widget _buildReadyPage() {
    final allPermissions = _allPermissionsGranted();
    final contactCount = DatabaseService.getContacts().length;
    final hasEnoughContacts = contactCount >= 2;
    
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _canFinish() ? Icons.check_circle : Icons.warning,
            size: 100,
            color: _canFinish() ? Colors.green : Colors.orange,
          ),
          const SizedBox(height: 32),
          Text(
            _canFinish() ? 'All Set!' : 'Almost There!',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _canFinish() ? Colors.green : Colors.orange,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _canFinish() 
                ? 'GoTether is ready to protect your children'
                : 'Please complete the remaining steps',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          
          // Permissions status with quick action
          Card(
            color: allPermissions 
                ? Colors.green.withValues(alpha: 0.1) 
                : Colors.orange.withValues(alpha: 0.1),
            child: InkWell(
              onTap: allPermissions ? null : () {
                _pageController.animateToPage(
                  1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.security,
                      color: allPermissions ? Colors.green : Colors.orange,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Permissions',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            allPermissions 
                                ? 'All required permissions enabled' 
                                : 'Some permissions missing - Tap to fix',
                            style: TextStyle(
                              color: allPermissions ? Colors.green[700] : Colors.orange[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      allPermissions ? Icons.check_circle : Icons.arrow_forward,
                      color: allPermissions ? Colors.green : Colors.orange,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Contacts status with quick action
          Card(
            color: hasEnoughContacts 
                ? Colors.green.withValues(alpha: 0.1) 
                : Colors.orange.withValues(alpha: 0.1),
            child: InkWell(
              onTap: hasEnoughContacts ? null : () {
                _pageController.animateToPage(
                  2,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.contacts,
                      color: hasEnoughContacts ? Colors.green : Colors.orange,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency Contacts',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            hasEnoughContacts
                                ? '$contactCount contacts added'
                                : '$contactCount contacts - Need at least 2. Tap to add',
                            style: TextStyle(
                              color: hasEnoughContacts ? Colors.green[700] : Colors.orange[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      hasEnoughContacts ? Icons.check_circle : Icons.arrow_forward,
                      color: hasEnoughContacts ? Colors.green : Colors.orange,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: _canFinish() ? _finishOnboarding : null,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Start Using GoTether'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              textStyle: const TextStyle(fontSize: 18),
              minimumSize: const Size(double.infinity, 60),
            ),
          ),
          if (!_canFinish())
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                'Complete all steps above to continue',
                style: TextStyle(
                  color: Colors.orange[700],
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReadyItem(IconData icon, String title, String subtitle, bool completed) {
    return Card(
      child: ListTile(
        leading: Icon(
          icon,
          color: completed ? Colors.green : Colors.orange,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          completed ? Icons.check_circle : Icons.warning,
          color: completed ? Colors.green : Colors.orange,
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            TextButton(
              onPressed: () {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: const Text('Back'),
            )
          else
            const SizedBox.shrink(),
          Row(
            children: List.generate(
              4,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          if (_currentPage < 3)
            ElevatedButton(
              onPressed: () {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: const Text('Next'),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  // Permission handlers
  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    setState(() {
      _locationGranted = status.isGranted;
    });
    
    if (status.isGranted) {
      // Also request background location
      await Permission.locationAlways.request();
    }
  }

  Future<void> _requestActivityPermission() async {
    final status = await Permission.activityRecognition.request();
    setState(() {
      _activityGranted = status.isGranted;
    });
  }

  Future<void> _requestPhonePermission() async {
    final status = await Permission.phone.request();
    setState(() {
      _phoneGranted = status.isGranted;
    });
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.request();
    setState(() {
      _notificationGranted = status.isGranted;
    });
  }

  Future<void> _requestAllPermissions() async {
    await _requestLocationPermission();
    await _requestActivityPermission();
    await _requestPhonePermission();
    await _requestNotificationPermission();
  }

  bool _allPermissionsGranted() {
    return _locationGranted && _activityGranted && _phoneGranted && _notificationGranted;
  }

  bool _canFinish() {
    return _allPermissionsGranted() && DatabaseService.getContacts().length >= 2;
  }

  void _goToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    ).then((_) => setState(() {}));
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
