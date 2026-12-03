import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/shelter_request.dart';
import '../../data/models/volunteer_opportunity.dart';
import '../../data/repositories/shelter_repository.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/state_views.dart';

class VolunteerScreen extends StatefulWidget {
  const VolunteerScreen({super.key});

  @override
  State<VolunteerScreen> createState() => _VolunteerScreenState();
}

class _VolunteerScreenState extends State<VolunteerScreen> {
  late Future<List<VolunteerOpportunity>> _future;
  VolunteerOpportunity? _selected;

  @override
  void initState() {
    super.initState();
    _future = context.read<ShelterRepository>().getOpportunities();
  }

  Future<void> _join() async {
    final selected = _selected;
    if (selected == null) {
      AppFeedback.snack(context, 'Please choose an opportunity first.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join this activity?'),
        content: Text('${selected.title}\n${selected.date} · ${selected.place}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Join')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    context.read<RequestsProvider>().addRequest(
          type: RequestType.volunteer,
          title: selected.title,
          imagePath: AppAssets.volunteerBadge,
        );
    Navigator.pushNamed(
      context,
      AppRoutes.confirmation,
      arguments: 'You applied for "${selected.title}". We will contact you with the details.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Be a Hero', style: theme.textTheme.headlineMedium?.copyWith(color: colors.secondary)),
                        Text(
                          'Help us make a difference.',
                          style: theme.textTheme.titleMedium?.copyWith(color: colors.secondary),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(AppAssets.hand, height: 70),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Volunteer opportunities', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: FutureBuilder<List<VolunteerOpportunity>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) return const LoadingView();
                    if (snapshot.hasError) {
                      return ErrorView(
                        message: 'Could not load opportunities.',
                        onRetry: () => setState(() {
                          _future = context.read<ShelterRepository>().getOpportunities();
                        }),
                      );
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return const EmptyView(
                        icon: Icons.event_busy,
                        title: 'No opportunities yet',
                        message: 'Check back soon for new volunteer activities.',
                      );
                    }
                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return OpportunityCard(
                          opportunity: item,
                          selected: _selected?.id == item.id,
                          onTap: () => setState(() => _selected = item),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: PrimaryButton(label: 'Join Us', backgroundColor: colors.secondary, onPressed: _join),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
