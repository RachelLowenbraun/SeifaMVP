import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/drive_state.dart';
import '../models/app_settings.dart';

class PlacesService {
  // Note: In production, use a proper API key management system
  // For now, this is a placeholder. Users will need to add their own Google Places API key
  static const String _apiKey = 'YOUR_GOOGLE_PLACES_API_KEY';
  
  // Detect location type based on nearby places
  Future<LocationType> detectLocationType(double latitude, double longitude) async {
    // If no API key configured, return unknown
    if (_apiKey == 'YOUR_GOOGLE_PLACES_API_KEY') {
      if (kDebugMode) {
        debugPrint('Google Places API key not configured');
      }
      return LocationType.regular;
    }
    
    try {
      // Search for nearby places within 50 meters
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
        '?location=$latitude,$longitude'
        '&radius=50'
        '&key=$_apiKey'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;
        
        if (results.isEmpty) {
          return LocationType.regular;
        }
        
        // Check place types in priority order
        for (var place in results) {
          final types = place['types'] as List;
          
          // Gas station
          if (types.contains('gas_station') || types.contains('petrol_station')) {
            return LocationType.gasStation;
          }
          
          // Hospital
          if (types.contains('hospital') || 
              types.contains('doctor') || 
              types.contains('clinic')) {
            return LocationType.hospital;
          }
          
          // Shopping mall
          if (types.contains('shopping_mall') || 
              types.contains('department_store')) {
            return LocationType.shoppingMall;
          }
          
          // Parking lot
          if (types.contains('parking')) {
            return LocationType.parkingLot;
          }
        }
        
        return LocationType.regular;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Places API error: $e');
      }
    }
    
    return LocationType.regular;
  }
  
  // Get wait time based on location type
  int getWaitTimeForLocation(LocationType locationType, AppSettings settings) {
    switch (locationType) {
      case LocationType.gasStation:
        return settings.gasStationWaitTime;
      case LocationType.parkingLot:
      case LocationType.shoppingMall:
      case LocationType.hospital:
        return settings.parkingLotWaitTime;
      case LocationType.regular:
      case LocationType.unknown:
        return settings.regularStopWaitTime;
    }
  }
  
  // Get location type name
  String getLocationTypeName(LocationType locationType) {
    switch (locationType) {
      case LocationType.gasStation:
        return 'Gas Station';
      case LocationType.parkingLot:
        return 'Parking Lot';
      case LocationType.shoppingMall:
        return 'Shopping Mall';
      case LocationType.hospital:
        return 'Hospital';
      case LocationType.regular:
        return 'Regular Location';
      case LocationType.unknown:
        return 'Unknown Location';
    }
  }
}
