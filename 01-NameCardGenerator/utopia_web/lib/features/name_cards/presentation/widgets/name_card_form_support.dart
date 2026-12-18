import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/create_name_card_request.dart';
import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';
import 'name_card_form_controls.dart';

abstract class NameCardFormState<W extends StatefulWidget> extends State<W> {
  NameCardRepository get repository;
  NameCard? get initialCard;
  ValueChanged<NameCard> get onSaved;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController birthController;
  late final TextEditingController heightController;
  late final TextEditingController weightController;
  late final TextEditingController quoteController;

  String? address;
  String gender = 'PREFER NOT TO SAY';
  String race = 'PREFER NOT TO SAY';
  Uint8List? photoBytes;
  String? photoName;
  String photoPath = '';
  bool photoRemoved = false;
  bool birthPickerOpen = false;
  bool saving = false;

  static const addresses = <(String, String)>[
    ('UTOPIA CITY, CENTRAL', 'Central'),
    ('UTOPIA CITY, NORTH', 'North'),
    ('UTOPIA CITY, EAST', 'East'),
    ('UTOPIA CITY, WEST', 'West'),
    ('UTOPIA CITY, SOUTH', 'South'),
  ];
  static const genders = <(String, String)>[
    ('MALE', 'Male'),
    ('FEMALE', 'Female'),
    ('PREFER NOT TO SAY', 'Not specified'),
  ];
  static const races = <(String, String)>[
    ('HUMAN', 'Human'),
    ('DWARF', 'Dwarf'),
    ('ORC', 'Orc'),
    ('DRAGON', 'Dragon'),
    ('WITCH', 'Witch'),
    ('PREFER NOT TO SAY', 'Not specified'),
  ];

  @override
  void initState() {
    super.initState();
    final card = initialCard;
    nameController = TextEditingController(text: card?.name ?? '');
    birthController = TextEditingController(text: _formatDate(card?.dateOfBirth));
    heightController = TextEditingController(text: card?.heightCm?.toString() ?? '');
    weightController = TextEditingController(text: card?.weightKg?.toString() ?? '');
    quoteController = TextEditingController(text: card?.quote ?? '');
    address = card?.address;
    gender = card?.gender ?? gender;
    race = card?.race ?? race;
    photoPath = card?.photoPath ?? '';

    for (final controller in [
      nameController,
      birthController,
      heightController,
      weightController,
      quoteController,
    ]) {
      controller.addListener(_refresh);
    }
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '';
    return value.year.toString().padLeft(4, '0') + '-' +
        value.month.toString().padLeft(2, '0') + '-' +
        value.day.toString().padLeft(2, '0');
  }

  DateTime? get parsedBirth {
    final value = birthController.text.trim();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
    final date = DateTime.tryParse(value);
    if (date == null || _formatDate(date) != value) return null;
    return date;
  }

  int? get heightCm => int.tryParse(heightController.text.trim());
  double? get weightKg => double.tryParse(weightController.text.trim());

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    nameController.dispose();
    birthController.dispose();
    heightController.dispose();
    weightController.dispose();
    quoteController.dispose();
    super.dispose();
  }

  Future<void> pickPhoto() async {
    final input = html.FileUploadInputElement()
      ..accept = 'image/jpeg,image/png,image/webp';
    input.click();
    await input.onChange.first;
    if (input.files == null || input.files!.isEmpty) return;

    final file = input.files!.first;
    if (file.size > 5 * 1024 * 1024) {
      _message('Image must be 5 MB or smaller.');
      return;
    }

    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);
    await reader.onLoad.first;
    final result = reader.result;
    if (result is ByteBuffer) {
      setState(() {
        photoBytes = Uint8List.view(result);
        photoName = file.name;
        photoRemoved = false;
      });
    } else {
      _message('Could not read the selected image.');
    }
  }

  void removePhoto() {
    setState(() {
      photoBytes = null;
      photoName = null;
      photoPath = '';
      photoRemoved = true;
    });
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  String? _validateBirth(String? value) {
    final date = parsedBirth;
    if (date == null) return 'Select a valid date of birth.';
    final now = DateTime.now();
    if (date.isAfter(DateTime(now.year, now.month, now.day))) {
      return 'Date of birth cannot be after today.';
    }
    if (date.year < 1900) return 'Enter a date from 1900 onwards.';
    return null;
  }

  String? _validateHeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = int.tryParse(value.trim());
    if (number == null || number < 70 || number > 300) {
      return 'Height must be 70 to 300 cm.';
    }
    return null;
  }

  String? _validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = double.tryParse(value.trim());
    if (number == null || number < 30 || number > 500) {
      return 'Weight must be 30 to 500 kg.';
    }
    return null;
  }

  Widget get photoField {
    final originalPhoto = initialCard == null
        ? null
        : repository.photoUrl(initialCard!);
    return NameCardPhotoField(
      bytes: photoBytes,
      photoUrl: photoBytes == null && !photoRemoved ? originalPhoto : null,
      filename: photoName,
      onPick: pickPhoto,
      onRemove: removePhoto,
    );
  }

  Widget get nameField => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NameCardFormLabel(label: 'Name *'),
          const SizedBox(height: UdsSpacing.xs),
          TextFormField(
            controller: nameController,
            maxLength: 50,
            decoration: const InputDecoration(
              hintText: 'e.g. Jane Doe',
              counterText: '',
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              return text.length < 2 || text.length > 50
                  ? 'Name must contain 2 to 50 characters.'
                  : null;
            },
          ),
        ],
      );

  Widget get birthField {
    final date = parsedBirth;
    final label = date == null
        ? 'Select date of birth'
        : '${date.day.toString().padLeft(2, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-${date.year}';

    return FormField<String>(
      initialValue: birthController.text,
      validator: _validateBirth,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NameCardFormLabel(label: 'Date of birth *'),
          const SizedBox(height: UdsSpacing.xs),
          InkWell(
            borderRadius: BorderRadius.circular(UdsRadius.sm),
            onTap: () => setState(() => birthPickerOpen = !birthPickerOpen),
            child: InputDecorator(
              decoration: InputDecoration(
                suffixIcon: Icon(
                  birthPickerOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.calendar_month_outlined,
                  size: 19,
                ),
                errorText: field.errorText,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: date == null
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
          if (birthPickerOpen) ...[
            const SizedBox(height: UdsSpacing.sm),
            NameCardBirthDateWheelPicker(
              initialDate: date,
              onChanged: (selected) {
                birthController.text = _formatDate(selected);
                field.didChange(birthController.text);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget get districtField => NameCardChoiceGroup(
        label: 'District',
        entries: addresses,
        selectedValue: address,
        onSelected: (value) => setState(() => address = value),
      );

  Widget get genderField => NameCardChoiceGroup(
        label: 'Gender',
        entries: genders,
        selectedValue: gender,
        onSelected: (value) => setState(() => gender = value),
      );

  Widget get raceField => NameCardChoiceGroup(
        label: 'Race',
        entries: races,
        selectedValue: race,
        onSelected: (value) => setState(() => race = value),
      );

  Widget get heightField => NameCardNumberWithUnit(
        controller: heightController,
        label: 'Height',
        unit: 'cm',
        validator: _validateHeight,
        integerOnly: true,
      );

  Widget get weightField => NameCardNumberWithUnit(
        controller: weightController,
        label: 'Weight',
        unit: 'kg',
        validator: _validateWeight,
        integerOnly: false,
      );

  Widget get quoteField => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NameCardFormLabel(label: 'Quote'),
          const SizedBox(height: UdsSpacing.xs),
          TextFormField(
            controller: quoteController,
            minLines: 1,
            maxLines: 2,
            maxLength: 240,
            decoration: const InputDecoration(
              hintText: 'A line that represents this member',
              counterText: '',
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ],
      );

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => saving = true);
    try {
      var savedPhotoPath = photoPath;
      if (photoBytes != null) {
        savedPhotoPath = await repository.uploadPhoto(
          photoBytes!,
          photoName ?? 'member-photo',
        );
      }

      final request = CreateNameCardRequest(
        name: nameController.text.trim(),
        dateOfBirth: parsedBirth!,
        address: address,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
        race: race,
        quote: quoteController.text.trim(),
        photoPath: savedPhotoPath,
      );
      final card = initialCard == null
          ? await repository.create(request)
          : await repository.update(initialCard!.programId, request);
      if (mounted) onSaved(card);
    } catch (error) {
      if (mounted) _message('Could not save name card: $error');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
