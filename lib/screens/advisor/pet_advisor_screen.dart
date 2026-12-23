import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/pet_match.dart';
import '../../data/repositories/shelter_repository.dart';
import '../../providers/advisor_provider.dart';
import '../../providers/pets_provider.dart';
import '../../widgets/app_image.dart';
import '../../widgets/chat_bubble.dart';
import '../../widgets/pill_chip.dart';
import '../pet_details/pet_details_screen.dart';

/// Shelter AI: a chat that asks about the user's home and lifestyle
/// and recommends the best pets from the shelter.
class PetAdvisorScreen extends StatelessWidget {
  const PetAdvisorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // A new conversation every time the screen opens.
    return ChangeNotifierProvider(
      create: (context) => AdvisorProvider(
        context.read<ShelterRepository>(),
        context.read<PetsProvider>().availablePets,
      )..start(),
      child: const _AdvisorView(),
    );
  }
}

class _AdvisorView extends StatefulWidget {
  const _AdvisorView();

  @override
  State<_AdvisorView> createState() => _AdvisorViewState();
}

class _AdvisorViewState extends State<_AdvisorView> {
  final _scroll = ScrollController();
  final _input = TextEditingController();

  @override
  void dispose() {
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send(AdvisorProvider advisor) async {
    final text = _input.text;
    _input.clear();
    await advisor.answerText(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final advisor = context.watch<AdvisorProvider>();
    final question = advisor.currentQuestion;
    _scrollToEnd();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const AiAvatar(size: 36),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Shelter AI', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                Text('Pet match assistant', style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  for (final message in advisor.messages)
                    ChatBubble(
                      text: message.text,
                      fromUser: message.fromUser,
                      child: message.matches.isEmpty
                          ? null
                          : Column(children: [for (final match in message.matches) _MatchCard(match: match)]),
                    ),
                  if (advisor.isTyping) const TypingIndicator(),
                ],
              ),
            ),
            // Quick replies for the current question, or "Start over" at the end.
            if (question != null || advisor.isDone)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: question != null
                      ? [
                          for (var i = 0; i < question.options.length; i++)
                            PillChip(label: question.options[i].label, selected: false, onTap: () => advisor.answer(i)),
                        ]
                      : [PillChip(label: 'Start over', icon: Icons.refresh, selected: true, onTap: advisor.start)],
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                border: Border(top: BorderSide(color: colors.primaryContainer)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      enabled: question != null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(advisor),
                      decoration: InputDecoration(
                        hintText: question != null
                            ? 'Type your answer…'
                            : advisor.isDone
                                ? 'Tap Start over to try again'
                                : 'Shelter AI is typing…',
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Send',
                    onPressed: question != null ? () => _send(advisor) : null,
                    icon: Icon(Icons.send_rounded, color: question != null ? colors.primary : colors.outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A recommended pet inside the chat: photo, name, match % and reasons.
class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});

  final PetMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pet = match.pet;

    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.petDetails,
          arguments: PetDetailsArgs(pet: pet, heroTag: 'ai-${pet.id}'),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: AppImage(pet.imagePath, width: 64, height: 64),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(pet.name,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: colors.tertiary, fontWeight: FontWeight.w600)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                          decoration: BoxDecoration(
                            color: colors.secondary,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Text('${match.percent}% match',
                              style: theme.textTheme.labelMedium?.copyWith(color: colors.onSecondary)),
                        ),
                      ],
                    ),
                    Text('${pet.typeLabel} • ${pet.ageLabel} • ${pet.location}', style: theme.textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.xs),
                    for (final reason in match.reasons)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, size: 14, color: colors.secondary),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(child: Text(reason, style: theme.textTheme.bodySmall)),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
