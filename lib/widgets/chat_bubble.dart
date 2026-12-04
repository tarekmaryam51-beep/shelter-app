import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// A chat message bubble: orange on the right for the user,
/// a light card on the left (with the paw avatar) for Shelter AI.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.text, required this.fromUser, this.child});

  final String text;
  final bool fromUser;

  /// Extra content under the text, e.g. recommended pets.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const radius = Radius.circular(AppSpacing.radiusLg);

    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: fromUser ? colors.primary : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.only(
          topLeft: radius,
          topRight: radius,
          bottomLeft: fromUser ? radius : Radius.zero,
          bottomRight: fromUser ? Radius.zero : radius,
        ),
        border: fromUser ? null : Border.all(color: colors.primaryContainer),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: fromUser ? colors.onPrimary : colors.onSurface),
          ),
          if (child != null) ...[const SizedBox(height: AppSpacing.sm), child!],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        mainAxisAlignment: fromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!fromUser) ...[const AiAvatar(), const SizedBox(width: AppSpacing.sm)],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: child == null ? 270 : 320),
              child: bubble,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small round paw avatar that marks Shelter AI's messages.
class AiAvatar extends StatelessWidget {
  const AiAvatar({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: colors.primaryContainer,
      child: Icon(Icons.pets, size: size * 0.55, color: colors.primary),
    );
  }
}

/// Three dots that bounce while Shelter AI is "typing".
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          const AiAvatar(),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: colors.primaryContainer),
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        // Each dot is brightest at a different moment.
                        color: colors.primary.withAlpha(
                          (80 + 175 * (1 - ((_controller.value * 3 - i) % 3 - 0.5).abs().clamp(0.0, 1.0))).round(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
