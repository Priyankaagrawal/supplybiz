import 'package:flutter/services.dart';

class DeviceLocation {
  const DeviceLocation();
  static const channel = MethodChannel('in.supplybiz/location');
  Future<List<LocationMatch>> pincode(String value) async {
    if (!RegExp(r'^[1-9]\d{5}$').hasMatch(value)) return [];
    final rows =
        await channel.invokeListMethod<dynamic>('pincode', {'pincode': value});
    return (rows ?? [])
        .map((row) =>
            LocationMatch.fromMap(Map<String, dynamic>.from(row as Map)))
        .where((row) =>
            row.pincode == value &&
            row.countryCode?.toUpperCase() == 'IN' &&
            (row.city?.trim().isNotEmpty ?? false))
        .toList();
  }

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
  const LocationMatch(this.label, this.latitude, this.longitude,
      {this.city, this.state, this.pincode, this.countryCode});
  final String label;
  final double latitude, longitude;
  final String? city, state, pincode, countryCode;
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
    String? text(String key) =>
        row[key] is String ? (row[key] as String).trim() : null;
    return LocationMatch(label, lat.toDouble(), lng.toDouble(),
        city: text('city'),
        state: text('state'),
        pincode: text('pincode'),
        countryCode: text('countryCode'));
  }
}
