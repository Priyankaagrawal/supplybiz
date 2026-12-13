import 'package:flutter/services.dart';

class DeviceLocation {
  const DeviceLocation();
  static const channel = MethodChannel('in.supplybiz/location');
  Future<List<LocationMatch>> search(String query) async {
    final rows =
        await channel.invokeListMethod<dynamic>('search', {'query': query});
    return (rows ?? [])
        .map((row) =>
            LocationMatch.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<bool> openMap(double latitude, double longitude) async =>
      await channel.invokeMethod<bool>(
          'map', {'latitude': latitude, 'longitude': longitude}) ??
      false;
  Future<void> cancel() => channel.invokeMethod<void>('cancel');
  Future<(double, double)> current() async {
    final value = await channel.invokeMapMethod<String, dynamic>('current');
    final lat = value?['latitude'];
    final lng = value?['longitude'];
    if (lat is! num ||
        lng is! num ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat.abs() > 90 ||
        lng.abs() > 180) {
      throw PlatformException(code: 'LOCATION_UNAVAILABLE');
    }
    return (lat.toDouble(), lng.toDouble());
  }
}

class LocationMatch {
  const LocationMatch(this.label, this.latitude, this.longitude);
  final String label;
  final double latitude, longitude;
  factory LocationMatch.fromMap(Map<String, dynamic> row) {
    final lat = row['latitude'], lng = row['longitude'], label = row['label'];
    if (lat is! num ||
        lng is! num ||
        label is! String ||
        label.isEmpty ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat.abs() > 90 ||
        lng.abs() > 180) {
      throw PlatformException(code: 'GEOCODER_UNAVAILABLE');
    }
    return LocationMatch(label, lat.toDouble(), lng.toDouble());
  }
}
