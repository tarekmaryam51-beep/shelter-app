import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/pet.dart';
import '../../providers/pets_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_image.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/state_views.dart';

/// Admin list of every animal. The menu of each one edits it, changes its
/// status or deletes it. Customers see only the available animals.
class ManageAnimalsScreen extends StatelessWidget {
  const ManageAnimalsScreen({super.key});

  void _edit(BuildContext context, Pet pet) => Navigator.pushNamed(context, AppRoutes.addAnimal, arguments: pet);

  Future<void> _setStatus(BuildContext context, Pet pet, PetStatus status) async {
    final provider = context.read<PetsProvider>();
    final saved = await AppFeedback.attempt(context, () => provider.updatePet(pet.copyWith(status: status)));
    if (saved && context.mounted) AppFeedback.snack(context, '${pet.name}: ${status.label}');
  }

  Future<void> _delete(BuildContext context, Pet pet) async {
    final provider = context.read<PetsProvider>();
    final confirmed = await AppFeedback.confirm(
      context,
      title: 'Delete ${pet.name}?',
      message: 'This cannot be undone.',
      yes: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    final deleted = await AppFeedback.attempt(context, () => provider.deletePet(pet));
    if (deleted && context.mounted) AppFeedback.snack(context, '${pet.name} was deleted');
  }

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
                      : pets.isEmpty
                          ? const EmptyView(
                              icon: Icons.pets,
                              title: 'No animals yet',
                              message: 'Add the first animal with the button below.',
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              itemCount: pets.length,
                              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                              itemBuilder: (_, index) {
                                final pet = pets[index];
                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                          child: AppImage(pet.imagePath, width: 64, height: 64),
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
                                              Text('${pet.typeLabel} • ${pet.ageLabel}',
                                                  style: theme.textTheme.bodySmall),
                                              Text(
                                                pet.status.label,
                                                style: theme.textTheme.labelMedium?.copyWith(
                                                  color: pet.isAvailable
                                                      ? theme.colorScheme.secondary
                                                      : theme.colorScheme.error,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton<VoidCallback>(
                                          tooltip: 'Options for ${pet.name}',
                                          // Each menu item holds the function it runs.
                                          onSelected: (action) => action(),
                                          itemBuilder: (_) => [
                                            PopupMenuItem(value: () => _edit(context, pet), child: const Text('Edit')),
                                            for (final status in PetStatus.values)
                                              if (status != pet.status)
                                                PopupMenuItem(
                                                  value: () => _setStatus(context, pet, status),
                                                  child: Text('Mark as ${status.label}'),
                                                ),
                                            PopupMenuItem(
                                                value: () => _delete(context, pet), child: const Text('Delete')),
                                          ],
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
