import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'config.dart';

class GeoMap extends StatelessWidget {
  final ProjectConfig config;
  final MapController? controller;
  final LatLng center;
  final double zoom;
  final List<Marker> markers;

  const GeoMap({
    super.key,
    required this.config,
    this.controller,
    this.center = const LatLng(52.23, 21.05),
    this.zoom = 12,
    required this.markers,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: 3,
        maxZoom: 19,
      ),
      children: [
        TileLayer(
          urlTemplate:
              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.pamg_lab',
          maxNativeZoom: 19,
        ),

        MarkerLayer(markers: markers),

        RichAttributionWidget(
          attributions: [
            const TextSourceAttribution(
              '© OpenStreetMap contributors',
            ),
          ],
        ),
      ],
    );
  }
}