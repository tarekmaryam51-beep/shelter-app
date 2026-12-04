import '../../core/constants/app_assets.dart';
import '../models/app_user.dart';
import '../models/dashboard_stats.dart';
import '../models/pet.dart';
import '../models/shelter_request.dart';
import '../models/volunteer_opportunity.dart';

/// All dummy data for Phase 2. Only [MockShelterRepository] reads this file,
/// so replacing it with a real API later does not touch the UI.
abstract final class MockData {
  // Order matches the Phase 1 Explore design; LoLo, Buddy and Max are featured on Home.
  static const List<Pet> pets = [
    Pet(
      id: 'p4',
      name: 'Lamis',
      type: PetType.cat,
      ageYears: 4,
      gender: PetGender.female,
      health: 'Healthy',
      location: 'Cairo',
      description: 'A fluffy, relaxed cat looking for a quiet home.',
      size: PetSize.small,
      energy: PetEnergy.calm,
      imagePath: AppAssets.lamis,
    ),
    Pet(
      id: 'p5',
      name: 'Simba',
      type: PetType.dog,
      ageYears: 5,
      gender: PetGender.male,
      health: 'Neutered',
      location: 'Mansoura',
      description: 'A small, curious dog who loves walks and treats.',
      size: PetSize.small,
      energy: PetEnergy.playful,
      imagePath: AppAssets.simba,
    ),
    Pet(
      id: 'p6',
      name: 'Basbosa',
      type: PetType.cat,
      ageYears: 2,
      gender: PetGender.female,
      health: 'Vaccinated',
      location: 'Giza',
      description: 'A playful tabby who gets along with other cats.',
      size: PetSize.small,
      energy: PetEnergy.playful,
      imagePath: AppAssets.basbosa,
    ),
    Pet(
      id: 'p7',
      name: 'Bold',
      type: PetType.dog,
      ageYears: 2,
      gender: PetGender.male,
      health: 'Healthy',
      location: 'Cairo',
      description: 'An energetic retriever who loves running in the garden.',
      size: PetSize.large,
      energy: PetEnergy.active,
      imagePath: AppAssets.bold,
    ),
    Pet(
      id: 'p2',
      name: 'LoLo',
      type: PetType.cat,
      ageYears: 3,
      gender: PetGender.female,
      health: 'Vaccinated',
      location: 'Giza',
      description: 'A chatty cat who enjoys sunny windows and gentle cuddles.',
      isFeatured: true,
      size: PetSize.small,
      energy: PetEnergy.calm,
      imagePath: AppAssets.lolo,
    ),
    Pet(
      id: 'p3',
      name: 'Buddy',
      type: PetType.dog,
      ageYears: 2,
      gender: PetGender.male,
      health: 'Healthy',
      location: 'Alexandria',
      description: 'A calm golden puppy who is great with children.',
      isFeatured: true,
      size: PetSize.large,
      energy: PetEnergy.calm,
      imagePath: AppAssets.buddy,
    ),
    Pet(
      id: 'p1',
      name: 'Max',
      type: PetType.dog,
      ageYears: 2,
      gender: PetGender.male,
      health: 'Healthy',
      location: 'Cairo',
      description: 'A friendly and playful dog who loves to be around people.',
      isFeatured: true,
      size: PetSize.medium,
      energy: PetEnergy.playful,
      imagePath: AppAssets.max,
    ),
  ];

  static const List<VolunteerOpportunity> opportunities = [
    VolunteerOpportunity(
      id: 'v1',
      title: 'Feeding Animals',
      date: 'Every Friday · 10 AM',
      place: 'Happy Tails Shelter',
      imagePath: AppAssets.feeding,
    ),
    VolunteerOpportunity(
      id: 'v2',
      title: 'Cleaning Shelter',
      date: 'Saturdays · 9 AM',
      place: 'Happy Tails Shelter',
      imagePath: AppAssets.cleaning,
    ),
    VolunteerOpportunity(
      id: 'v3',
      title: 'Helping at Adoption Events',
      date: 'Dec 20 · 12 PM',
      place: 'City Stars Mall, Cairo',
      imagePath: AppAssets.events,
    ),
  ];

  static final List<ShelterRequest> requests = [
    ShelterRequest(
      id: 'r1',
      type: RequestType.adoption,
      title: 'Max – Adoption',
      date: DateTime(2025, 4, 20),
      status: RequestStatus.pending,
      imagePath: AppAssets.max,
    ),
    ShelterRequest(
      id: 'r2',
      type: RequestType.rescue,
      title: 'Rescue Report',
      date: DateTime(2025, 4, 15),
      status: RequestStatus.approved,
      imagePath: AppAssets.strayCat,
    ),
    ShelterRequest(
      id: 'r3',
      type: RequestType.volunteer,
      title: 'Volunteer App',
      date: DateTime(2025, 4, 10),
      status: RequestStatus.inProgress,
      imagePath: AppAssets.volunteerBadge,
    ),
  ];

  static const AppUser user = AppUser(
    name: 'Sara Ahmed',
    email: 'sara@email.com',
    phone: '01012345678',
  );

  static const AppUser admin = AppUser(
    name: 'Shelter Admin',
    email: 'admin@shelter.com',
    isAdmin: true,
  );

  static const DashboardStats stats = DashboardStats(
    totalAnimals: 120,
    available: 85,
    pendingRequests: 45,
    newReports: 12,
  );

  static const List<String> animalTypes = ['Dog', 'Cat', 'Bird', 'Other'];
  static const List<String> conditions = ['Healthy', 'Injured', 'Sick', 'Hungry', 'Lost'];
  static const List<String> genders = ['Male', 'Female'];
  static const List<String> ages = ['< 1 year', '1–3 years', '3–6 years', '6+ years'];
  static const List<String> statuses = ['Available', 'Adopted', 'Under treatment'];
}
