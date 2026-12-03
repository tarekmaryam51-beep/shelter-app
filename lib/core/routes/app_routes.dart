import 'package:flutter/material.dart';

import '../../data/models/pet.dart';
import '../../screens/adoption/adoption_form_screen.dart';
import '../../screens/admin/add_animal_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/sign_up_screen.dart';
import '../../screens/confirmation/confirmation_screen.dart';
import '../../screens/main/main_shell.dart';
import '../../screens/pet_details/pet_details_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/settings_screen.dart';
import '../../screens/report_stray/report_stray_screen.dart';
import '../../screens/splash/splash_screen.dart';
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
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String adminDashboard = '/admin-dashboard';
  static const String addAnimal = '/add-animal';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      splash => const SplashScreen(),
      login => const LoginScreen(),
      signUp => const SignUpScreen(),
      main => const MainShell(),
      petDetails => PetDetailsScreen(args: args as PetDetailsArgs),
      adoptionForm => AdoptionFormScreen(pet: args as Pet),
      confirmation => ConfirmationScreen(message: args as String?),
      reportStray => const ReportStrayScreen(),
      volunteer => const VolunteerScreen(),
      editProfile => const EditProfileScreen(),
      AppRoutes.settings => const SettingsScreen(),
      adminDashboard => const AdminDashboardScreen(),
      addAnimal => const AddAnimalScreen(),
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
