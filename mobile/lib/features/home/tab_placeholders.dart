import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/empty_state.dart';

/// Cardless centered placeholder page for the People tab until person screens
/// are built.
class PeoplePlaceholderScreen extends StatelessWidget {
  const PeoplePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.navPeople,
      onRefresh: () async {
        // Placeholder refresh until the People directory repository stream is wired.
        await Future<void>.delayed(const Duration(milliseconds: 250));
      },
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppTokens.space32),
            child: EmptyState(
              icon: Icons.people_outline,
              title: l10n.peopleEmptyTitle,
              description: l10n.peopleEmptyMessage,
            ),
          ),
        ),
      ],
    );
  }
}
