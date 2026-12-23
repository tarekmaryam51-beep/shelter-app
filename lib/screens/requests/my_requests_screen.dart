import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/models/shelter_request.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/pill_row.dart';
import '../../widgets/request_card.dart';
import '../../widgets/request_details.dart';
import '../../widgets/state_views.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  /// Shows what the user sent. A request can be cancelled while it is pending.
  Future<void> _openDetails(BuildContext context, ShelterRequest request) async {
    final provider = context.read<RequestsProvider>();
    final wantsToCancel = await RequestDetails.show<bool>(
      context,
      RequestDetails(
        request: request,
        actions: [
          if (request.status == RequestStatus.pending)
            Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                child: const Text('Cancel Request'),
              ),
            ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (wantsToCancel != true) {
      await AppFeedback.attempt(context, () => provider.markSeen(request));
      return;
    }

    final confirmed = await AppFeedback.confirm(
      context,
      title: 'Cancel this request?',
      message: '"${request.title}" will be deleted.',
      yes: 'Yes, cancel it',
    );
    if (!confirmed || !context.mounted) return;
    final deleted = await AppFeedback.attempt(context, () => provider.deleteRequest(request));
    if (deleted && context.mounted) AppFeedback.snack(context, 'Request cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<RequestsProvider>();
    final selectedType = provider.selectedType;
    final requests = provider.byType(selectedType);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('My Requests', textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            PillRow(
              children: [
                for (final type in RequestType.values)
                  PillChip(
                    label: type.label,
                    selected: selectedType == type,
                    onTap: () => provider.selectType(type),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: provider.isLoading
                    ? const LoadingView()
                    : provider.error != null
                        ? ErrorView(message: provider.error!, onRetry: provider.loadRequests)
                        : requests.isEmpty
                            ? EmptyView(
                                key: ValueKey('empty-$selectedType'),
                                icon: Icons.inbox_outlined,
                                title: 'No ${selectedType.label.toLowerCase()} requests yet',
                                message: 'Requests you submit will appear here with their status.',
                              )
                            : RefreshIndicator(
                                key: ValueKey(selectedType),
                                onRefresh: provider.loadRequests,
                                child: ListView.separated(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                                  itemCount: requests.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                                  itemBuilder: (_, index) {
                                    final request = requests[index];
                                    return RequestCard(
                                      request: request,
                                      showUpdate: true,
                                      onTap: () => _openDetails(context, request),
                                    );
                                  },
                                ),
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
