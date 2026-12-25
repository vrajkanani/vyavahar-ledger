import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/ui/app_top_banner.dart';
import '../../../data/app_database.dart';
import '../../../data/repositories/people_repository.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/repositories/repository_exceptions.dart';
import 'contact_pick_helper.dart';
import 'duplicate_person_sheet.dart';
import 'new_person_form.dart';

/// Opens a solid bottom sheet containing [NewPersonForm] to create a new
/// person (with duplicate detection via [showDuplicatePersonSheet]) or edit an
/// [existing] person.
///
/// Returns the created/selected/updated [Person], or `null` if cancelled.
Future<Person?> showPersonFormSheet(
  BuildContext context, {
  Person? existing,
}) {
  final colors = Theme.of(context).colorScheme;
  return showModalBottomSheet<Person>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.surfaceContainer,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTokens.radiusCard),
      ),
    ),
    builder: (sheetContext) => _PersonFormSheetContent(existing: existing),
  );
}

class _PersonFormSheetContent extends ConsumerStatefulWidget {
  const _PersonFormSheetContent({this.existing});

  final Person? existing;

  @override
  ConsumerState<_PersonFormSheetContent> createState() =>
      _PersonFormSheetContentState();
}

class _PersonFormSheetContentState
    extends ConsumerState<_PersonFormSheetContent> {
  late final TextEditingController _nameController;
  late final TextEditingController _villageController;
  late final TextEditingController _phoneController;
  String? _selectedRelation;
  bool _isSubmitting = false;
  bool _isPickingContact = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _villageController = TextEditingController(text: existing?.village ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _selectedRelation = existing?.relation;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _villageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _toggleRelation(String key) {
    setState(() {
      _selectedRelation = _selectedRelation == key ? null : key;
    });
  }

  Future<void> _pickFromContacts() async {
    if (_isPickingContact || _isSubmitting) return;
    setState(() => _isPickingContact = true);
    try {
      await pickContactIntoPersonControllers(
        context: context,
        ref: ref,
        nameController: _nameController,
        phoneController: _phoneController,
        onNameChanged: (_) {},
        onPhoneChanged: (_) {},
        preserveExistingName: _isEditing,
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingContact = false);
      }
    }
  }

  Future<void> _submit({bool allowDuplicate = false}) async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showAppTopBanner(
        context,
        message: l10n.addEntryPersonNameRequiredError,
        tone: AppBannerTone.warning,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final repo = ref.read(peopleRepositoryProvider);

    try {
      if (_isEditing) {
        final updated = await repo.update(
          id: widget.existing!.id,
          name: name,
          village: _villageController.text,
          phone: _phoneController.text,
          relation: _selectedRelation,
        );
        if (mounted) Navigator.of(context).pop(updated);
        return;
      }

      final result = await repo.create(
        name: name,
        village: _villageController.text,
        phone: _phoneController.text,
        relation: _selectedRelation,
        allowDuplicate: allowDuplicate,
      );
      if (!mounted) return;

      switch (result) {
        case PersonCreated(:final person):
          Navigator.of(context).pop(person);
        case DuplicatePeopleFound(:final matches):
          setState(() => _isSubmitting = false);
          final picked = await showDuplicatePersonSheet(
            context,
            matches: matches,
          );
          if (!mounted || picked == null) return;
          if (picked.person != null) {
            Navigator.of(context).pop(picked.person);
          } else if (picked.addNew) {
            await _submit(allowDuplicate: true);
          }
      }
    } on ValidationException {
      if (mounted) {
        setState(() => _isSubmitting = false);
        showAppTopBanner(
          context,
          message: l10n.addEntryPersonNameRequiredError,
          tone: AppBannerTone.warning,
        );
      }
    } on RepositoryException {
      if (mounted) {
        setState(() => _isSubmitting = false);
        showAppTopBanner(
          context,
          message: l10n.commonGenericError,
          tone: AppBannerTone.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space24,
          AppTokens.space16,
          AppTokens.space24 + bottomInset,
        ),
        child: NewPersonForm(
          nameController: _nameController,
          villageController: _villageController,
          phoneController: _phoneController,
          selectedRelation: _selectedRelation,
          isSubmitting: _isSubmitting,
          isPickingContact: _isPickingContact,
          wrapInCard: false,
          heading: _isEditing
              ? l10n.peopleEditPersonTitle
              : l10n.peopleAddPersonSheetTitle,
          submitLabel: _isEditing
              ? l10n.editEntrySaveChangesButton
              : l10n.addEntryAddPersonButton,
          onNameChanged: (_) {},
          onVillageChanged: (_) {},
          onPhoneChanged: (_) {},
          onRelationTap: _toggleRelation,
          onPickFromContacts: _pickFromContacts,
          onCancel: () => Navigator.of(context).pop(),
          onSubmit: _submit,
        ),
      ),
    );
  }
}
