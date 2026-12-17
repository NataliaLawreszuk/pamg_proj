import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import 'login.dart';
import 'config.dart';
import 'basemap.dart';

class MapPage extends StatefulWidget {
  final ProjectConfig config;

  const MapPage({super.key, required this.config});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController mapController = MapController();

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
                    builder: (context) =>
                        LoginPage(config: widget.config)
                  ),
                  (route) => false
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
                    Text('Wyloguj')
                  ]
                )
              )
            ]
          )
        ]
      ),

      body: Stack(
        children: [
          GeoMap(
            config: widget.config,
            controller: mapController,
            markers: const [],
          ),

          Positioned(
            right: 15,
            bottom: 90,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'zoom_in',
                  mini: true,
                  onPressed: () {
                    mapController.move(
                      mapController.camera.center,
                      mapController.camera.zoom + 1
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
                      mapController.camera.zoom - 1
                    );
                  },
                  child: const Icon(Icons.remove),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                )
                
              ]
            )
          )
        ]
      ),

      bottomNavigationBar: BottomAppBar(
        color: widget.config.primary,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              onPressed: null,
              icon: const Icon(Icons.play_arrow),
              tooltip: 'Pomiar',
              disabledColor: Colors.white54
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.save),
              tooltip: 'Zapisz',
              disabledColor: Colors.white54
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.refresh),
              tooltip: 'Resetuj',
              disabledColor: Colors.white54
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.analytics),
              tooltip: 'Wyniki',
              disabledColor: Colors.white54
            ),

            IconButton(
              onPressed: null,
              icon: const Icon(Icons.file_download),
              tooltip: 'Eksportuj',
              disabledColor: Colors.white54
            )
          ]
        )
      )
    );
  }
}