import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import 'name_card_form_controls.dart';
import 'name_card_form_support.dart';

class CreateNameCardForm extends StatefulWidget {
  const CreateNameCardForm({
    super.key,
    required this.repository,
    required this.onCreated,
  });

  final NameCardRepository repository;
  final ValueChanged<NameCard> onCreated;

  @override
  State<CreateNameCardForm> createState() => _CreateNameCardFormState();
}

class _CreateNameCardFormState extends NameCardFormState<CreateNameCardForm> {
  @override
  NameCardRepository get repository => widget.repository;

  @override
  NameCard? get initialCard => null;

  @override
  ValueChanged<NameCard> get onSaved => widget.onCreated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(height: UdsSpacing.sm);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(UdsSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(UdsRadius.lg),
            border: Border.all(color: theme.dividerColor),
          ),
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
                NameCardFormPrimaryButton(
                  label: 'Create name card',
                  loadingLabel: 'Creating...',
                  loading: saving,
                  icon: Icons.add_card_outlined,
                  onPressed: submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
