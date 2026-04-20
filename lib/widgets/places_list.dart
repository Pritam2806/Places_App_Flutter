import 'package:places_app/screens/place_detail.dart';
import 'package:flutter/material.dart';
import 'package:places_app/models/place.dart';

class PlacesList extends StatelessWidget {
  const PlacesList({super.key, required this.places});     // Constructor

  final List<Place> places;                                // List of all the places

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) {                                  // When no places to display
      return Center(
        child: Text(
          'No places added yet',
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
      );
    }

    return ListView.builder(                               // Converting the list in UI Elemtns
      itemCount: places.length,
      itemBuilder: (ctx, index) => ListTile(               // UI Element that converts list into list-tile
        leading: CircleAvatar(                             // Circular Avatar for profile image.
          radius: 26,
          backgroundImage: FileImage(places[index].image),
        ),
        title: Text(
          places[index].title,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        subtitle: Text(
          places[index].location.address,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        onTap: () {
          Navigator.of(context).push(                      // Navigating to some other screen
            MaterialPageRoute(
              builder: (ctx) => PlaceDetailScreen(place: places[index]),       // Moving to place detail screen.
            ),
          );
        },
      ),
    );
  }
}
