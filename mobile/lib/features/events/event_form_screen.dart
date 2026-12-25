import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/formatters.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_background.dart';
import '../../core/ui/app_date_picker.dart';
import '../../core/ui/app_dropdown_field.dart';
import '../../core/ui/app_loading_indicator.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/app_top_banner.dart';
import '../../core/ui/glass_bottom_action_bar.dart';
import '../../data/app_database.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/repository_exceptions.dart';
import 'events_providers.dart';

/// Create or edit a family function (`Event`).
class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({
    super.key,
    this.eventId,
  });

  final String? eventId;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _placeController = TextEditingController();

  String _selectedType = EventTypes.wedding;
  EventDirection _selectedDirection = EventDirection.hosted;
  late DateTime _selectedDate;

  bool _initialized = false;
  bool _titleManuallyEdited = false;
  String? _lastAutoTitle;
  bool _isSaving = false;

  bool get _isEditing => widget.eventId != null;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isEditing && !_initialized) {
      final defaultTitle =
          localizedEventTypeLabel(context.l10n, _selectedType);
      _titleController.text = defaultTitle;
      _lastAutoTitle = defaultTitle;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  void _populateFromExisting(Event event) {
    if (_initialized) return;
    _selectedType = EventTypes.all.contains(event.type)
        ? event.type
        : EventTypes.other;
    _selectedDirection = event.direction;
    _selectedDate = DateTime(event.date.year, event.date.month, event.date.day);
    _titleController.text = event.title;
    _placeController.text = event.place ?? '';
    _titleManuallyEdited = true;
    _initialized = true;
  }

  void _selectType(String typeKey) {
    final newLabel = localizedEventTypeLabel(context.l10n, typeKey);
    setState(() {
      _selectedType = typeKey;
      final currentTitle = _titleController.text.trim();
      if (!_isEditing &&
          (!_titleManuallyEdited ||
              currentTitle.isEmpty ||
              currentTitle == _lastAutoTitle)) {
        _titleController.text = newLabel;
        _lastAutoTitle = newLabel;
        _titleManuallyEdited = false;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _selectedDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) {
      showAppTopBanner(
        context,
        message: l10n.eventFormTitleRequiredError,
        tone: AppBannerTone.warning,
      );
      return;
    }

    setState(() => _isSaving = true);
    final repo = ref.read(eventsRepositoryProvider);

    try {
      if (_isEditing) {
        await repo.update(
          id: widget.eventId!,
          title: _titleController.text,
          type: _selectedType,
          direction: _selectedDirection,
          date: _selectedDate,
          place: _placeController.text,
        );
      } else {
        await repo.create(
          title: _titleController.text,
          type: _selectedType,
          direction: _selectedDirection,
          date: _selectedDate,
          place: _placeController.text,
        );
      }

      if (mounted) {
        context.pop();
      }
    } on ValidationException {
      if (mounted) {
        final message = _isEditing
            ? l10n.eventFormDirectionChangeBlockedError
            : l10n.commonGenericError;
        showAppTopBanner(
          context,
          message: message,
          tone: AppBannerTone.warning,
        );
      }
    } on RepositoryException {
      if (mounted) {
        showAppTopBanner(
          context,
          message: l10n.commonGenericError,
          tone: AppBannerTone.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_isEditing) {
      final eventAsync = ref.watch(eventByIdProvider(widget.eventId!));
      final Widget body = eventAsync.when(
        loading: () => const AppLoadingScreen(key: ValueKey('form_loading')),
        error: (error, stackTrace) => AppBackground(
          key: const ValueKey('form_error'),
          child: AppPageScaffold(
            title: l10n.eventFormEditTitle,
            leading: AppCircleIconButton(
              tooltip: l10n.commonBackTooltip,
              icon: Icons.chevron_left,
              iconSize: 28,
              onPressed: () => context.pop(),
            ),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text(l10n.commonGenericError)),
              ),
            ],
          ),
        ),
        data: (event) {
          if (event == null) {
            return AppBackground(
              key: const ValueKey('form_not_found'),
              child: AppPageScaffold(
                title: l10n.eventFormEditTitle,
                leading: AppCircleIconButton(
                  tooltip: l10n.commonBackTooltip,
                  icon: Icons.chevron_left,
                  iconSize: 28,
                  onPressed: () => context.pop(),
                ),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.space24),
                        child: Text(
                          l10n.eventDetailNotFound,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          _populateFromExisting(event);
          return KeyedSubtree(
            key: const ValueKey('form_content'),
            child: _buildFormScaffold(context),
          );
        },
      );
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: body,
      );
    }

    return _buildFormScaffold(context);
  }

  Widget _buildFormScaffold(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return AppBackground(
      child: AppPageScaffold(
        title: _isEditing ? l10n.eventFormEditTitle : l10n.eventFormCreateTitle,
        leading: AppCircleIconButton(
          tooltip: l10n.commonBackTooltip,
          icon: Icons.chevron_left,
          iconSize: 28,
          onPressed: () => context.pop(),
        ),
        bottomBar: GlassBottomActionBar(
          child: FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? AppLoadingIndicator(
                    compact: true,
                    color: Theme.of(context).colorScheme.onPrimary,
                  )
                : Text(l10n.eventFormSaveButton),
          ),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
            ),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.eventFormDirectionLabel,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppTokens.space8),
                        _DirectionSelectorRow(
                          selectedDirection: _selectedDirection,
                          onChanged: (direction) {
                            setState(() => _selectedDirection = direction);
                          },
                        ),
                        const SizedBox(height: AppTokens.space24),
                        Text(
                          l10n.eventFormTypeLabel,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppTokens.space8),
                        AppDropdownField<String>(
                          value: _selectedType,
                          options: [
                            for (final typeKey in EventTypes.all)
                              AppDropdownOption<String>(
                                value: typeKey,
                                label: localizedEventTypeLabel(l10n, typeKey),
                                icon: eventTypeIcon(typeKey),
                              ),
                          ],
                          onChanged: _selectType,
                        ),
                        const SizedBox(height: AppTokens.space24),
                        TextFormField(
                          controller: _titleController,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            final trimmed = value.trim();
                            _titleManuallyEdited = trimmed.isNotEmpty &&
                                trimmed != _lastAutoTitle;
                          },
                          decoration: InputDecoration(
                            labelText: l10n.eventFormTitleLabel,
                            hintText: l10n.eventFormTitleHint,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.eventFormTitleRequiredError;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppTokens.space16),
                        Text(
                          l10n.eventFormDateLabel,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppTokens.space8),
                        Material(
                          color: colors.surfaceContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusButton,
                            ),
                            side: BorderSide(color: colors.outlineVariant),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _pickDate,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 56),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTokens.space16,
                                  vertical: AppTokens.space12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 22,
                                      color: colors.secondary,
                                    ),
                                    const SizedBox(width: AppTokens.space12),
                                    Expanded(
                                      child: Text(
                                        formatEventDate(
                                          l10n.localeName,
                                          _selectedDate,
                                        ),
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                    ),
                                    Icon(
                                      Icons.keyboard_arrow_down,
                                      color: colors.secondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTokens.space16),
                        TextFormField(
                          controller: _placeController,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l10n.eventFormPlaceLabel,
                            hintText: l10n.eventFormPlaceHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionSelectorRow extends StatelessWidget {
  const _DirectionSelectorRow({
    required this.selectedDirection,
    required this.onChanged,
  });

  final EventDirection selectedDirection;
  final ValueChanged<EventDirection> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _DirectionSegmentCard(
              label: l10n.eventDirectionHostedOption,
              icon: Icons.home_outlined,
              selected: selectedDirection == EventDirection.hosted,
              onTap: () => onChanged(EventDirection.hosted),
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Expanded(
            child: _DirectionSegmentCard(
              label: l10n.eventDirectionAttendedOption,
              icon: Icons.directions_walk_outlined,
              selected: selectedDirection == EventDirection.attended,
              onTap: () => onChanged(EventDirection.attended),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionSegmentCard extends StatelessWidget {
  const _DirectionSegmentCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = selected
        ? (isDark
            ? colors.primaryContainer
            : colors.primary.withValues(alpha: 0.10))
        : colors.surfaceContainer;
    final borderColor = selected
        ? (isDark ? colors.secondary : colors.primary)
        : colors.outline;
    final foregroundColor = selected
        ? (isDark ? colors.onPrimaryContainer : colors.primary)
        : colors.onSurface;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          side: BorderSide(
            color: borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space12,
                vertical: AppTokens.space12,
              ),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: foregroundColor),
                  const SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: foregroundColor,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
