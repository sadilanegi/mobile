import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:location/location.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  MapboxMap? mapboxMap;
  final Location location = Location();

  @override
  Widget build(BuildContext context) {
    return MapWidget(
      key: const ValueKey('MmapWidget'),
      styleUri: MapboxStyles.MAPBOX_STREETS,
      onMapCreated: (MapboxMap map) async {
        mapboxMap = map;

        bool serviceEnabled;
        PermissionStatus permissionGranted;

        serviceEnabled = await location.serviceEnabled();
        if (!serviceEnabled) {
          serviceEnabled = await location.requestService();
        }

        permissionGranted = await location.hasPermission();
        if (permissionGranted == PermissionStatus.denied) {
          permissionGranted = await location.requestPermission();
        }

        LocationData currentLocation = await location.getLocation();

        mapboxMap?.location.updateSettings(
          LocationComponentSettings(enabled: true, pulsingEnabled: true),
        );

        mapboxMap?.setCamera(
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
      },
    );
  }
}
