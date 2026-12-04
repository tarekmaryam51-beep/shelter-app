import '../advisor/pet_matcher.dart';
import '../mock/mock_data.dart';
import '../models/app_user.dart';
import '../models/dashboard_stats.dart';
import '../models/pet.dart';
import '../models/pet_match.dart';
import '../models/shelter_request.dart';
import '../models/volunteer_opportunity.dart';

/// The only door between the UI and the data.
/// In Phase 3 an `ApiShelterRepository` can implement the same methods
/// with real HTTP calls, and no screen has to change.
abstract class ShelterRepository {
  Future<AppUser> login(String email, String password);
  Future<AppUser> signUp(String name, String email, String password);
  Future<List<Pet>> getPets();
  Future<List<VolunteerOpportunity>> getOpportunities();
  Future<List<ShelterRequest>> getRequests();
  Future<DashboardStats> getDashboardStats();

  /// Shelter AI: the best pets for the user's answers, chosen from [pets].
  Future<List<PetMatch>> recommendPets(PetPreferences prefs, List<Pet> pets);
}

/// Serves the mock data from [MockData] with a short fake delay,
/// so the app can show its loading states.
class MockShelterRepository implements ShelterRepository {
  const MockShelterRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  @override
  Future<AppUser> login(String email, String password) async {
    await Future<void>.delayed(delay);
    // Any email containing "admin" opens the admin dashboard.
    if (email.toLowerCase().contains('admin')) return MockData.admin;
    return MockData.user.copyWith(email: email);
  }

  @override
  Future<AppUser> signUp(String name, String email, String password) async {
    await Future<void>.delayed(delay);
    return AppUser(name: name, email: email);
  }

  @override
  Future<List<Pet>> getPets() async {
    await Future<void>.delayed(delay);
    return List.of(MockData.pets);
  }

  @override
  Future<List<VolunteerOpportunity>> getOpportunities() async {
    await Future<void>.delayed(delay);
    return List.of(MockData.opportunities);
  }

  @override
  Future<List<ShelterRequest>> getRequests() async {
    await Future<void>.delayed(delay);
    return List.of(MockData.requests);
  }

  @override
  Future<DashboardStats> getDashboardStats() async {
    await Future<void>.delayed(delay);
    return MockData.stats;
  }

  @override
  Future<List<PetMatch>> recommendPets(PetPreferences prefs, List<Pet> pets) async {
    await Future<void>.delayed(delay);
    return PetMatcher.rank(prefs, pets);
  }
}
