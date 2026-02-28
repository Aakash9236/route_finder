import '../../domain/entities/route_entity.dart';

class RouteModel extends RouteEntity{
  RouteModel({
    required super.distance,
    required super.duration,
    required super.coordinates
});
  factory RouteModel.fromJson(Map<String, dynamic>json){
    final route = json['routes'][0];
    return RouteModel(distance: route['distance'],
        duration: route['duration'],
        coordinates: List<List<double>>.from(
          route['geometry']['coordinates']
              .map((coord)=>List<double>.from(coord)),
        ),
    );
  }
}