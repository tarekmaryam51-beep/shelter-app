import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/models/shelter_request.dart';
import '../../providers/pets_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/request_card.dart';
import '../../widgets/request_details.dart';
import '../../widgets/state_views.dart';

/// Admin review list, used for both Manage Requests (adoption, volunteer)
/// and Manage Reports (rescue). Tapping an item shows all of its
/// answers, and the customer sees the new status in My Requests.
class ManageRequestsScreen extends StatelessWidget {
  const ManageRequestsScreen({super.key, required this.title, required this.types});

  final String title;
  final List<RequestType> types;

  /// Shows the whole request and lets the staff choose a new status.
  Future<void> _review(BuildContext context, ShelterRequest request) async {
    final requests = context.read<RequestsProvider>();
    final pets = context.read<PetsProvider>();
    final picked = await RequestDetails.show<RequestStatus>(
      context,
      RequestDetails(
        request: request,
        actions: [
          for (final status in RequestStatus.values)
            if (status != request.status)
              Builder(
                builder: (context) => ListTile(
                  title: Text('Mark as ${status.label}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(context, status),
                ),
              ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    final saved = await AppFeedback.attempt(context, () async {
      await requests.updateStatus(request, picked);
      await pets.loadPets(); // an approved adoption also changes the pet
    });
    if (saved && context.mounted) AppFeedback.snack(context, '${request.title}: ${picked.label}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<RequestsProvider>();
    final requests = [for (final type in types) ...provider.byType(type)];

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: provider.isLoading
            ? const LoadingView()
            : provider.error != null
                ? ErrorView(message: provider.error!, onRetry: provider.loadRequests)
                : requests.isEmpty
                    ? const EmptyView(
                        icon: Icons.inbox_outlined,
                        title: 'Nothing to review',
                        message: 'New submissions will appear here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: requests.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Text('Tap an item to read it and change its status.',
                                style: theme.textTheme.bodyMedium);
                          }
                          final request = requests[index - 1];
                          return RequestCard(request: request, onTap: () => _review(context, request));
                        },
                      ),
      ),
    );
  }
}
