import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/location_detail.dart';
import '../models/location_prediction.dart';

class LocationService {
  static const String _baseUrl = 'https://places.googleapis.com/v1';
  final String apiKey;

  LocationService({required this.apiKey});

  Future<LocationSuggestionResponse> getSuggestions({
    required String input,
    required double latitude,
    required double longitude,
    double radius = 5000.0,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/places:autocomplete'),
      headers: _buildHeaders(),
      body: jsonEncode({
        'input': input,
        'locationRestriction': {
          'circle': {
            'center': {'latitude': latitude, 'longitude': longitude},
            'radius': radius,
          },
        },
      }),
    );

    if (response.statusCode == 200) {
      return LocationSuggestionResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load suggestions: ${response.statusCode}');
    }
  }

  Future<LocationDetail> getPlaceDetails(String placeId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/places/$placeId')
          .replace(queryParameters: {
        'fields': 'location,formattedAddress',
        'key': apiKey,
      }),
      headers: _buildHeaders(),
    );

    if (response.statusCode == 200) {
      return LocationDetail.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load place details: ${response.statusCode}');
    }
  }

  Map<String, String> _buildHeaders() {
    return {
      'X-Goog-Api-Key': apiKey,
      'Content-Type': 'application/json',
      /*'X-Goog-FieldMask': 'suggestions.placePrediction.text.text,'
          'suggestions.queryPrediction.text.text,'
          'suggestions.placePrediction.placeId,'
          'formattedAddress,location',*/
    };
  }

  Future<String> reverseGeocode(double lat, double lng) async {
    final response = await http.get(
      Uri.parse('https://maps.googleapis.com/maps/api/geocode/json')
          .replace(queryParameters: {
        'latlng': '$lat,$lng',
        'key': apiKey,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        return data['results'][0]['formatted_address'];
      }
    }
    return "Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}";
  }

}