import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import 'name_card_form_controls.dart';
import 'name_card_form_support.dart';

class ChangeNameCardForm extends StatefulWidget {
  const ChangeNameCardForm({
    super.key,
    required this.repository,
    required this.card,
    required this.onSaved,
    required this.onCancel,
  });

  final NameCardRepository repository;
  final NameCard card;
  final ValueChanged<NameCard> onSaved;
  final VoidCallback onCancel;

  @override
  State<ChangeNameCardForm> createState() => _ChangeNameCardFormState();
}

class _ChangeNameCardFormState extends NameCardFormState<ChangeNameCardForm> {
  @override
  NameCardRepository get repository => widget.repository;

  @override
  NameCard? get initialCard => widget.card;

  @override
  ValueChanged<NameCard> get onSaved => widget.onSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(height: UdsSpacing.sm);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            photoField,
            gap,
            nameField,
            gap,
            birthField,
            gap,
            districtField,
            gap,
            genderField,
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: heightField),
                const SizedBox(width: UdsSpacing.sm),
                Expanded(child: weightField),
              ],
            ),
            gap,
            raceField,
            gap,
            quoteField,
            const SizedBox(height: UdsSpacing.md),
            Text(
              'Program ID: ${widget.card.programId}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: UdsSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: saving ? null : widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      textStyle: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: UdsSpacing.sm),
                Expanded(
                  child: NameCardFormPrimaryButton(
                    label: 'Confirm',
                    loadingLabel: 'Saving...',
                    loading: saving,
                    icon: Icons.check_rounded,
                    onPressed: submit,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
