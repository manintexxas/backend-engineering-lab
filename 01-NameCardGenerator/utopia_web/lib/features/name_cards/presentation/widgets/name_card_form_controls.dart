import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_design_system/uds.dart';

class NameCardFormPrimaryButton extends StatelessWidget {
  const NameCardFormPrimaryButton({
    super.key,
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

class NameCardPhotoField extends StatelessWidget {
  const NameCardPhotoField({
    super.key,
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

class NameCardFormLabel extends StatelessWidget {
  const NameCardFormLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class NameCardChoiceGroup extends StatelessWidget {
  const NameCardChoiceGroup({
    super.key,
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
        NameCardFormLabel(label: label),
        const SizedBox(height: UdsSpacing.xs),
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

class NameCardNumberWithUnit extends StatelessWidget {
  const NameCardNumberWithUnit({
    super.key,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NameCardFormLabel(label: label),
        const SizedBox(height: UdsSpacing.xs),
        TextFormField(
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
            hintText: 'Enter value',
            suffixText: unit,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class NameCardBirthDateWheelPicker extends StatefulWidget {
  const NameCardBirthDateWheelPicker({
    super.key,
    required this.initialDate,
    required this.onChanged,
  });

  final DateTime? initialDate;
  final ValueChanged<DateTime> onChanged;

  @override
  State<NameCardBirthDateWheelPicker> createState() => NameCardBirthDateWheelPickerState();
}

class NameCardBirthDateWheelPickerState extends State<NameCardBirthDateWheelPicker> {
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

