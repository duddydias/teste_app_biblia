import 'package:flutter/material.dart';

enum AnswerState { idle, correct, wrong, dimmed }

class AnswerButton extends StatelessWidget {
  const AnswerButton({
    super.key,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final AnswerState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final (Color bg, Color border, Color fg) = switch (state) {
      AnswerState.correct =>
        (Colors.green.shade100, Colors.green.shade700, Colors.green.shade900),
      AnswerState.wrong =>
        (Colors.red.shade100, Colors.red.shade700, Colors.red.shade900),
      AnswerState.dimmed =>
        (scheme.surfaceContainerHighest, Colors.transparent, scheme.outline),
      AnswerState.idle => (scheme.surface, scheme.primary, scheme.onSurface),
    };

    final radius = BorderRadius.circular(14);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      height: 54,
      width: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: border, width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state == AnswerState.correct)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(Icons.check_circle, color: fg),
                  ),
                if (state == AnswerState.wrong)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(Icons.cancel, color: fg),
                  ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Limita a largura do conteúdo em tablets/web e centraliza.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: child,
        ),
      );
}
