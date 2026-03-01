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

  final MapController _mapController = MapController();
  final TextEditingController _sourceController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final provider =
      Provider.of<LocationProvider>(context, listen: false);

      await provider.fetchCurrentLocation();

      if (provider.currentLatLng != null) {
        _sourceController.text = provider.sourceLabel;

        _mapController.move(
          provider.currentLatLng!,
          16,
        );
      }
    });
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final provider = Provider.of<LocationProvider>(context);

    return Scaffold(
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
        children: [

          /// ---------------- MAP ----------------
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: provider.currentLatLng ??
                  const LatLng(28.6139, 77.2090),
              initialZoom: 15,
              onTap: (tapPosition, latLng) {
                provider.handleMapTap(latLng);
              },
            ),
            children: [

              TileLayer(
                urlTemplate:
                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
              ),

              MarkerLayer(
                markers: [

                  if (provider.sourceLocation != null)
                    Marker(
                      point: provider.sourceLocation!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.green,
                        size: 40,
                      ),
                    ),

                  if (provider.destinationLocation != null)
                    Marker(
                      point: provider.destinationLocation!,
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

          /// ---------------- BOTTOM SHEET ----------------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  /// SOURCE FIELD
                  TextField(
                    controller: _sourceController,
                    decoration: InputDecoration(
                      hintText: "Enter Source",
                      prefixIcon: const Icon(
                        Icons.circle,
                        color: Colors.green,
                        size: 14,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.my_location),
                        onPressed: () {
                          if (provider.currentLatLng != null) {

                            provider.setSource(
                              provider.currentLatLng!,
                              label: "Current Location",
                            );

                            _sourceController.text =
                            "Current Location";

                            _mapController.move(
                              provider.currentLatLng!,
                              16,
                            );
                          }
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      provider.searchSource(value);
                    },
                  ),

                  /// SOURCE SUGGESTIONS
                  if (provider.sourceSuggestions.isNotEmpty)
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        itemCount:
                        provider.sourceSuggestions.length,
                        itemBuilder: (context, index) {
                          final place =
                          provider.sourceSuggestions[index];

                          return ListTile(
                            title: Text(
                              place['display_name'],
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                            ),
                            onTap: () {

                              provider
                                  .selectSourceSuggestion(place);

                              _sourceController.text =
                              place['display_name'];

                              _mapController.move(
                                provider.sourceLocation!,
                                16,
                              );
                            },
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 12),

                  /// DESTINATION FIELD + SWAP
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _destinationController,
                          decoration: InputDecoration(
                            hintText: "Enter Destination",
                            prefixIcon: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) {
                            provider.searchDestination(value);
                          },
                        ),
                      ),

                      const SizedBox(width: 8),

                      IconButton(
                        icon: const Icon(Icons.swap_vert),
                        onPressed: () {

                          provider.swapLocations();

                          final temp =
                              _sourceController.text;
                          _sourceController.text =
                              _destinationController.text;
                          _destinationController.text = temp;

                          if (provider.sourceLocation != null) {
                            _mapController.move(
                              provider.sourceLocation!,
                              16,
                            );
                          }
                        },
                      ),
                    ],
                  ),

                  /// DESTINATION SUGGESTIONS
                  if (provider.destinationSuggestions
                      .isNotEmpty)
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        itemCount: provider
                            .destinationSuggestions.length,
                        itemBuilder: (context, index) {
                          final place = provider
                              .destinationSuggestions[index];

                          return ListTile(
                            title: Text(
                              place['display_name'],
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                            ),
                            onTap: () {

                              provider
                                  .selectDestinationSuggestion(
                                  place);

                              _destinationController.text =
                              place['display_name'];

                              _mapController.move(
                                provider.destinationLocation!,
                                16,
                              );
                            },
                          );
                        },
                      ),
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