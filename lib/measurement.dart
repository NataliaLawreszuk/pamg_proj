import 'gravity.dart';

class Measurement {
  final DateTime time;
  final double latitude;
  final double longitude;
  final double accuracy;
  final List<GravitySample> samples;

  Measurement({
    required this.time,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.samples,
  });

  bool get isSimulation =>
      samples.any((sample) => sample.source == 'simulation');

  Map<String, dynamic> toJson() {
    return {
      'time': time.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'samples': samples.map((sample) {
        return {
          'x': sample.x,
          'y': sample.y,
          'z': sample.z,
          'source': sample.source,
        };
      }).toList(),
    };
  }

  factory Measurement.fromJson(Map<String, dynamic> json) {
    return Measurement(
      time: DateTime.parse(json['time']),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num).toDouble(),
      samples: (json['samples'] as List).map((sample) {
        return GravitySample(
          (sample['x'] as num).toDouble(),
          (sample['y'] as num).toDouble(),
          (sample['z'] as num).toDouble(),
          sample['source'] as String,
        );
      }).toList(),
    );
  }
}