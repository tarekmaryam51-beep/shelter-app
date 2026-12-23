import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/navigation_provider.dart';
import '../../providers/requests_provider.dart';
import '../../providers/settings_provider.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../requests/my_requests_screen.dart';

/// Holds the four bottom-navigation tabs: Home, Explore, Requests, Profile.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _tabs = [HomeScreen(), ExploreScreen(), MyRequestsScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    // The badge tells the customer that the shelter answered a request.
    final notificationsOn = context.watch<SettingsProvider>().notificationsOn;
    final updates = context.watch<RequestsProvider>().updatesCount;

    return PopScope(
      // Back on any tab returns to Home before leaving the app.
      canPop: nav.index == NavigationProvider.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) nav.goTo(NavigationProvider.home);
      },
      child: Scaffold(
        body: IndexedStack(index: nav.index, children: _tabs),
        bottomNavigationBar: NavigationBar(
          selectedIndex: nav.index,
          onDestinationSelected: nav.goTo,
          destinations: [
            const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            const NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
            NavigationDestination(
              icon: Badge.count(
                count: updates,
                isLabelVisible: notificationsOn && updates > 0,
                child: const Icon(Icons.assignment_outlined),
              ),
              selectedIcon: const Icon(Icons.assignment),
              label: 'Requests',
            ),
            const NavigationDestination(
                icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
