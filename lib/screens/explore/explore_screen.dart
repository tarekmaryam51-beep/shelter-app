import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/pet.dart';
import '../../providers/pets_provider.dart';
import '../../widgets/pet_card.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/pill_row.dart';
import '../../widgets/search_field.dart';
import '../../widgets/state_views.dart';
import '../pet_details/pet_details_screen.dart';

/// Browse Animals: search, filter by type / age / location / saved, and a pet grid.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<PetsProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Find your companion', style: theme.textTheme.headlineMedium),
            Text('Meet your new best friend today!', style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            SearchField(onChanged: provider.search, initialValue: provider.query),
            const SizedBox(height: AppSpacing.md),
            _Filters(provider: provider),
            const SizedBox(height: AppSpacing.lg),
            Text('Pets looking for home!', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Expanded(child: _PetGrid(provider: provider)),
          ],
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.provider});

  final PetsProvider provider;

  Future<void> _pickAge(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showModalBottomSheet<AgeFilter>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final age in AgeFilter.values)
              ListTile(
                title: Text(age.label),
                trailing: provider.age == age ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, age),
              ),
          ],
        ),
      ),
    );
    if (picked != null) provider.filterByAge(picked);
  }

  Future<void> _pickLocation(BuildContext context) async {
    // An empty string means "any location".
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: const Text('Any location'), onTap: () => Navigator.pop(context, '')),
            for (final location in provider.locations)
              ListTile(
                title: Text(location),
                trailing: provider.location == location ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, location),
              ),
          ],
        ),
      ),
    );
    if (picked != null) provider.filterByLocation(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final types = [
      PillChip(label: 'All', selected: provider.type == null, onTap: () => provider.filterByType(null)),
      PillChip(
        label: 'Dogs',
        selected: provider.type == PetType.dog,
        onTap: () => provider.filterByType(PetType.dog),
      ),
      PillChip(
        label: 'Cats',
        selected: provider.type == PetType.cat,
        onTap: () => provider.filterByType(PetType.cat),
      ),
    ];
    final more = [
      PillChip(
        label: provider.age == AgeFilter.any ? 'Age' : provider.age.label,
        icon: Icons.tune,
        selected: provider.age != AgeFilter.any,
        onTap: () => _pickAge(context),
      ),
      PillChip(
        label: provider.location ?? 'Location',
        icon: Icons.location_on_outlined,
        selected: provider.location != null,
        onTap: () => _pickLocation(context),
      ),
      PillChip(
        label: 'Saved',
        icon: provider.favoritesOnly ? Icons.favorite : Icons.favorite_border,
        selected: provider.favoritesOnly,
        onTap: () => provider.showFavoritesOnly(!provider.favoritesOnly),
      ),
    ];

    return Column(
      spacing: AppSpacing.sm,
      children: [PillRow(children: types), PillRow(children: more)],
    );
  }
}

class _PetGrid extends StatelessWidget {
  const _PetGrid({required this.provider});

  final PetsProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) return const LoadingView();
    if (provider.error != null) return ErrorView(message: provider.error!, onRetry: provider.loadPets);

    final pets = provider.filteredPets;
    if (pets.isEmpty) {
      return EmptyView(
        icon: Icons.search_off,
        title: provider.favoritesOnly ? 'No saved pets here' : 'No pets found',
        message: provider.favoritesOnly
            ? 'Tap the heart on a pet to save it, or clear the filters.'
            : 'Try another name or clear the filters.',
        actionLabel: 'Clear filters',
        onAction: provider.clearFilters,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // 2 columns on phones, more on tablets.
        final columns = (constraints.maxWidth / 180).floor().clamp(2, 5);
        return RefreshIndicator(
          onRefresh: provider.loadPets,
          child: GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: PetCard.aspectRatio,
            ),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index];
              return PetCard(
                pet: pet,
                heroPrefix: 'explore',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.petDetails,
                  arguments: PetDetailsArgs(pet: pet, heroTag: 'explore-${pet.id}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
