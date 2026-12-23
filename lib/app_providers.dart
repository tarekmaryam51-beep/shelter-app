import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'data/repositories/shelter_repository.dart';
import 'data/services/photo_service.dart';
import 'providers/auth_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/pets_provider.dart';
import 'providers/requests_provider.dart';
import 'providers/settings_provider.dart';

/// Loads the saved settings and session, then builds every provider of the
/// app on top of one [repository]. Used by `main.dart` and by the tests.
Future<List<SingleChildWidget>> createProviders(
  ShelterRepository repository, {
  PhotoService photos = const PhotoService(),
}) async {
  final settings = SettingsProvider(repository);
  final auth = AuthProvider(repository);
  final pets = PetsProvider(repository);
  final requests = RequestsProvider(repository);

  // When someone logs in or out, load their own favourites and requests.
  auth.addListener(() {
    pets.setUser(auth.user);
    requests.setUser(auth.user);
  });

  await settings.load();
  await auth.restoreSession();

  return [
    Provider<ShelterRepository>.value(value: repository),
    Provider<PhotoService>.value(value: photos),
    ChangeNotifierProvider.value(value: settings),
    ChangeNotifierProvider.value(value: auth),
    ChangeNotifierProvider.value(value: pets),
    ChangeNotifierProvider.value(value: requests),
    ChangeNotifierProvider(create: (_) => NavigationProvider()),
  ];
}
