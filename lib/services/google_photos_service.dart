import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/child_photo.dart';

class GooglePhotosService extends ChangeNotifier {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'https://www.googleapis.com/auth/photoslibrary.readonly',
    ],
  );

  GoogleSignInAccount? _currentUser;
  List<ChildPhoto> _allPhotos = [];
  List<ChildPhoto> _selectedPhotos = [];
  bool _isConnected = false;
  bool _isLoading = false;

  GoogleSignInAccount? get currentUser => _currentUser;
  List<ChildPhoto> get allPhotos => _allPhotos;
  List<ChildPhoto> get selectedPhotos => _selectedPhotos;
  bool get isConnected => _isConnected;
  bool get isLoading => _isLoading;

  GooglePhotosService() {
    _initializeService();
  }

  Future<void> _initializeService() async {
    // Check if user was previously signed in
    _googleSignIn.onCurrentUserChanged.listen((account) {
      _currentUser = account;
      _isConnected = account != null;
      notifyListeners();
    });

    // Try to sign in silently
    try {
      await _googleSignIn.signInSilently();
      if (_currentUser != null) {
        await _loadSelectedPhotos();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Silent sign-in failed: $e');
      }
    }
  }

  // Sign in with Google
  Future<bool> signIn() async {
    try {
      _isLoading = true;
      notifyListeners();

      final account = await _googleSignIn.signIn();
      if (account != null) {
        _currentUser = account;
        _isConnected = true;
        if (kDebugMode) {
          print('✅ Google Photos connected: ${account.email}');
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Google sign-in error: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      _currentUser = null;
      _isConnected = false;
      _allPhotos.clear();
      _selectedPhotos.clear();
      
      // Clear saved photos
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('selected_child_photos');
      
      notifyListeners();
      if (kDebugMode) {
        print('✅ Google Photos disconnected');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sign-out error: $e');
      }
    }
  }

  // Fetch photos from Google Photos
  Future<void> fetchPhotos({int maxResults = 100}) async {
    if (_currentUser == null) {
      if (kDebugMode) {
        print('❌ No user signed in');
      }
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      final authHeaders = await _currentUser!.authHeaders;
      final response = await http.post(
        Uri.parse('https://photoslibrary.googleapis.com/v1/mediaItems:search'),
        headers: {
          ...authHeaders,
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'pageSize': maxResults,
          'filters': {
            'mediaTypeFilter': {
              'mediaTypes': ['PHOTO']
            }
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final mediaItems = data['mediaItems'] as List<dynamic>? ?? [];

        _allPhotos = mediaItems.map((item) {
          return ChildPhoto(
            id: item['id'] as String,
            url: item['baseUrl'] as String,
            thumbnailUrl: '${item['baseUrl']}=w400-h400',
            description: item['description'] as String?,
            dateTaken: item['mediaMetadata']?['creationTime'] != null
                ? DateTime.parse(item['mediaMetadata']['creationTime'] as String)
                : null,
          );
        }).toList();

        if (kDebugMode) {
          print('✅ Fetched ${_allPhotos.length} photos from Google Photos');
        }
      } else {
        if (kDebugMode) {
          print('❌ Failed to fetch photos: ${response.statusCode}');
          print('Response: ${response.body}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching photos: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle photo selection
  void togglePhotoSelection(String photoId) {
    final index = _allPhotos.indexWhere((photo) => photo.id == photoId);
    if (index != -1) {
      _allPhotos[index] = _allPhotos[index].copyWith(
        isSelected: !_allPhotos[index].isSelected,
      );
      
      // Update selected photos list
      _selectedPhotos = _allPhotos.where((photo) => photo.isSelected).toList();
      
      // Save to local storage
      _saveSelectedPhotos();
      
      notifyListeners();
      if (kDebugMode) {
        print('📸 Photo ${_allPhotos[index].isSelected ? "selected" : "deselected"}: ${_allPhotos[index].id}');
        print('Total selected photos: ${_selectedPhotos.length}');
      }
    }
  }

  // Save selected photos to local storage
  Future<void> _saveSelectedPhotos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final photosJson = _selectedPhotos.map((photo) => photo.toJson()).toList();
      await prefs.setString('selected_child_photos', json.encode(photosJson));
      if (kDebugMode) {
        print('💾 Saved ${_selectedPhotos.length} selected photos to storage');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error saving selected photos: $e');
      }
    }
  }

  // Load selected photos from local storage
  Future<void> _loadSelectedPhotos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final photosJsonString = prefs.getString('selected_child_photos');
      
      if (photosJsonString != null) {
        final photosJson = json.decode(photosJsonString) as List<dynamic>;
        _selectedPhotos = photosJson
            .map((json) => ChildPhoto.fromJson(json as Map<String, dynamic>))
            .toList();
        
        if (kDebugMode) {
          print('📂 Loaded ${_selectedPhotos.length} selected photos from storage');
        }
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error loading selected photos: $e');
      }
    }
  }

  // Get a random photo from selected photos
  ChildPhoto? getRandomPhoto() {
    if (_selectedPhotos.isEmpty) {
      return null;
    }
    final random = Random();
    return _selectedPhotos[random.nextInt(_selectedPhotos.length)];
  }

  // Clear all selected photos
  Future<void> clearSelectedPhotos() async {
    _selectedPhotos.clear();
    _allPhotos = _allPhotos.map((photo) => photo.copyWith(isSelected: false)).toList();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('selected_child_photos');
    
    notifyListeners();
    if (kDebugMode) {
      print('🗑️ Cleared all selected photos');
    }
  }
}
