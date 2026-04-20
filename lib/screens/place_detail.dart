import 'package:flutter/material.dart';

import 'package:places_app/screens/map.dart';
import 'package:places_app/models/place.dart';

class PlaceDetailScreen extends StatelessWidget {          // No change in the UI in the screen
  const PlaceDetailScreen({super.key, required this.place});

  final Place place;

  String get locationImage {                               // Generates Google Static Map image URL
    final lat = place.location.latitude;
    final lng = place.location.longitude;
    return 'https://maps.googleapis.com/maps/api/staticmap?center=$lat,$lng&zoom=16&size=600x300&maptype=roadmap&markers=color:red%7Clabel:A%7C$lat,$lng&key=API_KEY';
  }                                                        // Builds URL dynamically
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(place.title),
      ),
      body: Stack(                                         // Stack used for piling things one above the other
        children: [
          Image.file(
            place.image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Column(
              children: [
                GestureDetector(                           // Makes the Widget clickable.
                  onTap: () {
                    Navigator.of(context).push(            // Navigating to the new screen.
                      MaterialPageRoute(
                        builder: (ctx) => MapScreen(       // Going to map screen for selecting the location.
                          location: place.location,
                          isSelecting: false,
                        ),
                      ),
                    );
                  },
                  child: CircleAvatar(                     // Small Circular Widget for profile.
                    radius: 70,
                    backgroundImage: NetworkImage(locationImage),              // Loads static map image from URL.
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black54,                    // Transparent black.
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Text(
                    place.location.address,                // Displaying the name of the location on the Map.
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
