import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'measurement.dart';

class GeoJsonExporter {
  Map<String, double> calculateStatistics(
    String axis,
    List<double> values,
  ) {
    double minimum = values.first;
    double maximum = values.first;
    double sum = 0;

    for (double value in values) {
      if (value < minimum) {
        minimum = value;
      }

      if (value > maximum) {
        maximum = value;
      }

      sum += value;
    }

    return {
      'min_$axis': minimum,
      'max_$axis': maximum,
      'avg_$axis': sum / values.length,
    };
  }

  Future<Uri?> save(
    List<Measurement> measurements,
    String fileName,
  ) async {
    final features = measurements.map((measurement) {
      return {
        'type': 'Feature',
        'geometry': {
          'type': 'Point',
          'coordinates': [
            measurement.longitude,
            measurement.latitude,
          ],
        },
        'properties': {
          ...measurement.toJson(),
          'time': measurement.time.toUtc().toIso8601String(),
          'sample_count': measurement.samples.length,
          'is_simulation': measurement.isSimulation,
          ...calculateStatistics(
            'x',
            measurement.samples.map((s) => s.x).toList(),
          ),
          ...calculateStatistics(
            'y',
            measurement.samples.map((s) => s.y).toList(),
          ),
          ...calculateStatistics(
            'z',
            measurement.samples.map((s) => s.z).toList(),
          ),
        },
      };
    }).toList();

    final geoJson = {
      'type': 'FeatureCollection',
      'features': features,
    };

    final data = const JsonEncoder.withIndent('  ').convert(geoJson);

    return await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(utf8.encode(data)),
      mimeType: 'application/geo+json',
    );
  }
}