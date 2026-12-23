import 'package:flutter/material.dart';

import '../../data/models/pet.dart';
import '../../data/models/shelter_request.dart';
import '../../data/models/volunteer_opportunity.dart';
import '../../screens/adoption/adoption_form_screen.dart';
import '../../screens/advisor/pet_advisor_screen.dart';
import '../../screens/admin/add_animal_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/admin/manage_animals_screen.dart';
import '../../screens/admin/manage_requests_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/sign_up_screen.dart';
import '../../screens/confirmation/confirmation_screen.dart';
import '../../screens/main/main_shell.dart';
import '../../screens/pet_details/pet_details_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/settings_screen.dart';
import '../../screens/report_stray/report_stray_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/volunteer/volunteer_form_screen.dart';
import '../../screens/volunteer/volunteer_screen.dart';

/// All named routes of the app, in one place.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String main = '/main'; // Bottom nav: Home, Explore, Requests, Profile
  static const String petDetails = '/pet-details';
  static const String adoptionForm = '/adoption-form';
  static const String confirmation = '/confirmation';
  static const String reportStray = '/report-stray';
  static const String volunteer = '/volunteer';
  static const String volunteerForm = '/volunteer-form';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String adminDashboard = '/admin-dashboard';
  static const String addAnimal = '/add-animal';
  static const String manageAnimals = '/manage-animals';
  static const String manageRequests = '/manage-requests';
  static const String manageReports = '/manage-reports';
  static const String petAdvisor = '/pet-advisor'; // Shelter AI chat

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      splash => const SplashScreen(),
      login => const LoginScreen(),
      signUp => const SignUpScreen(),
      main => const MainShell(),
      // Without its argument (e.g. a page refresh on the web) a route falls back to Splash.
      petDetails when args is PetDetailsArgs => PetDetailsScreen(args: args),
      adoptionForm when args is Pet => AdoptionFormScreen(pet: args),
      volunteerForm when args is VolunteerOpportunity => VolunteerFormScreen(opportunity: args),
      confirmation => ConfirmationScreen(message: args as String?),
      reportStray => const ReportStrayScreen(),
      volunteer => const VolunteerScreen(),
      editProfile => const EditProfileScreen(),
      AppRoutes.settings => const SettingsScreen(),
      adminDashboard => const AdminDashboardScreen(),
      addAnimal => AddAnimalScreen(pet: args as Pet?),
      manageAnimals => const ManageAnimalsScreen(),
      manageRequests => const ManageRequestsScreen(
          title: 'Manage Requests',
          types: [RequestType.adoption, RequestType.volunteer],
        ),
      petAdvisor => const PetAdvisorScreen(),
      manageReports => const ManageRequestsScreen(title: 'Manage Reports', types: [RequestType.rescue]),
      _ => const SplashScreen(),
    };
    return _FadeSlideRoute(page: page, settings: settings);
  }
}

/// Custom page transition: the new screen fades in while sliding up slightly.
class _FadeSlideRoute<T> extends PageRouteBuilder<T> {
  _FadeSlideRoute({required Widget page, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(curved),
                child: child,
              ),
            );
          },
        );
}
