import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/pet.dart';
import '../../providers/pets_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/state_views.dart';

/// Admin list of every animal, with a switch for its availability.
/// Animals that are switched off are hidden from Home and Explore.
class ManageAnimalsScreen extends StatelessWidget {
  const ManageAnimalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<PetsProvider>();
    final pets = provider.allPets;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Animals')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: provider.isLoading
                  ? const LoadingView()
                  : provider.error != null
                      ? ErrorView(message: provider.error!, onRetry: provider.loadPets)
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: pets.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final pet = pets[index];
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                      child: Image.asset(pet.imagePath, width: 64, height: 64, fit: BoxFit.cover),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            pet.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleMedium,
                                          ),
                                          Text('${pet.typeLabel} • ${pet.ageLabel}', style: theme.textTheme.bodySmall),
                                          Text(
                                            pet.isAvailable ? 'Available' : 'Not available',
                                            style: theme.textTheme.labelMedium?.copyWith(
                                              color: pet.isAvailable
                                                  ? theme.colorScheme.secondary
                                                  : theme.colorScheme.error,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: pet.isAvailable,
                                      onChanged: (value) => provider.updatePet(
                                        pet.copyWith(status: value ? PetStatus.available : PetStatus.adopted),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: PrimaryButton(
                label: 'Add New Animal',
                icon: Icons.add,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.addAnimal),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
