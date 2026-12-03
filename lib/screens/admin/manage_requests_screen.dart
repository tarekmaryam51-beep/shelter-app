import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/models/shelter_request.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/request_card.dart';
import '../../widgets/state_views.dart';

/// Admin review list, used for both Manage Requests (adoption, volunteer)
/// and Manage Reports (rescue). Tapping an item changes its status,
/// and the customer sees the new status in My Requests.
class ManageRequestsScreen extends StatelessWidget {
  const ManageRequestsScreen({super.key, required this.title, required this.types});

  final String title;
  final List<RequestType> types;

  Future<void> _changeStatus(BuildContext context, ShelterRequest request) async {
    final colors = Theme.of(context).colorScheme;
    final picked = await showModalBottomSheet<RequestStatus>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final status in RequestStatus.values)
              ListTile(
                title: Text(status.label),
                trailing: status == request.status ? Icon(Icons.check_circle, color: colors.primary) : null,
                onTap: () => Navigator.pop(context, status),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    context.read<RequestsProvider>().updateStatus(request.id, picked);
    AppFeedback.snack(context, '${request.title}: ${picked.label}');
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
                            return Text('Tap an item to change its status.', style: theme.textTheme.bodyMedium);
                          }
                          final request = requests[index - 1];
                          return RequestCard(request: request, onTap: () => _changeStatus(context, request));
                        },
                      ),
      ),
    );
  }
}
