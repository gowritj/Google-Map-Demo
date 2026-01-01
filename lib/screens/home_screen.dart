import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final List<LatLng> _polylineCoordinates = [];

  bool _isTracking = false;

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(
      20.5937,
      78.9629,
    ), // Default to India center; will move to user location
    zoom: 5,
  );

  @override
  void dispose() {
    LocationService.instance.stopPositionStream();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _startTracking() async {
    bool permissionGranted = await LocationService.instance.requestPermission();
    if (!permissionGranted) {
      _showPermissionDeniedDialog();
      return;
    }

    bool serviceEnabled = await LocationService.instance
        .isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showLocationServiceDisabledDialog();
      return;
    }

    // Get initial position and move camera
    Position position = await LocationService.instance.getCurrentPosition();
    LatLng latLng = LatLng(position.latitude, position.longitude);
    _updateMarker(latLng);
    _moveCamera(latLng, zoom: 17);

    // Start listening to location updates
    LocationService.instance.startPositionStream(
      onData: (pos) {
        LatLng newPos = LatLng(pos.latitude, pos.longitude);
        _updateMarker(newPos);
        _addPolylinePoint(newPos);
        _moveCamera(newPos, zoom: 17);
      },
      onError: (err) {
        debugPrint('Location stream error: $err');
      },
    );

    setState(() {
      _isTracking = true;
    });
  }

  void _stopTracking() {
    LocationService.instance.stopPositionStream();
    setState(() {
      _isTracking = false;
    });
  }

  void _updateMarker(LatLng position) {
    final marker = Marker(
      markerId: const MarkerId('user_marker'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
    );

    setState(() {
      _markers.removeWhere((m) => m.markerId.value == 'user_marker');
      _markers.add(marker);
    });
  }

  void _addPolylinePoint(LatLng point) {
    setState(() {
      _polylineCoordinates.add(point);
      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('user_path'),
          points: _polylineCoordinates,
          color: Colors.blue,
          width: 5,
        ),
      );
    });
  }

  Future<void> _moveCamera(LatLng latLng, {double zoom = 17}) async {
    final controller = _mapController;
    if (controller == null) return;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: latLng, zoom: zoom),
      ),
    );
  }

  void _showPermissionDeniedDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission denied'),
        content: const Text(
          'Location permission was denied. Please grant permission in app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showLocationServiceDisabledDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location services disabled'),
        content: const Text(
          'Please enable GPS/location services on your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Real-time Location Tracker')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCamera,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            markers: _markers,
            polylines: _polylines,
            onMapCreated: (controller) {
              _mapController = controller;
            },
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: _isTracking ? null : _startTracking,
                  child: const Text('Start Tracking'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isTracking ? _stopTracking : null,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Stop Tracking'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
