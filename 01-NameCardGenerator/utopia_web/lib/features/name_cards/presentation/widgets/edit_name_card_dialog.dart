// Places the change form inside the shared modal and returns the updated card to the page that opened the dialog.
import 'package:flutter/material.dart';

import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import 'auth_anchored_dialog.dart';
import 'change_name_card_form.dart';

class EditNameCardDialog extends StatelessWidget {
  const EditNameCardDialog({
    super.key,
    required this.card,
    required this.repository,
  });

  final NameCard card;
  final NameCardRepository repository;

  @override
  Widget build(BuildContext context) {
    return AuthAnchoredDialog(
      icon: Icons.edit_outlined,
      title: 'Change name card',
      description: 'Update member information and profile photo.',
      child: ChangeNameCardForm(
        repository: repository,
        card: card,
        onCancel: () => Navigator.of(context).pop(),
        onSaved: (updated) => Navigator.of(context).pop(updated),
      ),
    );
  }
}
