import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../data/services/location_service.dart';

enum SelectionMode {
  none,
  selectingSource,
  selectingDestination,
}

class LocationProvider extends ChangeNotifier {

  final LocationService _locationService = LocationService();

  // ---------------- Labels ----------------
  String sourceLabel = "";
  String destinationLabel = "";

  // ---------------- State ----------------
  bool isLoading = false;

  LatLng? currentLatLng;
  LatLng? sourceLocation;
  LatLng? destinationLocation;

  SelectionMode selectionMode = SelectionMode.none;

  // ---------------- Fetch Current Location ----------------
  Future<void> fetchCurrentLocation() async {
    try {
      isLoading = true;
      notifyListeners();

      final position = await _locationService.getCurrentLocation();

      currentLatLng = LatLng(position.latitude, position.longitude);

      // Default source = current location
      sourceLocation = currentLatLng;
      sourceLabel = "Current Location";

      isLoading = false;
      notifyListeners();

    } catch (e) {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------------- Set Source ----------------
  void setSource(LatLng latLng, {String label = "Custom Location"}) {
    sourceLocation = latLng;
    sourceLabel = label;
    notifyListeners();
  }

  // ---------------- Set Destination ----------------
  void setDestination(LatLng latLng, {String label = "Custom Location"}) {
    destinationLocation = latLng;
    destinationLabel = label;
    notifyListeners();
  }

  // ---------------- Selection Mode ----------------
  void startSelectingSource() {
    selectionMode = SelectionMode.selectingSource;
    notifyListeners();
  }

  void startSelectingDestination() {
    selectionMode = SelectionMode.selectingDestination;
    notifyListeners();
  }

  void stopSelection() {
    selectionMode = SelectionMode.none;
    notifyListeners();
  }

  // ---------------- Handle Map Tap ----------------
  void handleMapTap(LatLng tappedLocation) {

    if (selectionMode == SelectionMode.selectingSource) {
      setSource(
        tappedLocation,
        label:
        "Lat: ${tappedLocation.latitude.toStringAsFixed(4)}, "
            "Lng: ${tappedLocation.longitude.toStringAsFixed(4)}",
      );
    }
    else if (selectionMode == SelectionMode.selectingDestination) {
      setDestination(
        tappedLocation,
        label:
        "Lat: ${tappedLocation.latitude.toStringAsFixed(4)}, "
            "Lng: ${tappedLocation.longitude.toStringAsFixed(4)}",
      );
    }

    selectionMode = SelectionMode.none;
    notifyListeners();
  }

  // ---------------- Swap Locations ----------------
  void swapLocations() {

    final tempLocation = sourceLocation;
    final tempLabel = sourceLabel;

    sourceLocation = destinationLocation;
    sourceLabel = destinationLabel;

    destinationLocation = tempLocation;
    destinationLabel = tempLabel;

    notifyListeners();
  }

  // ---------------- Reset ----------------
  void reset() {
    sourceLocation = currentLatLng;
    sourceLabel = "Current Location";

    destinationLocation = null;
    destinationLabel = "";

    selectionMode = SelectionMode.none;

    notifyListeners();
  }
}