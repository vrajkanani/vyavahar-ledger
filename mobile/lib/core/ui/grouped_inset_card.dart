import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Small section overline placed above a [GroupedInsetCard].
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space8,
        0,
        AppTokens.space8,
        AppTokens.space8,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}

/// Solid iOS-style grouped inset container with `1 dp` outline border, subtle
/// card shadow, and `1 dp` dividers between [children].
class GroupedInsetCard extends StatelessWidget {
  const GroupedInsetCard({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: colors.outline, width: 1),
        boxShadow: AppTokens.cardShadows(isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(
                indent: AppTokens.space16,
                endIndent: AppTokens.space16,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}
