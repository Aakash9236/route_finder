import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingService {

  Future<LatLng?> getCoordinatesFromAddress(String address) async {

    final url =
        "https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(address)}&format=json&limit=1";

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'User-Agent': 'route_finder_app'
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data.isNotEmpty) {
        final lat = double.parse(data[0]['lat']);
        final lon = double.parse(data[0]['lon']);

        return LatLng(lat, lon);
      }
    }

    return null;
  }
}