import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_spacing.dart';
import '../data/models/pet.dart';
import '../providers/pets_provider.dart';
import 'app_feedback.dart';
import 'app_image.dart';

/// Pet card used on Home and Explore: photo, name, age and a heart.
/// The photo is a Hero, so it flies into the Animal Details screen.
class PetCard extends StatelessWidget {
  const PetCard({super.key, required this.pet, required this.onTap, this.heroPrefix = 'pet'});

  /// Width / height of every pet card in the app.
  static const double aspectRatio = 0.72;

  final Pet pet;
  final VoidCallback onTap;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isFavorite = context.select<PetsProvider, bool>((p) => p.isFavorite(pet));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: '$heroPrefix-${pet.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: AppImage(pet.imagePath, width: double.infinity),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(color: colors.tertiary),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites',
                    // Saved in the database for this user.
                    onPressed: () => AppFeedback.attempt(
                      context,
                      () => context.read<PetsProvider>().toggleFavorite(pet),
                    ),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isFavorite),
                        color: colors.error,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '${pet.ageLabel} • ${pet.location}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
