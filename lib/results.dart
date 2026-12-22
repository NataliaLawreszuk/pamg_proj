import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'config.dart';
import 'basemap.dart';
import 'measurement.dart';

class ResultsPage extends StatelessWidget {
  final ProjectConfig config;
  final List<Measurement> measurements;

  const ResultsPage({
    super.key,
    required this.config,
    required this.measurements,
  });

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');

    return '$day.$month.${date.year} $hour:$minute:$second';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zapisane pomiary'),
        backgroundColor: config.primary,
        foregroundColor: Colors.white,
      ),
      body: measurements.isEmpty
          ? const Center(
              child: Text('Brak zapisanych pomiarów'),
            )
          : ListView.builder(
              itemCount: measurements.length,
              itemBuilder: (context, index) {
                final measurement = measurements[index];

                return ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text('Pomiar ${index + 1}'),
                  subtitle: Text(
                    '${formatDate(measurement.time)}\n'
                    '${measurement.isSimulation ? 'Symulacja' : 'Pomiar czujnika'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MeasurementDetailsPage(
                          config: config,
                          measurements: measurements,
                          selectedIndex: index,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class MeasurementDetailsPage extends StatelessWidget {
  final ProjectConfig config;
  final List<Measurement> measurements;
  final int selectedIndex;

  const MeasurementDetailsPage({
    super.key,
    required this.config,
    required this.measurements,
    required this.selectedIndex,
  });

  DataRow calculateStatistics(String axis, List<double> values) {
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

    double average = sum / values.length;

    return DataRow(
      cells: [
        DataCell(Text(axis)),
        DataCell(Text(minimum.toStringAsFixed(3))),
        DataCell(Text(maximum.toStringAsFixed(3))),
        DataCell(Text(average.toStringAsFixed(3))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final measurement = measurements[selectedIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Pomiar ${selectedIndex + 1}'),
        backgroundColor: config.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: GeoMap(
              config: config,
              center: LatLng(
                measurement.latitude,
                measurement.longitude,
              ),
              zoom: 16,
              markers: [
                for (int i = 0; i < measurements.length; i++)
                  if (i != selectedIndex)
                    Marker(
                      point: LatLng(
                        measurements[i].latitude,
                        measurements[i].longitude,
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.blue,
                        size: 30,
                      ),
                    ),
                Marker(
                  point: LatLng(
                    measurement.latitude,
                    measurement.longitude,
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Statystyki pomiaru [m/s²]',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  measurement.isSimulation
                      ? 'Wyniki symulacji'
                      : 'Wyniki czujnika',
                ),
                Text('Liczba próbek: ${measurement.samples.length}'),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Oś')),
                      DataColumn(label: Text('Min')),
                      DataColumn(label: Text('Max')),
                      DataColumn(label: Text('Średnia')),
                    ],
                    rows: [
                      calculateStatistics(
                        'X',
                        measurement.samples.map((s) => s.x).toList(),
                      ),
                      calculateStatistics(
                        'Y',
                        measurement.samples.map((s) => s.y).toList(),
                      ),
                      calculateStatistics(
                        'Z',
                        measurement.samples.map((s) => s.z).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}