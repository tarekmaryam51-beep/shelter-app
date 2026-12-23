import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/pet.dart';
import '../../data/models/shelter_request.dart';
import '../../providers/pets_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_image.dart';
import '../../widgets/pill_row.dart';
import '../../widgets/primary_button.dart';

/// What the Animal Details route needs: the pet and the Hero tag of its photo.
class PetDetailsArgs {
  const PetDetailsArgs({required this.pet, required this.heroTag});

  final Pet pet;
  final String heroTag;
}

class PetDetailsScreen extends StatelessWidget {
  const PetDetailsScreen({super.key, required this.args});

  final PetDetailsArgs args;

  @override
  Widget build(BuildContext context) {
    // The newest version from the database, in case the shelter changed it.
    final pet = context.watch<PetsProvider>().petById(args.pet.id) ?? args.pet;
    final alreadyApplied = context
        .watch<RequestsProvider>()
        .byType(RequestType.adoption)
        .any((r) => r.petId == pet.id && r.status != RequestStatus.rejected);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isFavorite = context.select<PetsProvider, bool>((p) => p.isFavorite(pet));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: colors.surface,
            leadingWidth: 48 + AppSpacing.lg,
            leading: const Padding(
              padding: EdgeInsets.only(left: AppSpacing.lg),
              child: _CircleButton(child: BackButton()),
            ),
            actionsPadding: const EdgeInsets.only(right: AppSpacing.lg),
            actions: [
              _CircleButton(
                child: IconButton(
                  icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: colors.error),
                  onPressed: () => AppFeedback.attempt(
                    context,
                    () => context.read<PetsProvider>().toggleFavorite(pet),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: args.heroTag,
                child: AppImage(pet.imagePath),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(pet.name, style: theme.textTheme.headlineMedium)),
                    Icon(Icons.pets, size: 40, color: colors.tertiary),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                PillRow(
                  children: [
                    _InfoChip(icon: Icons.cake_outlined, label: pet.ageLabel),
                    _InfoChip(icon: pet.gender == PetGender.male ? Icons.male : Icons.female, label: pet.genderLabel),
                    _InfoChip(icon: Icons.health_and_safety_outlined, label: pet.health),
                    _InfoChip(icon: Icons.location_on_outlined, label: pet.location),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('About ${pet.name}', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(pet.description, style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.home, size: 40, color: colors.onPrimary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Shelter Information',
                                style: theme.textTheme.bodySmall?.copyWith(color: colors.onPrimary)),
                            Text(pet.shelterName,
                                style: theme.textTheme.titleMedium?.copyWith(color: colors.onPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: alreadyApplied
                      ? 'Application Sent'
                      : pet.isAvailable
                          ? 'Apply for Adoption'
                          : pet.status.label,
                  // A null onPressed disables the button.
                  onPressed: alreadyApplied || !pet.isAvailable
                      ? null
                      : () => Navigator.pushNamed(context, AppRoutes.adoptionForm, arguments: pet),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: theme.colorScheme.primary),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: theme.textTheme.labelMedium)),
        ],
      ),
    );
  }
}

/// White circle behind the back / favourite buttons so they show on photos.
class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: DecoratedBox(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface.withAlpha(220), shape: BoxShape.circle),
        child: child,
      ),
    );
  }
}
