import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:places_app/models/place.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    this.location = const PlaceLocation(latitude: 37.422, longitude: -122.084, address: ''),       // Default location.
    this.isSelecting = true,
  });

  final PlaceLocation location;
  final bool isSelecting;                                  // Makes Two types of Screens.

  @override
  State<MapScreen> createState() {
    return _MapScreenState();
  }
}

class _MapScreenState extends State<MapScreen> {
  LatLng? _pickedLocation;                                 // Location that we have Picked.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(                                      
          title: Text(widget.isSelecting ? 'Pick your Location' : 'Your Location'),                // Two screens
          actions: [
            if (widget.isSelecting)
              IconButton(
                icon: const Icon(Icons.save),              // Save button when we are selecting
                onPressed: () {
                  Navigator.of(context).pop(_pickedLocation);        // Move back to previous screen with picked location
                },
              ),
          ]),
      body: GoogleMap(
        onTap: !widget.isSelecting
            ? null
            : (position) {
                setState(() {
                  _pickedLocation = position;              // Picking up the location
                });
              },
        initialCameraPosition: CameraPosition(
          target: LatLng(
            widget.location.latitude,
            widget.location.longitude,
          ),
          zoom: 16,
        ),
        markers: (_pickedLocation == null && widget.isSelecting)
            ? {}
            : {
                Marker(                                    // Using the Marker in the map for selecting the location.
                  markerId: const MarkerId('m1'),
                  position: _pickedLocation ??
                      LatLng(
                        widget.location.latitude,
                        widget.location.longitude,
                      ),
                ),
              },
      ),
    );
  }
}
