import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:places_app/screens/map.dart';
import 'package:places_app/models/place.dart';

class LocationInput extends StatefulWidget {                              // Stateful widget.
  const LocationInput({super.key, required this.onSelectLocation});       

  final void Function(PlaceLocation location) onSelectLocation;      
  // Callback function: Sends selected location data to parent widget.

  @override
  State<LocationInput> createState() {
    return _LocationInputState();
  }
}

class _LocationInputState extends State<LocationInput> {
  PlaceLocation? _pickedLocation;                          // Stores the selected location
  var _isGettingLocation = false;                          // Whether the location is being fetched or not


  String get locationImage {                               // "getter function" that returns map image URL.
    if (_pickedLocation == null) {
      return '';
    }
    final lat = _pickedLocation!.latitude;
    final lng = _pickedLocation!.longitude;
    // Below is the Google Map Static URL. [ Shows a Map image preview with a marker ].
    return 'https://maps.googleapis.com/maps/api/staticmap?center=$lat,$lng&zoom=16&size=600x300&maptype=roadmap&markers=color:red%7Clabel:A%7C$lat,$lng&key=API_KEY';
  }


  // // Async Function to convert [ coordinate -> Address ] and to save location.
  Future<void> _savePlace(double latitude, double longitude) async {          
    // Below Four lines are conncected (Getting the Verbal Address from the coordinates)
    final url = Uri.parse('https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=API_KEY');
    final response = await http.get(url);
    final resData = json.decode(response.body);
    final address = resData['results'][0]['formatted_address'];

    setState(() {                                          // Setting up the State.
      _pickedLocation = PlaceLocation(                     // Our selected location.
        latitude: latitude,
        longitude: longitude,
        address: address,
      );
      _isGettingLocation = false;                          // Stops the loading indicator.
    });

    widget.onSelectLocation(_pickedLocation!);             // Sends location back to parent widget.
  }

  void _getCurrentLocation() async {                       // Async function to get the current device location.
    Location location = Location();                        // Creating a location index.

    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;

    serviceEnabled = await location.serviceEnabled();      // Checks if location service is enabled or not.
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();    // Requests the users to grant access to the location.
      if (!serviceEnabled) {
        return;
      }
    }

    permissionGranted = await location.hasPermission();    // Checks for the location permission
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();                  // Request permmision if not granted
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    setState(() {
      _isGettingLocation = true;
    });

    locationData = await location.getLocation();           // Getting the current location.
    final lat = locationData.latitude;
    final lng = locationData.longitude;

    if (lat == null || lng == null) {
      return;
    }

    _savePlace(lat, lng);                                  // Saving the place (Using the current latitude and longitude)
  }

  void _selectOnMap() async {                              // This function opens map screen so that we pick location manually
    final pickedLocation = await Navigator.of(context).push<LatLng>(           // Open map screen and waits for the result.
      MaterialPageRoute(
        builder: (ctx) => const MapScreen(),
      ),
    );

    if (pickedLocation == null) {
      return;
    }

    _savePlace(pickedLocation.latitude, pickedLocation.longitude);        // Save the location, that user picked on map
  }

  @override
  Widget build(BuildContext context) {
    Widget previewContent = Text(                          // When we have nothing to display.
      'No location chosen',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
    );

    if (_pickedLocation != null) {
      previewContent = Image.network(                      // ****************** Image from the URL. ******************
        locationImage,                                     // locationimage has the Google Map image URL.
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    if (_isGettingLocation) {                              // When getting location is in progress, then spin loader.
      previewContent = const CircularProgressIndicator();
    }

    return Column(
      children: [
        Container(
          height: 170,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Theme.of(context).colorScheme.primary.withAlpha(51),
            ),
          ),
          child: previewContent,                           // Showing up the previewcontent (Total 3 cases)
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [                                      // Two text buttons.
            TextButton.icon(
              icon: const Icon(Icons.location_on),
              label: const Text('Get Current Location'),
              onPressed: _getCurrentLocation,
            ),
            TextButton.icon(
              icon: const Icon(Icons.map),
              label: const Text('Select on Map'),
              onPressed: _selectOnMap,
            ),
          ],
        ),
      ],
    );
  }
}
