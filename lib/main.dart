import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:places_app/screens/places.dart';

// Our own color theme for the app.
final colorScheme = ColorScheme.fromSeed(
  brightness: Brightness.dark,                            // Sets the dark mode
  seedColor: const Color.fromARGB(255, 102, 6, 247),    // Uses purple as base color for generating entire colorscheme
  surface: const Color.fromARGB(255, 56, 49, 66),       // Sets the background surface color to dark gray
);

final theme = ThemeData().copyWith(                       // Customising the default Themedata
  scaffoldBackgroundColor: colorScheme.surface,           // Scaffold background matched with colorscheme
  colorScheme: colorScheme,
  textTheme: GoogleFonts.ubuntuCondensedTextTheme().copyWith(      // Text font as ubuntuCondensed
    titleSmall: GoogleFonts.ubuntuCondensed(
      fontWeight: FontWeight.bold,
    ),
    titleMedium: GoogleFonts.ubuntuCondensed(
      fontWeight: FontWeight.bold,
    ),
    titleLarge: GoogleFonts.ubuntuCondensed(
      fontWeight: FontWeight.bold,
    ),
  ),
);

void main() {
  runApp(
    const ProviderScope(child: MyApp()),                  // ProviderScope because of the Riverpod state management
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Great Places',
      theme: theme,
      home: const PlacesScreen(),                         // PlacesScreen as the home screen.
    );
  }
}