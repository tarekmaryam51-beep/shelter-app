import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/repositories/shelter_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/pets_provider.dart';
import 'providers/requests_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  // Swap MockShelterRepository for a real API repository in a later phase.
  const ShelterRepository repository = MockShelterRepository();

  runApp(
    MultiProvider(
      providers: [
        Provider<ShelterRepository>.value(value: repository),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(repository)),
        ChangeNotifierProvider(create: (_) => PetsProvider(repository)..loadPets()),
        ChangeNotifierProvider(create: (_) => RequestsProvider(repository)..loadRequests()),
      ],
      child: const ShelterApp(),
    ),
  );
}
