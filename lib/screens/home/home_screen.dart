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

    return SafeArea(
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
          SearchField(readOnly: true, onTap: () => nav.goTo(NavigationProvider.explore), onChanged: (_) {}),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: QuickActionCard(
                  icon: Icons.pets,
                  label: 'Adopt a Pet',
                  onTap: () => nav.goTo(NavigationProvider.explore),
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
          const SizedBox(height: AppSpacing.xl),
          SectionTitle(
            title: 'Pets Looking for a Home',
            actionLabel: 'See all',
            onAction: () => nav.goTo(NavigationProvider.explore),
          ),
          const SizedBox(height: AppSpacing.sm),
          const _FeaturedPets(),
        ],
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
    final pets = provider.availablePets.where((pet) => pet.isFeatured).toList();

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
