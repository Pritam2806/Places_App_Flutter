import 'dart:io';
import 'package:places_app/models/place.dart';
import 'package:places_app/widgets/location_input.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:places_app/widgets/image_input.dart';
import 'package:places_app/providers/user_places.dart';

class AddPlaceScreen extends ConsumerStatefulWidget {      // Riverpod Stateful Widget
  const AddPlaceScreen({super.key});

  @override
  ConsumerState<AddPlaceScreen> createState() {
    return _AddPlaceScreenState();
  }
}

class _AddPlaceScreenState extends ConsumerState<AddPlaceScreen> {
  final _titleController = TextEditingController();        // Creates a controller to manage the title text input.
  File? _selectedImage;                                    // Stores the selected image file.
  PlaceLocation? _selectedLocation;                        // Stores the selected location.

  void _savePlace() {                                      // Method to save new place
    final enteredTitle = _titleController.text;            // User input

    if (enteredTitle.isEmpty || _selectedImage == null || _selectedLocation == null) {
      return;                                              // Input constraints
    }

    ref                                                    // Calls the provider's addPlace method to save the new place.
        .read(userPlacesProvider.notifier)
        .addPlace(enteredTitle, _selectedImage!, _selectedLocation!);            // Non-null values.

    Navigator.of(context).pop();                           // Closes the current screen and move back
  }

  @override 
  void dispose() {                                         // Cleans up resources when the widget is removed.
    _titleController.dispose();                            // Disposes of the text controller to free memory.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add new Place'),
      ),
      body: SingleChildScrollView(                         // Scrolling behaviour
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Title'),
              controller: _titleController,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            ImageInput(                                    // Custom widget for image selection.
              onPickImage: (image) {                       // Function body.
                _selectedImage = image;                    // updates _selectedImage when picked.
              },
            ),
            const SizedBox(height: 10),
            LocationInput(                                 // Custom widget for location selection.
              onSelectLocation: (location) {               // Function body
                _selectedLocation = location;              // updates _selectedLocation when selected.
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _savePlace,                       // Save the Location
              icon: const Icon(Icons.add),                 // Icon on the button
              label: const Text('Add Place'),
            ),
          ],
        ),
      ),
    );
  }
}
