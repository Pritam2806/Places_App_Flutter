import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:places_app/screens/add_place.dart';
import 'package:places_app/widgets/places_list.dart';
import 'package:places_app/providers/user_places.dart';

class PlacesScreen extends ConsumerStatefulWidget {        // Riverpod StatefullWidget
  const PlacesScreen({super.key});

  @override
  ConsumerState<PlacesScreen> createState() {
    return _PlacesScreenState();
  }
}

class _PlacesScreenState extends ConsumerState<PlacesScreen> {
  late Future<void> _placesFuture;                         // Future variable to store the places (It's a Function)                      

  @override
  void initState() {                                       // Loads places from storage. Runs once when the widget initialises
    super.initState();
    _placesFuture = ref.read(userPlacesProvider.notifier).loadPlaces();
    // ref.read(...) is Riverpod method that reads a provider once, without subscribing to updates.
  }

  @override
  Widget build(BuildContext context) {
    final userPlaces = ref.watch(userPlacesProvider);      
    // Watches the userPlacesProvider to get current places list (rebuilds when it changes)

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Places'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).push(                  // Navigating to AddPlaceScreen
                MaterialPageRoute(
                  builder: (ctx) => const AddPlaceScreen(),        
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FutureBuilder(
          future: _placesFuture,                           // All the Places stored till now (It is a Future Variable)
          builder: (context, snapshot) =>                  // snapshot represents the current state
              snapshot.connectionState == ConnectionState.waiting      // Checking whether future is running or waiting for result.
                  ? const Center(child: CircularProgressIndicator())   // Loading Spinner while fetching
                  : PlacesList(
                      places: userPlaces,                              // userplaces is a list
                    ),
        ),
      ),
    );
  }
}
