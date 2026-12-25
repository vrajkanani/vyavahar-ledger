import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/ui/tactile_press.dart';
import '../../../data/app_database.dart';

/// Shared form for creating or editing a person (name, optional village,
/// digits-only phone, and optional relation chips).
///
/// Reused inline in Add Entry and inside solid bottom sheets on the People and
/// Person History screens.
class NewPersonForm extends StatelessWidget {
  const NewPersonForm({
    super.key,
    required this.nameController,
    required this.villageController,
    required this.phoneController,
    required this.selectedRelation,
    required this.isSubmitting,
    required this.onNameChanged,
    required this.onVillageChanged,
    required this.onPhoneChanged,
    required this.onRelationTap,
    required this.onCancel,
    required this.onSubmit,
    this.heading,
    this.submitLabel,
    this.wrapInCard = true,
    this.onPickFromContacts,
    this.isPickingContact = false,
  });

  final TextEditingController nameController;
  final TextEditingController villageController;
  final TextEditingController phoneController;
  final String? selectedRelation;
  final bool isSubmitting;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onVillageChanged;
  final ValueChanged<String> onPhoneChanged;
  final ValueChanged<String> onRelationTap;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  /// Optional heading override. Defaults to `l10n.addEntryNewPersonHeading`.
  final String? heading;

  /// Optional submit label override. Defaults to `l10n.addEntryAddPersonButton`.
  final String? submitLabel;

  /// Set `false` when embedded directly inside a bottom sheet container.
  final bool wrapInCard;

  /// Optional action to pick name & phone from the device Contacts app.
  final VoidCallback? onPickFromContacts;

  /// Disables the contact picker button while an OS picker request is active.
  final bool isPickingContact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          heading ?? l10n.addEntryNewPersonHeading,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppTokens.space12),
        TextField(
          controller: nameController,
          textInputAction: TextInputAction.next,
          onChanged: onNameChanged,
          decoration: InputDecoration(
            labelText: l10n.addEntryPersonNameLabel,
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        TextField(
          controller: villageController,
          textInputAction: TextInputAction.next,
          onChanged: onVillageChanged,
          decoration: InputDecoration(
            labelText: l10n.addEntryPersonVillageLabel,
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onPhoneChanged,
          decoration: InputDecoration(
            labelText: l10n.addEntryPersonPhoneLabel,
            suffixIcon: onPickFromContacts != null
                ? IconButton(
                    tooltip: l10n.personPickFromContactsButton,
                    onPressed: (isSubmitting || isPickingContact)
                        ? null
                        : onPickFromContacts,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(
                      Icons.contacts_outlined,
                      color: theme.colorScheme.secondary,
                      size: 22,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          l10n.addEntryRelationLabel,
          style: theme.textTheme.labelMedium,
        ),
        const SizedBox(height: AppTokens.space8),
        RelationChipGroup(
          selectedRelation: selectedRelation,
          onTapRelation: onRelationTap,
        ),
        const SizedBox(height: AppTokens.space16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isSubmitting ? null : onCancel,
                child: Text(l10n.commonCancel),
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: FilledButton(
                onPressed: isSubmitting ? null : onSubmit,
                child: Text(submitLabel ?? l10n.addEntryAddPersonButton),
              ),
            ),
          ],
        ),
      ],
    );

    if (!wrapInCard) {
      return content;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: content,
      ),
    );
  }
}

/// Shared selectable relation chips (`mama`, `kaka`, `friend`, `neighbour`,
/// `other`), reused across NewPersonForm and Add Entry.
class RelationChipGroup extends StatelessWidget {
  const RelationChipGroup({
    super.key,
    required this.selectedRelation,
    required this.onTapRelation,
  });

  final String? selectedRelation;
  final ValueChanged<String> onTapRelation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Wrap(
      spacing: AppTokens.space8,
      runSpacing: AppTokens.space8,
      children: [
        for (final key in PersonRelations.all)
          _RelationPillChip(
            label: localizedPersonRelationLabel(l10n, key),
            selected: selectedRelation == key,
            colors: colors,
            isDark: isDark,
            theme: theme,
            onTap: () => onTapRelation(key),
          ),
      ],
    );
  }
}

class _RelationPillChip extends StatefulWidget {
  const _RelationPillChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.isDark,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final ColorScheme colors;
  final bool isDark;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  State<_RelationPillChip> createState() => _RelationPillChipState();
}

class _RelationPillChipState extends State<_RelationPillChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final pillRadius = BorderRadius.circular(AppTokens.radiusPill);
    final bg = widget.selected
        ? widget.colors.primary
        : widget.colors.surfaceContainer;
    final border = widget.selected
        ? widget.colors.primary
        : widget.colors.outline;
    final fg = widget.selected
        ? widget.colors.onPrimary
        : widget.colors.onSurface;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: TactilePressEffect(
        pressed: _pressed,
        borderRadius: pillRadius,
        child: Material(
          color: bg,
          shape: StadiumBorder(
            side: BorderSide(color: border, width: widget.selected ? 1.5 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space16,
                  vertical: AppTokens.space8,
                ),
                child: Center(
                  widthFactor: 1.0,
                  child: Text(
                    widget.label,
                    style: widget.theme.textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight:
                          widget.selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
