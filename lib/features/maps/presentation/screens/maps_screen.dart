import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:location/location.dart';


class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen>
    with AutomaticKeepAliveClientMixin {
  MapboxMap? mapboxMap;
  final Location location = Location();
  bool _isInitialized = false;

  @override
  bool get wantKeepAlive => true;

  Future<void> _initializeMap(MapboxMap map) async {
    if (_isInitialized) return;

    try {
      mapboxMap = map;

      bool serviceEnabled;
      PermissionStatus permissionGranted;

      serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) return; // User denied service
      }

      permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted)
          return; // User denied permission
      }

      LocationData currentLocation = await location.getLocation();

      if (!mounted) return; // Check if widget is still mounted

      await mapboxMap?.location.updateSettings(
        LocationComponentSettings(enabled: true, pulsingEnabled: true),
      );

      await mapboxMap?.setCamera(
        CameraOptions(
          center: Point(
            coordinates: Position(
              currentLocation.longitude!,
              currentLocation.latitude!,
            ),
          ),
          zoom: 15,
        ),
      );

      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing map: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return MapWidget(
      key: const ValueKey('MmapWidget'),
      styleUri: MapboxStyles.MAPBOX_STREETS,
      onMapCreated: (MapboxMap map) {
        // Defer initialization until after the frame is rendered
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _initializeMap(map);
        });
      },
    );
  }
}
