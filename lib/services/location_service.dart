import 'dart:convert';
//import 'package:http/http.dart' as http;

class LocationData {
  final double latitude;
  final double longitude;
  final String? cityName;
  final String? barangay;
  final String? fullAddress;

  LocationData({
    required this.latitude,
    required this.longitude,
    this.cityName,
    this.barangay,
    this.fullAddress,
  });

  String get displayLocation {
    if (barangay != null && cityName != null) return '$barangay, $cityName';
    if (cityName != null) return cityName!;
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }
}

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  LocationData? _currentLocation;
  LocationData? get currentLocation => _currentLocation;

  // ─── Get Current Location ─────────────────────────────────────────────────
  // NOTE: In a real app, use geolocator package:
  // import 'package:geolocator/geolocator.dart';
  // For this implementation, we simulate with Manila, PH coordinates.

  Future<LocationData?> getCurrentLocation() async {
    try {
      // Simulate getting GPS location
      // Real implementation:
      // final position = await Geolocator.getCurrentPosition();
      // return reverseGeocode(position.latitude, position.longitude);

      // Simulated BGC, Taguig location
      final simulated = LocationData(
        latitude: 14.5547,
        longitude: 121.0244,
        cityName: 'Taguig City',
        barangay: 'BGC',
        fullAddress: 'Bonifacio Global City, Taguig, Metro Manila',
      );
      _currentLocation = simulated;
      return simulated;
    } catch (_) {
      return null;
    }
  }

  Future<LocationData?> reverseGeocode(double lat, double lng) async {
    // TODO: Uncomment API call when OpenStreetMap Nominatim API is ready
    // try {
    //   final response = await http.get(
    //     Uri.parse(
    //       'https://nominatim.openstreetmap.org/reverse'
    //       '?format=json&lat=$lat&lon=$lng&addressdetails=1',
    //     ),
    //     headers: {'User-Agent': 'PawHub/1.0'},
    //   );
    //
    //   if (response.statusCode == 200) {
    //     final data = json.decode(response.body);
    //     final address = data['address'] as Map<String, dynamic>?;
    //
    //     return LocationData(
    //       latitude: lat,
    //       longitude: lng,
    //       cityName: address?['city'] ??
    //           address?['town'] ??
    //           address?['municipality'],
    //       barangay: address?['suburb'] ?? address?['village'],
    //       fullAddress: data['display_name'],
    //     );
    //   }
    // } catch (_) {}
    // Return placeholder data
    return LocationData(
      latitude: lat,
      longitude: lng,
      cityName: 'Taguig City',
      barangay: 'BGC',
      fullAddress: 'Bonifacio Global City, Taguig, Metro Manila',
    );
  }

  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    // Simplified Haversine formula
    const R = 6371.0; // Earth radius in km
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lng2 - lng1);
    final a =
        (dLat / 2) * (dLat / 2) +
        _cos(lat1) * _cos(lat2) * (dLon / 2) * (dLon / 2);
    final c = 2 * _atan2(_sqrt(a), _sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * (3.14159265358979 / 180);
  double _cos(double deg) {
    final rad = _deg2rad(deg);
    return 1 - (rad * rad) / 2 + (rad * rad * rad * rad) / 24; // Taylor approx
  }

  double _sqrt(double x) {
    if (x <= 0) return 0;
    double result = x;
    for (int i = 0; i < 10; i++) {
      result = (result + x / result) / 2;
    }
    return result;
  }

  double _atan2(double y, double x) {
    if (x > 0) return _atan(y / x);
    if (x < 0 && y >= 0) return _atan(y / x) + 3.14159265;
    if (x < 0 && y < 0) return _atan(y / x) - 3.14159265;
    if (y > 0) return 3.14159265 / 2;
    return -3.14159265 / 2;
  }

  double _atan(double x) {
    // Simple approximation
    return x - (x * x * x) / 3 + (x * x * x * x * x) / 5;
  }

  Future<bool> checkLocationPermission() async {
    // In real app: await Geolocator.checkPermission()
    return true;
  }

  Future<bool> requestLocationPermission() async {
    // In real app: await Geolocator.requestPermission()
    return true;
  }
}
