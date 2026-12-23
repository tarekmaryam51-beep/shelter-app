import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'app_providers.dart';
import 'core/theme/app_theme.dart';
import 'data/database/app_database.dart';
import 'data/repositories/local_shelter_repository.dart';
import 'widgets/state_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _start();
}

/// Opens the database, then shows the app.
Future<void> _start() async {
  try {
    final database = await AppDatabase.open();
    final providers = await createProviders(LocalShelterRepository(database));
    runApp(MultiProvider(providers: providers, child: const ShelterApp()));
  } catch (error) {
    debugPrint('Could not start: $error');
    runApp(const _StartErrorApp());
  }
}

/// Shown if the database cannot be opened, instead of a crash.
class _StartErrorApp extends StatelessWidget {
  const _StartErrorApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          body: ErrorView(message: 'Shelter could not open its saved data.', onRetry: _start),
        ),
      );
}
