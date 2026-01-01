import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationService {
  LocationService._privateConstructor();
  static final LocationService instance = LocationService._privateConstructor();

  StreamSubscription<Position>? _positionSubscription;

  /// Requests location permission (when in use). Returns true if permission granted.
  Future<bool> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  /// Returns whether the device's location services are enabled.
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Fetch current position once.
  Future<Position> getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Subscribe to a position stream. Provide callbacks for position updates and errors.
  void startPositionStream({
    required void Function(Position position) onData,
    void Function(Object error)? onError,
    int distanceFilter = 5,
  }) {
    stopPositionStream();

    LocationSettings settings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: distanceFilter,
    );

    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: settings).listen(
          (position) => onData(position),
          onError: onError,
          cancelOnError: false,
        );
  }

  /// Stop listening to position stream.
  void stopPositionStream() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }
}
