import 'dart:html' as html;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_design_system/uds.dart';

import '../../data/models/create_name_card_request.dart';
import '../../data/models/name_card.dart';
import '../../data/repositories/name_card_repository.dart';

class NameCardEditor extends StatefulWidget {
  const NameCardEditor({
    super.key,
    required this.repository,
    required this.onSaved,
    this.initialCard,
    this.onCancel,
  });

  final NameCardRepository repository;
  final ValueChanged<NameCard> onSaved;
  final NameCard? initialCard;
  final VoidCallback? onCancel;

  @override
  State<NameCardEditor> createState() => _NameCardEditorState();
}

class _NameCardEditorState extends State<NameCardEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _birth;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _quote;

  String? _address;
  String _gender = 'PREFER NOT TO SAY';
  String _race = 'PREFER NOT TO SAY';
  Uint8List? _photoBytes;
  String? _photoName;
  String _photoPath = '';
  bool _photoRemoved = false;
  bool _birthPickerOpen = false;
  bool _saving = false;

  static const _addresses = <(String, String)>[
    ('UTOPIA CITY, CENTRAL', 'Central'),
    ('UTOPIA CITY, NORTH', 'North'),
    ('UTOPIA CITY, EAST', 'East'),
    ('UTOPIA CITY, WEST', 'West'),
    ('UTOPIA CITY, SOUTH', 'South'),
  ];
  static const _genders = <(String, String)>[
    ('MALE', 'Male'),
    ('FEMALE', 'Female'),
    ('PREFER NOT TO SAY', 'Not specified'),
  ];
  static const _races = <(String, String)>[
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
    final card = widget.initialCard;
    _name = TextEditingController(text: card?.name ?? '');
    _birth = TextEditingController(text: _formatDate(card?.dateOfBirth));
    _height = TextEditingController(text: card?.heightCm?.toString() ?? '');
    _weight = TextEditingController(text: card?.weightKg?.toString() ?? '');
    _quote = TextEditingController(text: card?.quote ?? '');
    _address = card?.address;
    _gender = card?.gender ?? _gender;
    _race = card?.race ?? _race;
    _photoPath = card?.photoPath ?? '';
    for (final controller in [_name, _birth, _height, _weight, _quote]) {
      controller.addListener(_refresh);
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return date.year.toString().padLeft(4, '0') + '-' +
        date.month.toString().padLeft(2, '0') + '-' +
        date.day.toString().padLeft(2, '0');
  }

  DateTime? get _parsedBirth {
    final value = _birth.text.trim();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
    final date = DateTime.tryParse(value);
    if (date == null || _formatDate(date) != value) return null;
    return date;
  }

  int? get _heightCm => int.tryParse(_height.text.trim());

  double? get _weightKg => double.tryParse(_weight.text.trim());

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _birth.dispose();
    _height.dispose();
    _weight.dispose();
    _quote.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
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
        _photoBytes = Uint8List.view(result);
        _photoName = file.name;
        _photoRemoved = false;
      });
    } else {
      _message('Could not read the selected image.');
    }
  }

  void _removePhoto() {
    setState(() {
      _photoBytes = null;
      _photoName = null;
      _photoPath = '';
      _photoRemoved = true;
    });
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  String? _validateDate(String? value) {
    final date = _parsedBirth;
    if (date == null) return 'Enter a valid date in YYYY-MM-DD format.';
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

  void _toggleBirthPicker() {
    setState(() => _birthPickerOpen = !_birthPickerOpen);
  }

  void _selectBirthDate(DateTime date) {
    _birth.text = _formatDate(date);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      var photoPath = _photoPath;
      if (_photoBytes != null) {
        photoPath = await widget.repository.uploadPhoto(
          _photoBytes!,
          _photoName ?? 'member-photo',
        );
      }
      final request = CreateNameCardRequest(
        name: _name.text.trim(),
        dateOfBirth: _parsedBirth!,
        address: _address,
        gender: _gender,
        heightCm: _heightCm,
        weightKg: _weightKg,
        race: _race,
        quote: _quote.text.trim(),
        photoPath: photoPath,
      );
      final saved = widget.initialCard == null
          ? await widget.repository.create(request)
          : await widget.repository.update(widget.initialCard!.programId, request);
      if (mounted) widget.onSaved(saved);
    } catch (error) {
      if (mounted) _message('Could not save name card: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final draft = widget.initialCard == null;
    final birthDate = _parsedBirth;
    final birthLabel = birthDate == null
        ? 'Select date of birth'
        : '${birthDate.day.toString().padLeft(2, '0')}-'
            '${birthDate.month.toString().padLeft(2, '0')}-${birthDate.year}';
    final originalPhotoUrl = widget.initialCard == null
        ? null
        : widget.repository.photoUrl(widget.initialCard!);

    const gap = SizedBox(height: UdsSpacing.sm);

    final photoField = _PhotoField(
      bytes: _photoBytes,
      photoUrl: _photoBytes == null && !_photoRemoved
          ? originalPhotoUrl
          : null,
      filename: _photoName,
      onPick: _pickPhoto,
      onRemove: _removePhoto,
    );

    final nameField = TextFormField(
      controller: _name,
      maxLength: 50,
      decoration: const InputDecoration(
        labelText: 'Name *',
        hintText: 'e.g. Jane Doe',
        counterText: '',
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        return text.length < 2 || text.length > 50
            ? 'Name must contain 2 to 50 characters.'
            : null;
      },
    );

    final birthField = FormField<String>(
      initialValue: _birth.text,
      validator: _validateDate,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(UdsRadius.sm),
            onTap: _toggleBirthPicker,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Date of birth *',
                suffixIcon: Icon(
                  _birthPickerOpen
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
                birthLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: birthDate == null
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          if (_birthPickerOpen) ...[
            const SizedBox(height: UdsSpacing.sm),
            _BirthDateWheelPicker(
              initialDate: birthDate,
              onChanged: (date) {
                _selectBirthDate(date);
                field.didChange(_birth.text);
              },
            ),
          ],
        ],
      ),
    );

    final measurements = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _NumberWithUnit(
            controller: _height,
            label: 'Height',
            unit: 'cm',
            validator: _validateHeight,
            integerOnly: true,
          ),
        ),
        const SizedBox(width: UdsSpacing.sm),
        Expanded(
          child: _NumberWithUnit(
            controller: _weight,
            label: 'Weight',
            unit: 'kg',
            validator: _validateWeight,
            integerOnly: false,
          ),
        ),
      ],
    );

    final quoteField = TextFormField(
      controller: _quote,
      minLines: 1,
      maxLines: 2,
      maxLength: 240,
      decoration: const InputDecoration(
        labelText: 'Quote',
        hintText: 'A line that represents this member',
        counterText: '',
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );

    final districtField = _ChoiceGroup(
      label: 'District',
      entries: _addresses,
      selectedValue: _address,
      onSelected: (value) => setState(() => _address = value),
    );
    final genderField = _ChoiceGroup(
      label: 'Gender',
      entries: _genders,
      selectedValue: _gender,
      onSelected: (value) => setState(() => _gender = value),
    );
    final raceField = _ChoiceGroup(
      label: 'Race',
      entries: _races,
      selectedValue: _race,
      onSelected: (value) => setState(() => _race = value),
    );

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        nameField,
        gap,
        birthField,
        gap,
        measurements,
        gap,
        quoteField,
      ],
    );
    final rightColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        photoField,
        gap,
        districtField,
        gap,
        genderField,
        gap,
        raceField,
      ],
    );

    final form = Form(
      key: _formKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: leftColumn),
                    const SizedBox(width: UdsSpacing.lg),
                    Expanded(child: rightColumn),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    measurements,
                    gap,
                    raceField,
                    gap,
                    quoteField,
                  ],
                ),
              if (widget.initialCard != null) ...[
                const SizedBox(height: UdsSpacing.xs),
                Text(
                  'Program ID: ${widget.initialCard!.programId}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: UdsSpacing.md),
              if (!draft && widget.onCancel != null)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving ? null : widget.onCancel,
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
                      child: _PrimaryEditorButton(
                        label: 'Confirm',
                        loadingLabel: 'Saving...',
                        loading: _saving,
                        icon: Icons.check_rounded,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                )
              else
                _PrimaryEditorButton(
                  label: 'Create name card',
                  loadingLabel: 'Creating...',
                  loading: _saving,
                  icon: Icons.add_card_outlined,
                  onPressed: _submit,
                ),
            ],
          );
        },
      ),
    );

    final editorContent = draft
        ? Container(
            width: double.infinity,
            padding: const EdgeInsets.all(UdsSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(UdsRadius.lg),
              border: Border.all(color: theme.dividerColor),
            ),
            child: form,
          )
        : form;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: editorContent,
      ),
    );
  }
}

class _PrimaryEditorButton extends StatelessWidget {
  const _PrimaryEditorButton({
    required this.label,
    required this.loadingLabel,
    required this.loading,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String loadingLabel;
  final bool loading;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: UdsSpacing.md),
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
        icon: loading
            ? const SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 19),
        label: Text(loading ? loadingLabel : label),
      ),
    );
  }
}


class _PhotoField extends StatelessWidget {
  const _PhotoField({
    required this.bytes,
    required this.photoUrl,
    required this.filename,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? bytes;
  final String? photoUrl;
  final String? filename;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhoto = bytes != null || (photoUrl != null && photoUrl!.isNotEmpty);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(UdsRadius.sm),
          child: Container(
            width: 56,
            height: 56,
            color: theme.colorScheme.surfaceContainerHighest,
            child: bytes != null
                ? Image.memory(bytes!, fit: BoxFit.cover)
                : hasPhoto
                    ? Image.network(
                        photoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const _PhotoFallback(),
                      )
                    : const _PhotoFallback(),
          ),
        ),
        const SizedBox(width: UdsSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                filename ?? 'Profile photo',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: UdsSpacing.xs),
              Wrap(
                spacing: UdsSpacing.xs,
                children: [
                  TextButton.icon(
                    onPressed: onPick,
                    icon: Icon(
                      hasPhoto ? Icons.swap_horiz : Icons.upload_outlined,
                      size: 17,
                    ),
                    label: Text(hasPhoto ? 'Change photo' : 'Upload photo'),
                  ),
                  if (hasPhoto)
                    IconButton(
                      tooltip: 'Remove photo',
                      visualDensity: VisualDensity.compact,
                      onPressed: onRemove,
                      icon: const Icon(Icons.close, size: 18),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) => Icon(
        Icons.person_outline_rounded,
        size: 34,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );
}

class _ChoiceGroup extends StatelessWidget {
  const _ChoiceGroup({
    required this.label,
    required this.entries,
    required this.selectedValue,
    required this.onSelected,
  });

  final String label;
  final List<(String, String)> entries;
  final String? selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
        )),
        const SizedBox(height: 2),
        Wrap(
          spacing: UdsSpacing.xs,
          runSpacing: UdsSpacing.xs,
          children: entries.map((entry) {
            return ChoiceChip(
              label: Text(entry.$2),
              selected: entry.$1 == selectedValue,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              onSelected: (_) => onSelected(entry.$1),
            );
          }).toList(growable: false),
        ),
      ],
    );
  }
}

class _NumberWithUnit extends StatelessWidget {
  const _NumberWithUnit({
    required this.controller,
    required this.label,
    required this.unit,
    required this.validator,
    required this.integerOnly,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final FormFieldValidator<String> validator;
  final bool integerOnly;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: integerOnly
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          integerOnly ? RegExp(r'[0-9]') : RegExp(r'[0-9.]'),
        ),
      ],
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Enter value',
        suffixText: unit,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class _BirthDateWheelPicker extends StatefulWidget {
  const _BirthDateWheelPicker({
    required this.initialDate,
    required this.onChanged,
  });

  final DateTime? initialDate;
  final ValueChanged<DateTime> onChanged;

  @override
  State<_BirthDateWheelPicker> createState() => _BirthDateWheelPickerState();
}

class _BirthDateWheelPickerState extends State<_BirthDateWheelPicker> {
  late final DateTime _today;
  late int _year;
  late int _month;
  late int _day;
  late FixedExtentScrollController _yearController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _dayController;

  @override
  void initState() {
    super.initState();
    _today = DateTime.now();
    final fallback = DateTime(
      _today.year - 18,
      _today.month,
      math.min(
        _today.day,
        DateTime(_today.year - 18, _today.month + 1, 0).day,
      ).toInt(),
    );
    final initial = widget.initialDate ?? fallback;
    _year = initial.year.clamp(1900, _today.year).toInt();
    _month = initial.month.clamp(1, _monthCountFor(_year)).toInt();
    _day = initial.day.clamp(1, _maximumDayFor(_year, _month)).toInt();
    _yearController = FixedExtentScrollController(initialItem: _year - 1900);
    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _dayController = FixedExtentScrollController(initialItem: _day - 1);
  }

  int _monthCountFor(int year) => year == _today.year ? _today.month : 12;

  int _maximumDayFor(int year, int month) {
    final days = DateTime(year, month + 1, 0).day;
    if (year == _today.year && month == _today.month) {
      return math.min(days, _today.day).toInt();
    }
    return days;
  }

  void _emit() => widget.onChanged(DateTime(_year, _month, _day));

  void _selectYear(int index) {
    final nextYear = 1900 + index;
    final nextMonth = math.min(_month, _monthCountFor(nextYear)).toInt();
    final nextDay = math.min(
      _day,
      _maximumDayFor(nextYear, nextMonth),
    ).toInt();
    final monthChanged = nextMonth != _month;
    final dayChanged = nextDay != _day;
    setState(() {
      _year = nextYear;
      _month = nextMonth;
      _day = nextDay;
    });
    if (monthChanged) _monthController.jumpToItem(_month - 1);
    if (dayChanged) _dayController.jumpToItem(_day - 1);
    _emit();
  }

  void _selectMonth(int index) {
    final nextMonth = index + 1;
    final nextDay = math.min(
      _day,
      _maximumDayFor(_year, nextMonth),
    ).toInt();
    final dayChanged = nextDay != _day;
    setState(() {
      _month = nextMonth;
      _day = nextDay;
    });
    if (dayChanged) _dayController.jumpToItem(_day - 1);
    _emit();
  }

  void _selectDay(int index) {
    setState(() => _day = index + 1);
    _emit();
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        UdsSpacing.sm,
        UdsSpacing.md,
        UdsSpacing.sm,
        UdsSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.48),
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(UdsRadius.md),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _WheelColumn(
                label: 'YEAR',
                controller: _yearController,
                count: _today.year - 1900 + 1,
                selectedIndex: _year - 1900,
                itemLabel: (index) => '${1900 + index}',
                onChanged: _selectYear,
              ),
              _WheelColumn(
                label: 'MONTH',
                controller: _monthController,
                count: _monthCountFor(_year),
                selectedIndex: _month - 1,
                itemLabel: (index) => _monthName(index + 1),
                onChanged: _selectMonth,
              ),
              _WheelColumn(
                label: 'DAY',
                controller: _dayController,
                count: _maximumDayFor(_year, _month),
                selectedIndex: _day - 1,
                itemLabel: (index) => '${index + 1}'.padLeft(2, '0'),
                onChanged: _selectDay,
              ),
            ],
          ),
          const SizedBox(height: UdsSpacing.xs),
          Text(
            'Scroll to choose year, month, and day.',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) => const [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][month - 1];
}

class _WheelColumn extends StatelessWidget {
  const _WheelColumn({
    required this.label,
    required this.controller,
    required this.count,
    required this.selectedIndex,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final FixedExtentScrollController controller;
  final int count;
  final int selectedIndex;
  final String Function(int index) itemLabel;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: UdsSpacing.xs),
          SizedBox(
            height: 132,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 36,
                  margin: const EdgeInsets.symmetric(horizontal: UdsSpacing.xs),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(UdsRadius.sm),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  controller: controller,
                  itemExtent: 36,
                  perspective: 0.002,
                  diameterRatio: 1.6,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: onChanged,
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: count,
                    builder: (context, index) => Center(
                      child: Text(
                        itemLabel(index),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: index == selectedIndex
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: index == selectedIndex
                              ? FontWeight.w800
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
