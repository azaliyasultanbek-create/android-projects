class DiaryEntry {
  final String id;
  final String caption;
  final String photoPath;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double accuracy;
  DiaryEntry({
    required this.id,
    required this.caption,
    required this.photoPath,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
  });
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'caption': caption,
      'photoPath': photoPath,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
    };
  }
  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'],
      caption: json['caption'],
      photoPath: json['photoPath'],
      timestamp: DateTime.parse(json['timestamp']),
      latitude: json['latitude'],
      longitude: json['longitude'],
      accuracy: json['accuracy'],
    );
  }
}
