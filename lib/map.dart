import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import 'login.dart';
import 'config.dart';
import 'basemap.dart';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'gravity.dart';

class MapPage extends StatefulWidget {
  final ProjectConfig config;

  const MapPage({super.key, required this.config});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController mapController = MapController();
  Position? currentPosition;
  bool isLocating = false;

  final GravitySensor gravitySensor = GravitySensor();
  List<GravitySample> measurementSamples = [];
  Position? measurementPosition;
  bool isMeasuring = false;

  Future<Position> getCurrentLocation() async {
    if (!kIsWeb) {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Lokalizacja urządzenia jest wyłączona');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Brak uprawnień do lokalizacji');
      }
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  Future<void> locateUser() async {
    if (isLocating) return;

    setState(() {
      isLocating = true;
    });

    try {
      Position position = await getCurrentLocation();

      if (!mounted) return;

      setState(() {
        currentPosition = position;
      });

      mapController.move(LatLng(position.latitude, position.longitude), 17);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Błąd lokalizacji: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isLocating = false;
        });
      }
    }
  }

  double calculateAverage(List<double> values) {
    double sum = 0;

    for (double value in values) {
      sum += value;
    }

    return sum / values.length;
  }

  Future<void> measureGravity() async {
    if (isMeasuring) return;

    setState(() {
      isMeasuring = true;
    });

    try {
      Position position = await getCurrentLocation();

      List<GravitySample> samples = [];

      final stopwatch = Stopwatch()..start();

      for (int i = 0; i < widget.config.count; i++) {
        final delay =
            Duration(seconds: i * widget.config.interval) - stopwatch.elapsed;

        if (delay > Duration.zero) {
          await Future.delayed(delay);
        }

        if (!mounted) return;

        GravitySample sample = await gravitySensor.read(i);

        samples.add(sample);
      }

      if (!mounted) return;

      setState(() {
        measurementSamples = samples;
        measurementPosition = position;
        currentPosition = position;
      });

      double averageX = calculateAverage(
        samples.map((sample) => sample.x).toList(),
      );

      double averageY = calculateAverage(
        samples.map((sample) => sample.y).toList(),
      );

      double averageZ = calculateAverage(
        samples.map((sample) => sample.z).toList(),
      );

      bool simulation = samples.any((sample) => sample.source == 'simulation');

      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(simulation ? 'Wynik symulacji' : 'Wynik pomiaru'),
          content: Text(
            'Liczba próbek: ${samples.length}\n\n'
            'X: ${averageX.toStringAsFixed(3)} m/s²\n'
            'Y: ${averageY.toStringAsFixed(3)} m/s²\n'
            'Z: ${averageZ.toStringAsFixed(3)} m/s²',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Błąd pomiaru: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isMeasuring = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GeoGrav'),
        backgroundColor: widget.config.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Menu',
            onSelected: (value) {
              if (value == 'logout') {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginPage(config: widget.config),
                  ),
                  (route) => false,
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 10),
                    Text('Wyloguj'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: Stack(
        children: [
          GeoMap(
            config: widget.config,
            controller: mapController,
            markers: [
              if (currentPosition != null)
                Marker(
                  point: LatLng(
                    currentPosition!.latitude,
                    currentPosition!.longitude,
                  ),
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.my_location,
                    color: Colors.blue,
                    size: 30,
                  ),
                ),
            ],
          ),

          Positioned(
            right: 15,
            bottom: 90,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'location',
                  mini: true,
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  tooltip: 'Moja lokalizacja',
                  onPressed: isLocating || isMeasuring ? null : locateUser,
                  child: const Icon(Icons.my_location),
                ),

                const SizedBox(height: 8),

                FloatingActionButton(
                  heroTag: 'zoom_in',
                  mini: true,
                  onPressed: () {
                    mapController.move(
                      mapController.camera.center,
                      mapController.camera.zoom + 1,
                    );
                  },
                  child: const Icon(Icons.add),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),

                const SizedBox(height: 8),

                FloatingActionButton(
                  heroTag: 'zoom_out',
                  mini: true,
                  onPressed: () {
                    mapController.move(
                      mapController.camera.center,
                      mapController.camera.zoom - 1,
                    );
                  },
                  child: const Icon(Icons.remove),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomAppBar(
        color: widget.config.primary,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              onPressed: isMeasuring || isLocating ? null : measureGravity,
              icon: const Icon(Icons.play_arrow),
              tooltip: 'Pomiar',
              color: Colors.white,
              disabledColor: Colors.white54,
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.save),
              tooltip: 'Zapisz',
              disabledColor: Colors.white54,
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.refresh),
              tooltip: 'Resetuj',
              disabledColor: Colors.white54,
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.analytics),
              tooltip: 'Wyniki',
              disabledColor: Colors.white54,
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.file_download),
              tooltip: 'Eksportuj',
              disabledColor: Colors.white54,
            ),
          ],
        ),
      ),
    );
  }
}
