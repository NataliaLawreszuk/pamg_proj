import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'measurement.dart';

class MeasurementStore {
  final preferences = SharedPreferencesAsync();

  static const key = 'geograv_measurements';

  Future<void> save(List<Measurement> measurements) async {
    final data = measurements.map((m) => m.toJson()).toList();

    await preferences.setString(key, jsonEncode(data));
  }

  Future<List<Measurement>> load() async {
    final data = await preferences.getString(key);

    if (data == null) {
      return [];
    }

    final List decoded = jsonDecode(data);

    return decoded.map((item) {
      return Measurement.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}