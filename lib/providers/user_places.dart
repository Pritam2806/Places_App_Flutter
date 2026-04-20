import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart' as syspaths;      
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sql;         // Provides the SQLite database API for opening and querying databases.
import 'package:sqflite/sqlite_api.dart';
import 'package:places_app/models/place.dart';

// Note - [Database - "places"] and the [table is "user_places"]
// Defines a private async helper that returns a SQLite database connection.
Future<Database> _getDatabase() async {
  final dbPath = await sql.getDatabasesPath();             // Gets platform-specific folder path where SQLite databases are stored.
  final db = await sql.openDatabase(                       // Opens (or creates) "places.db" in that folder.
    path.join(dbPath, 'places.db'),                        // Builds a platform-safe file path for the database file.
    onCreate: (db, version) {                              // If the database is created for the first time then -
      return db.execute(                                   // Execute the SQL table creation.
          'CREATE TABLE user_places(id TEXT PRIMARY KEY, title TEXT, image TEXT, lat REAL, lng REAL, address TEXT)');
    },
    version: 1,
  );
  return db;                                               // Returns the open database instance.
}

// Defines a "Riverpod notifier" managing a list of Place objects.
class UserPlacesNotifier extends StateNotifier<List<Place>> {
  UserPlacesNotifier() : super(const []);                  // Initializes state as an empty list.

  // Below Function Loads saved place entries from the database.
  Future<void> loadPlaces() async {
    final db = await _getDatabase();                       // Opens the database
    final data = await db.query('user_places');            // Reads all rows from the user_places table.
    final places = data
        .map(                                              // Converts each database row into a Place object
          (row) => Place(
            id: row['id'] as String,
            title: row['title'] as String,
            image: File(row['image'] as String),
            location: PlaceLocation(
              latitude: row['lat'] as double,
              longitude: row['lng'] as double,
              address: row['address'] as String,
            ),
          ),
        )
        .toList();

    state = places;                                   // Updates "notifier state" so "UI consumers" receive loaded list.
  }

  // Below Function adds a new place and stores it locally.
  void addPlace(String title, File image, PlaceLocation location) async {
    // Below three lines are connected.
    final appDir = await syspaths.getApplicationDocumentsDirectory();   // Gets the app documents directory to store the image file.
    final filename = path.basename(image.path);                         // Extracts the image file name from its path.
    final copiedImage = await image.copy('${appDir.path}/$filename');   // Copies the selected image into the app documents directory.

    // Creates a new Place instance.
    final newPlace = Place(title: title, image: copiedImage, location: location);

    final db = await _getDatabase();                       // Opens the database again.
    db.insert('user_places', {                             // Inserts the new place into the database with fields:
      'id': newPlace.id,
      'title': newPlace.title,
      'image': newPlace.image.path,
      'lat': newPlace.location.latitude,
      'lng': newPlace.location.longitude,
      'address': newPlace.location.address,
    });

    // Prepends the new place into the current state list so the UI updates immediately.
    state = [newPlace, ...state];                          
  }
}

// Exposes the notifier as a Riverpod provider.
final userPlacesProvider = StateNotifierProvider<UserPlacesNotifier, List<Place>>(
  (ref) => UserPlacesNotifier(),                // Creates a UserPlacesNotifier instance when the provider is first used.
);
