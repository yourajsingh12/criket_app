class LocationPrediction {
  final String placeId;
  final String text;

  LocationPrediction({
    required this.placeId,
    required this.text,
  });

  factory LocationPrediction.fromJson(Map<String, dynamic> json) {
    final prediction = json['placePrediction'] ?? json['queryPrediction'];
    return LocationPrediction(
      placeId: prediction['placeId'],
      text: prediction['text']['text'],
    );
  }
}

// location_suggestion_response.dart
class LocationSuggestionResponse {
  final List<LocationPrediction> suggestions;

  LocationSuggestionResponse({
    required this.suggestions,
  });

  factory LocationSuggestionResponse.fromJson(Map<String, dynamic> json) {
    final suggestions = (json['suggestions'] as List)
        .map((item) => LocationPrediction.fromJson(item))
        .toList();
    return LocationSuggestionResponse(suggestions: suggestions);
  }
}