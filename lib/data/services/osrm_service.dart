import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/route_model.dart';

class OsrmService {

  Future<RouteModel> getRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) async {

    final url =
        "https://router.project-osrm.org/route/v1/driving/"
        "$startLng,$startLat;$endLng,$endLat"
        "?overview=full&geometries=geojson";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return RouteModel.fromJson(data);
    } else {
      throw Exception("Failed to load route");
    }
  }
}