

//ye routing ka setup hai

class RouteEntity{
  final double distance;// in meters
  final double duration;//in seconds
  final List<List<double>> coordinates;
  RouteEntity({  // Constructor
    required this.distance,
    required this.duration,
    required this.coordinates
});
}