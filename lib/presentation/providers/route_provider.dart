import 'package:flutter/material.dart';
import '../../data/services/osrm_service.dart';
import '../../domain/entities/route_entity.dart';

class RouteProvider extends ChangeNotifier {

  RouteEntity? route;
  bool isLoading = false;

  final OsrmService _osrmService = OsrmService();

  Future<void> fetchRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) async {

    isLoading = true;
    notifyListeners();

    route = await _osrmService.getRoute(
      startLat: startLat,
      startLng: startLng,
      endLat: endLat,
      endLng: endLng,
    );

    isLoading = false;
    notifyListeners();
  }
}