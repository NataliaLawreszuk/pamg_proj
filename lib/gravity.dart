import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class GravitySample {
  final double x;
  final double y;
  final double z;
  final String source;

  const GravitySample(this.x, this.y, this.z, this.source);
}

class GravitySensor {
  static const channel = MethodChannel('geograv/gravity');

  Future<GravitySample> read(int index) async {
    if (kIsWeb) {
      const samples = [
        [0.02, 0.04, 9.81],
        [0.03, 0.02, 9.80],
        [0.01, 0.03, 9.82],
        [0.02, 0.01, 9.79],
        [0.04, 0.02, 9.81],
      ];

      return GravitySample(
        samples[index][0],
        samples[index][1],
        samples[index][2],
        'simulation',
      );
    }

    final data = await channel.invokeMapMethod<String, dynamic>(
      'sample',
    );

    if (data == null) {
      throw Exception('Brak danych z czujnika');
    }

    return GravitySample(
      (data['x'] as num).toDouble(),
      (data['y'] as num).toDouble(),
      (data['z'] as num).toDouble(),
      data['source'] as String,
    );
  }
}