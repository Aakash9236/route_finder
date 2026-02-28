import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../providers/location_provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      Provider.of<LocationProvider>(context, listen: false)
          .fetchCurrentLocation();
    });
  }

  @override
  Widget build(BuildContext context) {

    final locationProvider = Provider.of<LocationProvider>(context);

    return Scaffold(
      body: locationProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
        children: [

          /// ---------------- MAP ----------------
          FlutterMap(
            options: MapOptions(
              initialCenter: locationProvider.currentLatLng ??
                  const LatLng(28.6139, 77.2090),
              initialZoom: 15,
              onTap: (tapPosition, latLng) {
                locationProvider.handleMapTap(latLng);
              },
            ),
            children: [

              TileLayer(
                urlTemplate:
                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
              ),

              MarkerLayer(
                markers: [

                  /// 🟢 Source Marker
                  if (locationProvider.sourceLocation != null)
                    Marker(
                      point: locationProvider.sourceLocation!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.green,
                        size: 40,
                      ),
                    ),

                  /// 🔴 Destination Marker
                  if (locationProvider.destinationLocation != null)
                    Marker(
                      point: locationProvider.destinationLocation!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),

          /// ---------------- GOOGLE STYLE BOTTOM SHEET ----------------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  /// -------- SOURCE FIELD --------
                  TextField(
                    readOnly: true,
                    controller: TextEditingController(
                      text: locationProvider.sourceLabel,
                    ),
                    decoration: InputDecoration(
                      hintText: "Source",
                      prefixIcon: const Icon(
                        Icons.circle,
                        color: Colors.green,
                        size: 14,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.my_location),
                        onPressed: () {
                          if (locationProvider.currentLatLng != null) {
                            locationProvider.setSource(
                              locationProvider.currentLatLng!,
                              label: "Current Location",
                            );
                          }
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onTap: () {
                      locationProvider.startSelectingSource();
                    },
                  ),

                  const SizedBox(height: 12),

                  /// -------- DESTINATION FIELD --------
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          readOnly: true,
                          controller: TextEditingController(
                            text: locationProvider.destinationLabel,
                          ),
                          decoration: InputDecoration(
                            hintText: "Destination",
                            prefixIcon: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onTap: () {
                            locationProvider.startSelectingDestination();
                          },
                        ),
                      ),

                      const SizedBox(width: 8),

                      /// 🔁 Swap Icon (Right Side Between Fields)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.swap_vert),
                          onPressed: locationProvider.swapLocations,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}