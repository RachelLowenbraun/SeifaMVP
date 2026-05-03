import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/google_photos_service.dart';
import '../models/child_photo.dart';

class GooglePhotosSetupScreen extends StatefulWidget {
  const GooglePhotosSetupScreen({super.key});

  @override
  State<GooglePhotosSetupScreen> createState() => _GooglePhotosSetupScreenState();
}

class _GooglePhotosSetupScreenState extends State<GooglePhotosSetupScreen> {
  @override
  void initState() {
    super.initState();
    _checkAndFetchPhotos();
  }

  Future<void> _checkAndFetchPhotos() async {
    final photosService = context.read<GooglePhotosService>();
    if (photosService.isConnected && photosService.allPhotos.isEmpty) {
      await photosService.fetchPhotos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Photos'),
        actions: [
          Consumer<GooglePhotosService>(
            builder: (context, photosService, child) {
              if (photosService.isConnected) {
                return IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Disconnect',
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Disconnect Google Photos?'),
                        content: const Text(
                          'This will remove all selected photos. You can reconnect anytime.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Disconnect'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true && mounted) {
                      await photosService.signOut();
                      if (mounted) {
                        Navigator.pop(context);
                      }
                    }
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<GooglePhotosService>(
        builder: (context, photosService, child) {
          if (!photosService.isConnected) {
            return _buildConnectView(photosService);
          }

          if (photosService.isLoading && photosService.allPhotos.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading your photos...'),
                ],
              ),
            );
          }

          return _buildPhotoSelectionView(photosService);
        },
      ),
    );
  }

  Widget _buildConnectView(GooglePhotosService photosService) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.photo_library,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Connect Google Photos',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Add photos of your child to make alerts more personal and emotional',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            _buildFeatureItem(
              Icons.child_care,
              'Personal Touch',
              'See photos of your child during alerts',
            ),
            const SizedBox(height: 16),
            _buildFeatureItem(
              Icons.shuffle,
              'Random Display',
              'Different photo shown each time',
            ),
            const SizedBox(height: 16),
            _buildFeatureItem(
              Icons.security,
              'Secure & Private',
              'Your photos stay on your device',
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: photosService.isLoading
                  ? null
                  : () async {
                      final success = await photosService.signIn();
                      if (success && mounted) {
                        await photosService.fetchPhotos();
                      }
                    },
              icon: photosService.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login),
              label: Text(photosService.isLoading ? 'Connecting...' : 'Connect Google Photos'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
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

  Widget _buildPhotoSelectionView(GooglePhotosService photosService) {
    final selectedCount = photosService.selectedPhotos.length;
    
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Select photos of your child. These will appear randomly in alerts.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$selectedCount photo${selectedCount != 1 ? 's' : ''} selected',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (selectedCount > 0)
                    TextButton.icon(
                      onPressed: () {
                        photosService.clearSelectedPhotos();
                      },
                      icon: const Icon(Icons.clear_all, size: 18),
                      label: const Text('Clear All'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: photosService.allPhotos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No photos found',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try refreshing or check your Google Photos',
                        style: TextStyle(
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => photosService.fetchPhotos(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: photosService.allPhotos.length,
                  itemBuilder: (context, index) {
                    final photo = photosService.allPhotos[index];
                    return _buildPhotoTile(photo, photosService);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPhotoTile(ChildPhoto photo, GooglePhotosService photosService) {
    return GestureDetector(
      onTap: () {
        photosService.togglePhotoSelection(photo.id);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: photo.thumbnailUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Colors.grey[300],
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.error, color: Colors.red),
              ),
            ),
          ),
          if (photo.isSelected)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3,
                ),
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
