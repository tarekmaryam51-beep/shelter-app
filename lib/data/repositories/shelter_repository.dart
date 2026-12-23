import '../models/app_user.dart';
import '../models/dashboard_stats.dart';
import '../models/pet.dart';
import '../models/pet_match.dart';
import '../models/shelter_request.dart';
import '../models/volunteer_opportunity.dart';

/// The only door between the app and its data.
///
/// The app uses `LocalShelterRepository` (SQLite). An online version could
/// implement the same methods later, and no screen would have to change.
/// Every method throws a `ShelterException` with a clear message if it fails.
abstract class ShelterRepository {
  // Accounts
  Future<AppUser> login(String email, String password);
  Future<AppUser> signUp(String name, String email, String password);
  Future<AppUser> updateUser(AppUser user);
  Future<void> logout();

  /// The user who was logged in when the app was closed, or null.
  Future<AppUser?> getSavedUser();

  // Pets
  Future<List<Pet>> getPets();
  Future<Pet> addPet(Pet pet);
  Future<void> updatePet(Pet pet);
  Future<void> deletePet(int petId);
  Future<Set<int>> getFavoriteIds(int userId);
  Future<void> setFavorite(int userId, int petId, bool isFavorite);

  // Volunteer opportunities
  Future<List<VolunteerOpportunity>> getOpportunities();

  // Requests. A customer sees only their own; the shelter staff see all.
  Future<List<ShelterRequest>> getRequests(AppUser user);
  Future<void> addRequest(ShelterRequest request);
  Future<void> updateRequestStatus(ShelterRequest request, RequestStatus status);
  Future<void> markRequestSeen(int requestId);
  Future<void> deleteRequest(int requestId);

  // Admin dashboard
  Future<DashboardStats> getDashboardStats();

  // App settings
  Future<String?> getSetting(String key);
  Future<void> saveSetting(String key, String value);

  /// Shelter AI: the best pets for the user's answers, chosen from [pets].
  Future<List<PetMatch>> recommendPets(PetPreferences prefs, List<Pet> pets);
}
