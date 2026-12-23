import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/pets_provider.dart';
import '../../widgets/pet_card.dart';
import '../../widgets/quick_action_card.dart';
import '../../widgets/search_field.dart';
import '../../widgets/section_title.dart';
import '../../widgets/state_views.dart';
import '../pet_details/pet_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nav = context.read<NavigationProvider>();
    final pets = context.read<PetsProvider>();

    void openExplore() {
      pets.showFavoritesOnly(false);
      nav.goTo(NavigationProvider.explore);
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: pets.loadPets,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              'Hello, Animal Lover!',
              style: theme.textTheme.headlineMedium?.copyWith(color: theme.colorScheme.tertiary),
            ),
            Text(
              'Find Your New Best Friend',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Tapping search opens the Explore tab where search works.
            SearchField(readOnly: true, onTap: openExplore, onChanged: (_) {}),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.pets,
                    label: 'Adopt a Pet',
                    onTap: openExplore,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.campaign_outlined,
                    label: 'Report a Stray',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.reportStray),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.favorite,
                    label: 'Volunteer',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.volunteer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const _AskAiBanner(),
            const SizedBox(height: AppSpacing.xl),
            SectionTitle(
              title: 'Pets Looking for a Home',
              actionLabel: 'See all',
              onAction: openExplore,
            ),
            const SizedBox(height: AppSpacing.sm),
            const _FeaturedPets(),
          ],
        ),
      ),
    );
  }
}

/// Opens Shelter AI, the chat that recommends the best pet for the user.
class _AskAiBanner extends StatelessWidget {
  const _AskAiBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      color: colors.secondary,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.petAdvisor),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.primary,
                child: Icon(Icons.auto_awesome, color: colors.onPrimary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Which pet suits you?',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: colors.onSecondary, fontWeight: FontWeight.w600)),
                    Text('Ask Shelter AI for a match',
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.onSecondary)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: colors.onSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal list of the featured pets.
class _FeaturedPets extends StatelessWidget {
  const _FeaturedPets();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetsProvider>();
    final available = provider.availablePets;
    final featured = available.where((pet) => pet.isFeatured).toList();
    // When all the featured pets are adopted, show the newest pets instead.
    final pets = featured.isNotEmpty ? featured : available.reversed.take(4).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Two cards fill the row, the same size as the cards on Explore.
        final width = ((constraints.maxWidth - AppSpacing.md) / 2).clamp(0.0, 200.0);
        return SizedBox(
          height: width / PetCard.aspectRatio,
          child: provider.isLoading
              ? const LoadingView()
              : provider.error != null
                  ? ErrorView(message: provider.error!, onRetry: provider.loadPets)
                  : pets.isEmpty
                      ? const EmptyView(
                          icon: Icons.pets,
                          title: 'Every pet found a home!',
                          message: 'New pets will appear here soon.',
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: pets.length,
                          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final pet = pets[index];
                            return SizedBox(
                              width: width,
                              child: PetCard(
                                pet: pet,
                                heroPrefix: 'home',
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.petDetails,
                                  arguments: PetDetailsArgs(pet: pet, heroTag: 'home-${pet.id}'),
                                ),
                              ),
                            );
                          },
                        ),
        );
      },
    );
  }
}
