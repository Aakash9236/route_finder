import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../data/services/geocoding_service.dart';
import '../../data/services/location_service.dart';

enum SelectionMode {
  none,
  selectingSource,
  selectingDestination,
}

class LocationProvider extends ChangeNotifier {

  final LocationService _locationService = LocationService();
  final GeocodingService _geocodingService = GeocodingService();

  // ---------------- Labels ----------------
  String sourceLabel = "";
  String destinationLabel = "";

  // ---------------- Suggestions ----------------
  List<Map<String, dynamic>> sourceSuggestions = [];
  List<Map<String, dynamic>> destinationSuggestions = [];

  // ---------------- State ----------------
  bool isLoading = false;
  bool isSearching = false;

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
      sourceLocation = currentLatLng;
      sourceLabel = "Current Location";

      isLoading = false;
      notifyListeners();

    } catch (e) {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------------- DIRECT SET METHODS (FIX ADDED) ----------------
  void setSource(LatLng latLng, {String label = "Custom Location"}) {
    sourceLocation = latLng;
    sourceLabel = label;
    notifyListeners();
  }

  void setDestination(LatLng latLng, {String label = "Custom Location"}) {
    destinationLocation = latLng;
    destinationLabel = label;
    notifyListeners();
  }

  // ---------------- Autocomplete Search ----------------
  Future<void> searchSource(String query) async {
    if (query.isEmpty) {
      sourceSuggestions.clear();
      notifyListeners();
      return;
    }

    sourceSuggestions =
    await _geocodingService.searchAddress(query);

    notifyListeners();
  }

  Future<void> searchDestination(String query) async {
    if (query.isEmpty) {
      destinationSuggestions.clear();
      notifyListeners();
      return;
    }

    destinationSuggestions =
    await _geocodingService.searchAddress(query);

    notifyListeners();
  }

  // ---------------- Select Suggestion ----------------
  void selectSourceSuggestion(Map<String, dynamic> place) {
    final lat = double.parse(place['lat']);
    final lon = double.parse(place['lon']);

    setSource(
      LatLng(lat, lon),
      label: place['display_name'],
    );

    sourceSuggestions.clear();
  }

  void selectDestinationSuggestion(Map<String, dynamic> place) {
    final lat = double.parse(place['lat']);
    final lon = double.parse(place['lon']);

    setDestination(
      LatLng(lat, lon),
      label: place['display_name'],
    );

    destinationSuggestions.clear();
  }

  // ---------------- Manual Address ----------------
  Future<void> setAddressAsSource(String address) async {
    final latLng =
    await _geocodingService.getCoordinatesFromAddress(address);

    if (latLng != null) {
      setSource(latLng, label: address);
    }
  }

  Future<void> setAddressAsDestination(String address) async {
    final latLng =
    await _geocodingService.getCoordinatesFromAddress(address);

    if (latLng != null) {
      setDestination(latLng, label: address);
    }
  }

  // ---------------- Map Tap Selection ----------------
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
  }

  // ---------------- Swap ----------------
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

    sourceSuggestions.clear();
    destinationSuggestions.clear();

    selectionMode = SelectionMode.none;

    notifyListeners();
  }
}