import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';

/// Placeholder page for the Functions tab until function screens are built.
class FunctionsPlaceholderScreen extends StatelessWidget {
  const FunctionsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _PlaceholderTabScaffold(
      title: l10n.navFunctions,
      icon: Icons.celebration_outlined,
      emptyTitle: l10n.functionsEmptyTitle,
      emptyMessage: l10n.functionsEmptyMessage,
    );
  }
}

/// Placeholder page for the People tab until person screens are built.
class PeoplePlaceholderScreen extends StatelessWidget {
  const PeoplePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _PlaceholderTabScaffold(
      title: l10n.navPeople,
      icon: Icons.people_outline,
      emptyTitle: l10n.peopleEmptyTitle,
      emptyMessage: l10n.peopleEmptyMessage,
    );
  }
}

class _PlaceholderTabScaffold extends StatelessWidget {
  const _PlaceholderTabScaffold({
    required this.title,
    required this.icon,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final String title;
  final IconData icon;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            size: 48,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          emptyTitle,
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          emptyMessage,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
